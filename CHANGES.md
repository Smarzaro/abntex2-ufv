# Changes

## 2.0 (2026-12-23)

- **Breaking: single file.** The package `abntex2-ufv.sty` no longer exists; its code is now
  part of `abntex2-ufv.cls`. Documents that use `\documentclass{abntex2}` with
  `\usepackage{abntex2-ufv}` must switch to `\documentclass{abntex2-ufv}`. Documents that
  already use the class need no change: the page layout is the same as in 1.8. A leftover
  `\usepackage{abntex2-ufv}` (or `abntex2-UFV`) on top of the class is ignored with a
  warning, even if an old copy of the `.sty` is still in the folder or in the installation.
- **Changed: `\preambuloUFV{tcc}{...}`** now takes only the program name and adds "bacharel
  em" itself, as `bacharelado` already did. If the degree is already in the argument (1.x
  style, `{bacharel em ...}`) it is not repeated, so old documents print the same text.
- New `\ufvsetup{titulo = {...}, autor = {...}, ...}`: all thesis data in one place. Keys:
  `titulo`, `autor`, `orientador`, `orientadora`, `coorientador`, `coorientadora`, `membro`
  (repeatable), `databanca`, `tipo`, `preambulo`, `curso`, `campus`, `instituicao`, `sigla`,
  `local`, `data`. The institution goes in brackets before the name (`membro = {[UFV] Dra.
  Nome}`). The individual commands still work.
- New `\imprimirpretextuais` (cover, title page and approval page; the starred form omits the
  approval page, for project proposals), `\imprimirlistas` (only the lists of figures,
  charts, graphs, code, tables, acronyms and abbreviations that have entries, with PDF
  bookmarks) and `\imprimirsumario`.
- Defaults for the institution, campus, program, city, year (current) and descriptive note
  (`tcc`). To print no note, use `\preambulo{}`.
- Clear messages: invalid `fonte=` value (error), unknown class option, missing `\titulo` or
  `\autor` (error naming the command, instead of "Undefined control sequence \theauthor"),
  missing advisor or examiners, unknown `\ufvsetup` key, and a preamble command that
  redefines `\codigo`, `\quadro` or another command used by an environment of the class.
- `\orientador[Orientadora:]{Name}` (abntex2 syntax, label ending with a colon) is taken as the
  label; it used to be printed as the institution.
- `\listadesiglas` and `\listadeabreviaturas` print nothing when no entry was used (they used
  to print a heading over an empty list).
- Fix: `\imprimirfolhaderosto` no longer takes the next token as an argument (a bug in
  abntex2). Without a blank line after it, the approval page was printed before the title page.
- PDF metadata: language (`pt-BR`) and keywords (from `\palavraschave`).
- The descriptive note on the title and approval pages is justified, no longer ragged right.
- Template rewritten with the new commands, plus `\cod{...}` for long inline code that breaks
  at any character.
- Tests: `tests/mensagens/` checks errors and warnings; `t3` is now the migration test and
  `t14` covers the new commands. `scripts/run-tests.sh` runs tests in parallel and accepts the
  names of the tests to run.

## 1.8 (2026-11-02)

- New environments `quadrolongo` and `tabelalonga` for charts (quadros) and tables that
  break across pages. They take the same title and footer arguments as `ilustracao` and
  `tabela`, plus the column specification, and are used outside a float:
  `\begin{quadrolongo}{\caption[short]{Title}\label{...}}{\fonte{...}}{<columns>}`. The
  header rows come first and `\cabecalhofim` separates them from the body; the header is
  repeated on every page. The content is an `xltabular` (longtable with `X` columns) as wide
  as the line, so the document must load `\usepackage{xltabular}`; without it, using the
  environment gives an error that says what to add (likewise for `\rowcolor`/`\cellcolor`
  without `colortbl`). The class itself still loads no table package.
- The title is typeset by the same memoir caption code as in `ilustracao`: `quadrolongo`
  uses the `quadro` counter and the List of charts, `tabelalonga` the `table` counter and
  the List of tables, numbered in sequence with the floats, with the same list entries,
  `[short]` titles, `\label`/`\autoref` and hyperref anchors at the title. Title style,
  single spacing, caption skips and footer (`\fonte`, `\legenda`, `\nota`, at the end of the
  last page only, flush left) are the same as in `ilustracao` (centered title) and `tabela`
  (title flush left, content in `\IBGEtabfontsize`); a short chart typeset both ways looks
  the same.
- Continuation marks (IBGE tabular presentation rules, 1993): "continua" at the foot of
  every page but the last, "continuação" above the repeated header and "conclusão" at the
  end of the last page, all flush right; a table that fits on one page gets no mark. The
  first and last pages are recorded in the `.aux` file (the usual "Label(s) may have
  changed" rerun warning applies). The texts are `\continuaname`, `\continuacaoname` and
  `\conclusaoname`; `\ufvmarcascontinuacao[quadros|tabelas]{sim|nao}` turns the marks on or
  off. They are on by default in both environments; whether charts (quadros) should carry
  them is left to the advisor, according to the UFV library manual (section 4.9).
- Group rows in the body (`\multicolumn` with optional `\rowcolor`) need nothing special:
  ending them with `\\*` keeps them from being left alone at the foot of a page.
- Fix: in `tabela`, the line break after `\begin{tabela}{...}{...}` became a space
  (2.5pt in the reduced font) before the table, because `\IBGEtabfontsize` came after the
  `\ignorespaces` of the box. A table as wide as the text (`tabularx` with `\linewidth`)
  overflowed the margin (Overfull `\hbox`); a table of natural width was shifted 2.5pt to
  the right of its title and footer. The environment now ignores that space, so documents
  no longer need a `%` at the end of the `\begin{tabela}` line. `ilustracao` was not
  affected.
- Tests: `t12` (numbering, lists, 120-row chart in portrait and in landscape, 3-page table,
  side-by-side comparison) and `t13` (the same body with `twoside`, `openany` and
  `fonte=arial`).

## 1.7 (2026-10-26)

- **Breaking for documents that relied on the class loading packages (1.5 and 1.6):** the
  class now loads only what it needs itself (`fontenc`, `indentfirst`, `acro`, `silence`,
  `etoolbox`). `graphicx`, `csquotes`, `microtype`, `booktabs`, `tabularx`, `multirow`,
  `biblatex` and `xurl` are no longer loaded by the class; load them in the document
  preamble, as the template does. This also lets TeXstudio and LaTeX Workshop recognize their
  commands. The `\graphicspath{{imagens/}}` declaration moved to the template.
- The class option `nobiblatex` is obsolete and ignored with a warning.
- Class options are now declared with the kernel `\DeclareKeys` (requires LaTeX 2022-06 or
  newer).
- The class now sets, as defaults that the document can override: link colors
  (`\hypersetup`), PDF title/author/subject from `\titulo`, `\autor` and the preamble note,
  `\frenchspacing` and `\urlstyle{same}` (when `biblatex` is loaded).
- Removed the old `\setlength{\bibparsep}{10pt}`: in a list the space between items is
  `\itemsep + \parsep`, so it made the gap between references larger than one blank line;
  the biblatex default (0pt) with biblatex-abnt's `\bibitemsep` (one baseline) is correct.
- New macro `\ufvversion`; `scripts/check-version.sh` checks it.
- Template: cleaner preamble in numbered sections (packages, acronyms, thesis data),
  magic comments for TeXstudio/VS Code (`pdflatex`, `biber`); no code-listing block (see the
  resources guide).
- Documentation: migration section (Appendix C) updated for 1.7.
- Fix: `ilustracao` (and `tabela`) with the optional width argument, e.g.
  `\begin{ilustracao}[\linewidth]`, now typesets its content in a `minipage` of that width
  (the argument is the width of the illustration, no longer only a minimum width of the
  title and footer). Before, a `listings` listing inside it was typeset at the natural width
  of its longest line: `breaklines` was ignored, the box overflowed the margin (Overfull
  `\hbox`) and the caption was shifted. Without the argument nothing changes (natural width),
  and content wider than the given width still produces an Overfull `\hbox`. Documents
  that wrapped each listing in `minipage{\linewidth}` keep working and can drop it.
- Fix: the `listings` patch for an indented `\end{lstlisting}` was never applied (the
  `\ifboolexpr`/`test{\ifdefined...}` guard was always false), so the warning "O listings
  mudou" appeared in every run. The guard now works; the patch is applied (the blank line
  with `keepspaces=true` still exists in listings 1.11b) and the warning is gone.
- No more `Token not allowed in a PDF string: removing \uppercase` (hyperref) in the
  first chapter of appendices and annexes: `\uppercase` is disabled in PDF bookmarks only.
- The class filters the harmless `memoir` deprecation warning for `\settocpreprocessor`
  (used by `abntex2`, still working).
- Documentation and template: the monospaced font is `FiraMono` with `lining` figures
  (`\usepackage[scaled=0.88,lining]{FiraMono}`); comparison with other fonts, advice on long
  `\texttt` terms (`\path`; `beramono` with `scaled=0.81` listed as an alternative) and migration note in the guide (Appendices C and D).
- Tests: `t7` to `t11` (listings, narrow figure, wide table that must keep warning,
  monospaced font, appendices), also compiled with LuaLaTeX by `scripts/run-tests.sh`,
  which now fails on class/hyperref/font warnings and on unexpected Overfull `\hbox`.

## 1.6.1 (2026-10-14)

- Fix: `\autoref` printed English names ("Figure", "Table", "Appendix") unless
  `brazilian` was given in `\documentclass[...]`. The class now propagates the languages
  (Brazilian Portuguese as main language, English as additional) to the global options of
  the document, so hyperref and babel receive them. A regression check was added to the
  tests.
- The template (`doc/template/template.tex`) is now a single file with the whole text
  inside; the tip on splitting the text into files with `\input` is kept as a comment.

## 1.6 (2026-10-13)

- Repository and package layout reorganized for CTAN: `tex/` (class and package),
  `doc/` (documentation with the complete example thesis, and `doc/template/`, the empty
  template).
- Documentation is now `doc/abntex2-ufv.pdf` (was `guia-abntex2-ufv.pdf`); the example
  files are in `doc/example/` with the prefix `example-`; the template is
  `doc/template/template.tex` (was `modelo-tcc/modelo-tcc.tex`).
- Downloadable Overleaf projects renamed to `abntex2-ufv-template.zip` and
  `abntex2-ufv-example.zip`.
- Text files use LF line endings.

## 1.5 (2026-10-13)

- New class `abntex2-ufv.cls`: sets the defaults of the UFV manual (12pt, A4, one-sided,
  Brazilian Portuguese), loads the packages every thesis needs, and configures
  biblatex-abnt. Options: `twoside`, `openany`, `10pt`/`11pt`, `fonte=arial|cm`,
  `capacampus`, `nobiblatex`.
- Images go in the `imagens/` folder (`\graphicspath`).
- Loading `abntex2-ufv.sty` directly with `\usepackage` is deprecated and issues a
  warning; **it will be discontinued in version 2.0**. Migration steps are in the
  documentation (Appendix C).
- Empty template and example thesis updated to the UFV manual 2026-2 (NBR 14724/2025,
  6023/2025, 10520/2023).

## 1.3.1 and earlier

- Versions 1.0 to 1.3.1 provided only `abntex2-UFV.sty` for the abnTeX2 class, with the
  template `UFV-modelo-TCC.tex`.
