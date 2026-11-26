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
\def\phone{+41 78 881 86 11}
\def\email{albert.einstein@phys.ethz.ch}
```

### Inside Input Directory

``custom_author: true`` inside the [YAML header of the input file](#markdown-input-file) overwrites the path for user variables to the input directory, i.e. the Markdown file. This allows the definition of custom variables for special usecases, or if you want to have the variables stay with the input file in general.

### Inside Tex Directory

The variables can also be defined with a custom package inside your tex directory. This makes the user variables independent of your input directory.

#### Installation

1. **Copy** the folder ``/user_variables_definition`` inside ``/latex templates`` to your tex directory (under ``texmf/`` or ``texmf-local/``): ``tex/latex/``[^1]

2. **Update** your TeX index. For TeX Live, run: ``texhash``

3. **Add**/uncomment ``\usepackage{user_variables_definition}`` and **remove**/comment ``$if(custom_author)$\input{user_variables_definition}$else$\input{\string~/AppData/Roaming/pandoc/templates/user_variables_definition.tex}%Windows$endif$`` in the selected Latex template.

[^1]: see [LaTeX/Installing Extra Packages](https://en.wikibooks.org/wiki/LaTeX/Installing_Extra_Packages) for general information on installing custom packages.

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
cv: inserts author info and changes layout accordingly [true,false]
skills: inserts author´s skills info [e.g. "English C1"]
```

Invoice items, VAT and terms of payment are written in the YAML header the same way as for ``letter-programm.latex`` (see below), so one invoice file works with both templates. The items are set as a table before the body text. A Markdown table in the body still works too.

``examples/letter_example.md`` and ``examples/invoice_example.md`` are the examples for both letter templates.

### letter-programm.latex

A letter and invoice after Karl Gerstner's invoice form for Clichés Schwitter AG (1955), set in Gerstner Programm. Everything sits on one grid of vertical lines at 10, 40, 53, 122, 146, 167 and 200 mm from the left page edge: the addressee starts at 40 mm, the sender and the title at 122 mm, letter text runs from 40 to 146 mm (invoice text from 53 mm, in the description column), and reference and date are set flush right against the line at 40 mm. A rule across the full page width separates the head from the text; it lies on the first fold (99 mm), a short mark at the left edge shows the second (198 mm).

The address is placed for a Swiss C5/6 window envelope with the window on the left (100 × 45 mm, 20 mm from the left and 15 mm from the bottom edge). Folded in thirds, the sheet can slide around in the envelope; the address stays within the area that is in the window in every position, 5 mm clear of its edges (41.5–96 mm from the left, 56–84 mm from the top). Following Swiss Post, it is set in 10 pt regular, flush left and without empty lines. Write a mention such as ``Einschreiben`` as the first line, put the postcode and town on the last line (followed by the country for letters abroad), and keep it to six lines. Keep the title to one line.

```yaml
to: addressee [line block, e.g. " |
  | NASA Headquarters
  | 300 E Street SW
  | Washington, D.C."]
date: date, set after "<city>, den"
reference: reference [e.g. "Nr. 2023.12.0004"]
label: short bold word to the left of the sender's name [e.g. "Physik"]
```

With ``invoice: true`` the column rules of the original form run down to 265 mm and the items are set in its columns: quantity, description, price and amount (the first column stays empty, as on the original). Each amount is quantity × price unless given, and the template adds them up (and the VAT, if set). Numbers may be written with thousands separators (``1'590.00``). The body text follows the total in the description column; the bank account (``\bankaccount``) and the terms of payment are set at the foot of the first page. Long invoices continue on the next pages with the column heads repeated.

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

## Scripting

The Bash script ``pandoc_convert.sh`` inside ``/script`` converts from and to the common formats ``.pdf``, ``.docx`` and ``.icml``. It allows easy control over file conversion for various formats while automating common Pandoc tasks and setting necessary arguments.
It prompts the user for an input file path, output format, desired template (if needed) and output path. Formats and templates are picked from a menu with the arrow keys or Tab, file paths complete with Tab, and pressing Return accepts the shown default.

### Setup

1. Setup default default template path, template (e.g. ``linear.latex``) and pdf-engine (e.g. lualatex) of ``pandoc_convert.sh``.

2. To make the script executable, run the following command:

```bash
chmod +x pandoc_convert.sh
```

3.  Optionally, move the script to a location in your system's PATH (e.g., /usr/local/bin) so it can be run from anywhere:

```bash
sudo mv pandoc_convert.sh /usr/local/bin/pandoc_convert
```

4. Run the script from the terminal:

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
