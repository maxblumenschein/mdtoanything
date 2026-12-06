# Markdown to PDF (or Almost Anything Else)

Using Pandoc and custom Latex templates to convert Markdown files (.md) to PDF, Word (.docx), InDesign (.icml) or almost anything else.

# Setup

## Quick Start (macOS)

Open Terminal in this folder and run the setup wizard:

```bash
bash setup.sh
```

It walks you through everything needed on a fresh Mac and installs only what is missing:

1. Homebrew
2. Pandoc and pandoc-crossref
3. LaTeX (MacTeX or BasicTeX with the packages the templates need)
4. The templates and your personal details (opened in TextEdit for editing)
5. A check of the fonts each template uses
6. The ``pandoc_convert`` Terminal command
7. The Finder Quick Action
8. The templates for new files in Zed (if Zed is installed)
9. A test conversion of the examples, saved to ``~/Desktop/mdtoanything test``

Run it again any time to check or repair the setup. The sections below describe the individual parts in detail.

## User Defined Variables

The template files use variables to insert recurring information like author name or address. By default the variables are defined by ``user_variables_definition.tex`` inside the Pandoc ``/templates`` folder.

Change the corresponding variables to your individual data:

```latex
% define variables %
\def\name{Albert Einstein}
\def\institution{ETH Zürich}
\def\department{Institut für Teilchenphysik und Astrophysik}
\def\street{Otto-​Stern-Weg 5}
\def\city{Zürich}
\def\zipcode{CH-8093}
\def\zipcity{\zipcode\nobreakspace\city} % order as written in the address's country, e.g. \city\nobreakspace\zipcode
\def\phone{+41 78 881 86 11}
\def\email{albert.einstein@phys.ethz.ch}
```

### Inside Input Directory

``custom_author: true`` inside the [YAML header of the input file](#markdown-input-file) overwrites the path for user variables to the input directory, i.e. the Markdown file. This allows the definition of custom variables for special usecases, or if you want to have the variables stay with the input file in general.

## Fonts

Custom high-quality fonts are used for typesetting:
1. ``info.latex``:
    - ABC Diatype
    - ABC Diatype Mono
2. ``linear.latex``:
    - Söhne
    - LL Bradford
    - LL Bradford Mono
3. ``linear-tufte.latex``:
    - LL Bradford
    - LL Bradford Mono
4. ``letter.latex``:
    - ABC Social
    - ABC Social Extended
5. ``letter-programm.latex``:
    - Gerstner Programm

Pandoc assumes these fonts to be installed on your system:

- macOS: ``/Library/Fonts/`` or ``~/Library/Fonts/``
- Windows: ``C:\\Windows\Fonts``

On macOS, ``pandoc_convert.sh`` also finds fonts activated through a font manager, wherever the font files are stored. Before each conversion it links all fonts macOS reports as active into ``~/Library/Caches/mdtoanything/fonts``, where LuaTeX can find them. Fonts activated after a conversion are picked up on the next run.

### Custom Font Paths

If you intend to use these or other fonts not located in the standard system folders, you need to specify the location of the font files inside the latex template:

```latex
% define path-variables %
\def\fontpath{/windows/fonts}
```

Then include the custom font path inside the font settings:

```latex
\setmainfont[
Path = \fontpath,
ItalicFont = ABCDiatype-RegularItalic.otf,
BoldFont = ABCDiatype-Bold.otf,
BoldItalicFont  = ABCDiatype-BoldItalic.otf]
{ABCDiatype-Regular.otf}
```

## Latex Template File

For offline-functionality copy the desired template files to the ``/templates`` folder inside the Pandoc user data directory. On *nix and macOS systems this will most likely be: ``$HOME/.pandoc``. On Windows the default user data directory likely is ``$HOME\AppData\Roaming\pandoc``. You can find the user data directory on your system by looking at the output of ``pandoc --version``.

## Markdown Input File

Specify general information like date, title, language in the input Markdown file using a YAML header:

```yaml
---
title: The Triangulation of Titling
author: Max Blumenschein
date: \today

lang: de

documentclass: article

bibliography: "./literature.bib"
csl: "https://raw.githubusercontent.com/maxblumenschein/slick-csl/main/me.csl"
---
```

Available YAML-variables vary from template to template. For a full list see below:

### General (info.latex, linear.latex, linear-tufte.latex, letter.latex)

```yaml
title: main title

custom_author: user defined variables inside input directory [true,false]

date: date [e.g. "\today"]
address: features full address [true,false]

project: works like a subtitle
abstract: abstract to be printed on title page

documentclass: style of document formatting [report,article]

toc: table of content [true,false]
lof: list of figures [true,false]
lot: list of tables [true,false]
apx: attach file to output document ["path/to/file"]

bibliography: path to bibliography-file [e.g. "example.bib"]
nocite: prints all bibliographic entries, if cited or not ['@*']
csl: citation style
cref: latex cross-referencing [true,false]
```

### linear.latex

```yaml
titlepage: inserts a page break after the titlepage [true,false]
```

### linear-tufte.latex

A variation of ``linear.latex`` after Edward Tufte's books ([tufte-latex](https://github.com/tufte-latex/tufte-latex), [tufte-css](https://github.com/edwardtufte/tufte-css)): a narrower text column with a wide margin column on the right, ragged-right text, headings in Bradford italic. Footnotes become sidenotes in the margin, next to the line they belong to, and figure captions are set in the margin beside the figure. Headings are not numbered unless ``numdepth`` is set.

It takes the same YAML variables as ``linear.latex``. The margin can also be used with LaTeX inside the Markdown file:

```latex
\marginnote{Unnumbered note in the margin.}
\newthought{The opening words} of a paragraph in small caps.
```

Environments, written as raw LaTeX blocks:

- ``fullwidth``: text, tables and figures across the text and the margin column.
- ``marginfigure`` and ``margintable``: a small figure or table in the margin, written in LaTeX (``\includegraphics``, ``tabular``, ``\caption``).

````markdown
```{=latex}
\begin{fullwidth}
```

This paragraph and the figure below span the full width.

![A wide figure.](figure.jpg)

```{=latex}
\end{fullwidth}
```
````

Notes are kept on the page: when the margin is full, they move up or on to the next page instead of running off the bottom.

### letter.latex

```yaml
to: addressee
[e.g. " |
  | NASA Headquarters
  | 300 E Street SW
  | Washington, D.C."]
invoice: include bank account information before complimentary close [true,false]
reference: reference code, set after the date [e.g. "Nr. 2023.12.0004"]
cv: sets the file as a CV: name, address, born, contact, skills and photo (\portraitpath) at the top [true,false]
skills: skills, below the contact [e.g. "Sprachen: Deutsch, Englisch (C1)"]
```

In a CV, ``\born`` (date and place of birth, from the user variables) is set as "Geboren: …" in the head. Facts are definition lists (``Label``, then ``: text`` on the next line), set like entry headings: the label between rules, the text directly below it. Entry headings (``## 1901--1909: Patentamt Bern``) and sections (``#``) are set as framed headings. The same file works with ``letter-programm.latex`` (see below), e.g. ``examples/cv_example.md``.

Invoice items, VAT and terms of payment are written in the YAML header the same way as for ``letter-programm.latex`` (see below), so one invoice file works with both templates. The items are set as a table before the body text. A Markdown table in the body still works too.

``examples/letter_example.md``, ``examples/invoice_example.md`` and ``examples/cv_example.md`` are the examples for both letter templates.

### letter-programm.latex

A letter and invoice after Karl Gerstner's invoice form for Clichés Schwitter AG (1955), set in Gerstner Programm on a grid of columns and 13 pt lines. The address fits a Swiss C5/6 window envelope (window left): at most six lines, a mention such as ``Einschreiben`` first, postcode and town last. The construction is described in the template. All measures (type sizes, baseline, columns, inset, rules, grid lines and envelope) are set under ``PARAMETERS`` at the top of the template; every position is derived from them.

```yaml
to: addressee [line block, e.g. " |
  | NASA Headquarters
  | 300 E Street SW
  | Washington, D.C."]
date: date, set after "<city>, den"
reference: reference, repeated on later pages [e.g. "Nr. 2023.12.0004"]
label: short bold word to the left of the sender's name [e.g. "Physik"]
short-title: shorter title for the header of later pages
grid: shows grid lines and the envelope window [true,false]
csquotes: quotes after the language, e.g. «…» for "lang: de-CH" [true,false]
```

With ``invoice: true`` the items are set in the columns of the original form, summed up (with VAT, if set), with the bank account (``\bankaccount``) and terms of payment at the foot:

```yaml
invoice: true
currency: currency in the column heads and the total [default "CHF"]
items:
  - qty: 1.5                # quantity, may carry a short unit ("1.5 h", "2 Tage")
    text: Gedankenexperiment # description
    price: 100.00            # price per unit
  - text: Miete, Rechenleistung
    amount: 1'590.00         # fixed amount instead of qty × price
vat: VAT rate in percent, adds subtotal and VAT lines [e.g. 8.1]
vat-label: label of the VAT line [default "MWST" / "VAT"]
terms: terms of payment [default "Zahlbar innert 30 Tagen ohne Abzug."]
```

With ``cv: true`` the same file as for ``letter.latex`` is set as a CV, built from two kinds of rows, both set like the reference and date: a label flush right before the rule at 40 mm, the text in the text column. Name, address and contact are in the letterhead; without an addressee (``to``) the addressee's area stays empty and there is no fold mark. The template sets no photo.

- **Periods**: an entry heading such as ``## 1901--1909: Patentamt Bern`` sets the period as the label and the title in the regular weight (only sections are bold); its description follows below. A heading without ``: `` is set in the text column only.
- **Facts**: a definition list, one row per term. ``\born`` (date and place of birth, from the user variables) and ``skills`` are the first rows, directly below the title. A long label wraps onto more lines.

Sections (``#``) are bold headings in the text column. An entry moves to the next page as a whole if it fits there; a page that continues a section starts with its heading, and with the entry's heading if an entry continues, each with "(Fortsetzung)" / "(continued)". A manual page break (``---``) ends the section, e.g. before a new one such as "Work samples".

```markdown
# Berufliche Tätigkeit

## 1914--1932: Professor an der Universität Berlin
Weiterentwicklung der allgemeinen Relativitätstheorie.

# Kenntnisse

Sprachen
: Deutsch (Muttersprache), Englisch (C1)

Software
: LaTeX, Python

# Persönliches

Interessen
: Violine, Segeln
```

```yaml
cv: true
skills: skills, the first fact row after \born [line block, e.g. " |
  | Sprachen: Deutsch, Englisch (C1)"]
```

## Scripting

The Bash script ``pandoc_convert.sh`` inside ``/script`` converts from and to the common formats ``.pdf``, ``.docx`` and ``.icml``. It allows easy control over file conversion for various formats while automating common Pandoc tasks and setting necessary arguments.
It prompts the user for an input file path, output format, desired template (if needed) and output path. Formats and templates are picked from a menu with the arrow keys or Tab, file paths complete with Tab, and pressing Return accepts the shown default.

### Setup

``setup.sh`` installs the script as the ``pandoc_convert`` command (step 6). The default template path, template and PDF engine are set at the top of ``pandoc_convert.sh``.

Run it from the terminal:

```
pandoc_convert
```

Without arguments the script prompts for everything. It can also run non-interactively, converting one or more files at once:

```bash
pandoc_convert -f pdf -t letter.latex letter.md
pandoc_convert -f docx notes.md report.md
```

### Finder Quick Action (macOS)

Convert Markdown files straight from Finder:

1. Install the Quick Action:

```bash
finder/install.sh
```

2. Right-click one or more ``.md`` files → **Quick Actions** → **Convert Markdown…**, pick a target from the list (e.g. ``PDF – letter``, ``Word (.docx)``) using the arrow keys and Return. Your last choice is preselected next time. The first time, macOS asks to let the Quick Action control Finder (it shows the dialog); allow it. The output is saved next to each input file. Failed conversions show the error in a dialog; no log files are kept.

macOS doesn't let Quick Actions run scripts from protected folders like ``~/Documents``, so ``install.sh`` copies the scripts into the workflow bundle in ``~/Library/Services``. Re-run ``finder/install.sh`` after changing ``pandoc_convert.sh`` or adding templates. If macOS asks whether the Quick Action may access a folder, allow it so it can read your Markdown files. To remove the Quick Action, run ``finder/uninstall.sh``.

### Zed Templates

Start new files from a template in the [Zed](https://zed.dev) editor. The templates in ``zed/templates`` (``letter``, ``invoice``, ``notes``, ``text``, ``label``) contain the YAML header for the matching LaTeX template; ``letter`` and ``invoice`` work with both letter templates. ``text`` lists every available variable, with the optional ones commented out.

1. Install the snippets:

```bash
zed/install.sh
```

2. Create a file: ``Cmd-N``, type ``tpl-letter``, press Return, then ``Tab`` through the fields. ``Cmd-S`` asks where to save the file.

``install.sh`` adds the snippets to ``~/.config/zed/snippets/snippets.json``. Your other snippets are kept, and the previous file is backed up as ``snippets.json.bak``. Comments in this file are lost when it is rewritten. Tasks added to ``~/.config/zed/tasks.json`` by earlier versions are removed. Re-run ``zed/install.sh`` after changing a template. To remove the entries, run ``zed/uninstall.sh``.



# Terms of Use

This project is licensed under a Creative Commons license CC BY-NC-ND 4.0. The material may be distributed under the following conditions: Attribution “Markdown to PDF (or Almost Anything Else)”, no commercial use, no editing or modification.
