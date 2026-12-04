#!/bin/bash

# Finder Quick Action: convert the selected Markdown files with pandoc_convert.sh.
# Called by "Convert Markdown.workflow" with the selected file paths as arguments.
# install.sh copies it into the workflow bundle next to pandoc_convert.sh and templates.txt.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONVERT="$SCRIPT_DIR/pandoc_convert.sh"
PREFS="com.mdtoanything.quickaction"
TITLE="Convert Markdown"

[ $# -eq 0 ] && exit 0

# Readable name for a template, in the order the picker lists them
template_label() {
    case "$1" in
        linear) echo "Linear" ;;
        linear-tufte) echo "Linear (Tufte)" ;;
        info) echo "Info" ;;
        letter) echo "Letter" ;;
        letter-programm) echo "Letter (Programm)" ;;
        label) echo "Label" ;;
        label_technical) echo "Label (technical)" ;;
        *) echo "$1" ;;
    esac
}
template_rank() {
    case "$1" in
        linear) echo 1 ;; linear-tufte) echo 2 ;; info) echo 3 ;;
        letter) echo 4 ;; letter-programm) echo 5 ;;
        label) echo 6 ;; label_technical) echo 7 ;;
        *) echo 9 ;;
    esac
}

# Templates: the ones bundled by install.sh, plus any added since to
# ~/.pandoc/templates or next to the selected file
templates=()
while IFS= read -r t; do
    [ -n "$t" ] && templates+=("$t")
done < <(
    {
        cat "$SCRIPT_DIR/templates.txt" 2>/dev/null
        for f in "$HOME/.pandoc/templates/"*.latex "$(dirname "$1")"/*.latex; do
            [ -f "$f" ] && basename "$f" .latex
        done
    } | sort -u | while IFS= read -r t; do
        [ -n "$t" ] && echo "$(template_rank "$t") $t"
    done | sort -k1,1n -k2 | cut -d' ' -f2-
)

# Picker entries and the value each one stands for (pdf:<template>, docx, icml)
labels=() values=()
for t in "${templates[@]}"; do
    labels+=("PDF  ·  $(template_label "$t")")
    values+=("pdf:$t")
done
labels+=("Word  ·  .docx" "InDesign  ·  .icml")
values+=("docx" "icml")

last=$(defaults read "$PREFS" last 2>/dev/null || echo "pdf:linear")
default="${labels[0]}"
for i in "${!values[@]}"; do
    [ "${values[$i]}" == "$last" ] && default="${labels[$i]}"
done

if [ $# -eq 1 ]; then
    prompt="Convert “$(basename "$1")” to:"
else
    prompt="Convert $# files to:"
fi

# Show the picker; prints the chosen label, or nothing if cancelled.
# Finder shows the dialog: it is frontmost when the Quick Action runs, so the
# dialog gets keyboard focus right away.
label=$(osascript - "$TITLE" "$prompt" "$default" "${labels[@]}" <<'EOF'
on run argv
    set {theTitle, thePrompt, theDefault} to {item 1 of argv, item 2 of argv, item 3 of argv}
    set theItems to items 4 thru -1 of argv
    tell application "Finder"
        activate
        set theChoice to choose from list theItems with title theTitle with prompt thePrompt default items {theDefault} OK button name "Convert" cancel button name "Cancel"
    end tell
    if theChoice is false then return ""
    return item 1 of theChoice
end run
EOF
)
[ -z "$label" ] && exit 0

choice=""
for i in "${!labels[@]}"; do
    [ "${labels[$i]}" == "$label" ] && choice="${values[$i]}"
done
[ -z "$choice" ] && exit 0
defaults write "$PREFS" last "$choice"

template=""
case "$choice" in
    pdf:*) format="pdf"; template="${choice#pdf:}.latex"; kind="PDF ($(template_label "${choice#pdf:}"))" ;;
    docx) format="docx"; kind="Word" ;;
    icml) format="icml"; kind="InDesign" ;;
esac

if [ $# -eq 1 ]; then what="“$(basename "$1")”"; else what="$# files"; fi

notify() {
    osascript - "$TITLE" "$1" <<'EOF'
on run argv
    display notification (item 2 of argv) with title (item 1 of argv)
end run
EOF
}

notify "Converting $what to $kind…"

# Capture output in a temp file that is removed when the script exits
output=$(mktemp -t mdtoanything)
trap 'rm -f "$output"' EXIT

if "$CONVERT" -f "$format" ${template:+-t "$template"} "$@" >"$output" 2>&1; then
    notify "Converted $what to $kind."
else
    failed=$?
    if [ $# -eq 1 ]; then
        message="“$(basename "$1")” could not be converted to $kind."
    else
        message="$failed of $# files could not be converted to $kind."
    fi
    button=$(osascript - "$TITLE" "$message" "$(tail -n 15 "$output")" <<'EOF'
on run argv
    tell application "Finder"
        activate
        set theResult to display dialog (item 2 of argv) & return & return & (item 3 of argv) with title (item 1 of argv) buttons {"Copy Error", "OK"} default button "OK" with icon caution
    end tell
    return button returned of theResult
end run
EOF
)
    [ "$button" == "Copy Error" ] && pbcopy <"$output"
fi
