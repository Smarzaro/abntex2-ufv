# abntex2-ufv
[![build](https://github.com/Smarzaro/abntex2-ufv/actions/workflows/build.yml/badge.svg?branch=master)](https://github.com/Smarzaro/abntex2-ufv/actions/workflows/build.yml)
[![release](https://img.shields.io/github/v/release/Smarzaro/abntex2-ufv)](https://github.com/Smarzaro/abntex2-ufv/releases/latest)
[![License: LPPL 1.3c](https://img.shields.io/badge/license-LPPL%201.3c-blue.svg)](https://www.latex-project.org/lppl.txt)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.23345952.svg)](https://doi.org/10.5281/zenodo.23345952)
[![CTAN](https://img.shields.io/ctan/v/abntex2-ufv)](https://ctan.org/pkg/abntex2-ufv)


**Version 2.0** (2026-12-23)

**Summary (English):** abntex2-ufv is a LaTeX class, built on top of the
abnTeX2 class, for undergraduate final theses (TCC) of the Information
Systems program at the Federal University of Viçosa (UFV), Rio Paranaíba
campus, Brazil. It implements the formatting rules of the UFV
normalization manual (2026-2 edition; ABNT NBR 14724/2025, NBR 6023/2025
and NBR 10520/2023): page layout, fonts, section headings, cover, title
and approval pages, abstract, lists of figures/tables/charts/code, acronym
list (via `acro`), glossary, figure/table/chart captions with source and
notes, and biblatex-abnt tweaks. The class is a thin layer: it sets the
defaults (12pt, A4, one-sided, Brazilian Portuguese), loads only what it
needs itself (the author's own packages, such as graphicx and biblatex, are
loaded in the document preamble, as in the template). Since version 2.0
everything is in a single file, `abntex2-ufv.cls`; the old package
`abntex2-ufv.sty` no longer exists. It requires LaTeX 2022-06 or newer
(`\DeclareKeys`). The documentation (in Portuguese)
contains a complete example thesis, and an empty template is included.

This material is subject to the LaTeX Project Public License 1.3c.
Author: Rodrigo Smarzaro. Documentation: `doc/abntex2-ufv.pdf`.

---

Classe LaTeX para os Trabalhos de Conclusão de Curso (TCC) do curso de
Sistemas de Informação da Universidade Federal de Viçosa (Campus Rio
Paranaíba), baseada na classe abnTeX2 e no *Manual de Normalização de
Trabalhos Acadêmicos* da UFV (edição 2026-2; ABNT NBR 14724/2025, NBR
6023/2025 e NBR 10520/2023).

```latex
\documentclass{abntex2-ufv}
```

Os padrões já seguem o manual: 12pt, A4, impressão só no anverso e
português do Brasil. A classe cuida do layout e carrega só o que ela mesma
precisa (`fontenc`, `indentfirst`, `acro`); os pacotes de uso do autor
(`graphicx`, `csquotes`, `microtype`, `biblatex` com o estilo `abnt` e os de
tabelas) ficam no preâmbulo do documento, como no template, onde o editor os
reconhece e você controla as opções.

## Conteúdo

| Arquivo/pasta | Descrição |
|---|---|
| `tex/abntex2-ufv.cls` | a classe, em arquivo único: opções, layout do manual, dados do trabalho, capa e folhas, listas, siglas, glossário, ilustrações, tabelas e quadros, ajustes do biblatex-abnt |
| `doc/abntex2-ufv.pdf` | **documentação** com um trabalho de exemplo completo, dicas de metodologia científica e de uso da classe, e exemplos de referências, tabelas e quadros (fontes: `doc/abntex2-ufv.tex` e `doc/example/`) |
| `doc/template/` | **template (modelo vazio)**: copie esta pasta e escreva o seu trabalho |
| `CHANGES.md` | histórico de versões |

## Uso

Opções (todas opcionais): `twoside`, `openany`, `11pt`, `10pt`,
`fonte=arial` ou `fonte=cm` e `capacampus`.

```latex
\documentclass[twoside, fonte=arial]{abntex2-ufv}
```

Um trabalho completo, com os elementos pré-textuais, fica assim:

```latex
\documentclass{abntex2-ufv}
% ... pacotes (graphicx, csquotes, biblatex etc.; veja o template)
\ufvsetup{
  titulo     = {Título do trabalho},
  autor      = {Nome do Autor},
  orientador = {Nome do Orientador},
  membro     = {Dr. Nome do Membro da Banca},
  membro     = {[UFV] Dra. Nome do Membro da Banca},
}
\begin{document}
\imprimirpretextuais   % capa, folha de rosto e folha de aprovação
% ... resumos
\imprimirlistas        % só as listas (figuras, quadros, siglas...) que têm itens
\imprimirsumario
\textual
\chapter{Introdução}
% ...
\end{document}
```

Os comandos de antes (`\titulo`, `\autor`, `\imprimircapa`, `\listoffigures*` etc.)
continuam valendo. Instituição, *campus*, curso, cidade e ano já vêm preenchidos.

> **Versão 2.0.** O `abntex2-ufv.sty` deixou de existir. Documentos com
> `\documentclass{abntex2}` + `\usepackage{abntex2-ufv}` precisam trocar as duas
> linhas por `\documentclass{abntex2-ufv}` (veja
> [Migração](#migração-para-a-versão-20)).

Para começar um trabalho, use a pasta `doc/template`:

```bash
cd doc/template
latexmk
```

As imagens do trabalho ficam na pasta `imagens/` (o template já declara
`\graphicspath{{imagens/}}`): basta `\includegraphics{arquivo}`, sem o
nome da pasta.

O `latexmkrc` grava o PDF na própria pasta e os arquivos auxiliares em
`build/` (ignorada pelo git), e procura o `abntex2-ufv.cls` em `../../tex`.
Se o pacote estiver instalado, ou se copiar o template para outro lugar
junto com o `.cls`, apague a linha `ensure_path` do `latexmkrc`.

## Migração para a versão 2.0

**Quem já usa `\documentclass{abntex2-ufv}` (1.5 a 1.8)** só precisa trocar o
`abntex2-ufv.cls` e apagar o `abntex2-ufv.sty` da pasta. Quem está na 1.5 ou 1.6 deve
também carregar os pacotes que a classe deixou de carregar na 1.7 (veja abaixo).

**Quem usa `\documentclass{abntex2}` com o pacote** segue os passos abaixo (o passo a
passo completo está no Apêndice C da documentação, [`abntex2-ufv.pdf`](doc/abntex2-ufv.pdf)):

1. Copie o `abntex2-ufv.cls` da versão 2.0 e apague os `abntex2-UFV.sty` e
   `abntex2-ufv.sty` antigos.
2. Troque `\documentclass[...]{abntex2}` por `\documentclass{abntex2-ufv}`.
   Remova as opções que já são padrão (`12pt`, `a4paper`, `oneside`,
   `openright`, `english`, `brazilian`) e leve as opções do pacote
   (`fonte=`, `capacampus`) para os colchetes da classe.
3. Apague `\usepackage{abntex2-UFV}`, `fontenc` e `indentfirst` (a classe os
   carrega), além de `inputenc` (desnecessário) e `lmodern`: se o `lmodern` ficar, o
   texto sai em Latin Modern, sem nenhum aviso, e não em Times ou Arial, como pede o
   manual. Mantenha os demais pacotes no preâmbulo.
4. Mantenha o `biblatex` e o `xurl` no preâmbulo; apague `\urlstyle{same}`,
   `\setlength{\bibparsep}{10pt}` (deixava as referências mais afastadas que uma
   linha em branco) e `\setlength{\emergencystretch}` (a classe define o resto).
5. Apague o filtro do aviso do `babel` (`silence`/`\WarningFilter`).
6. Mova as imagens para a pasta `imagens/` e declare
   `\graphicspath{{imagens/}}` no preâmbulo.
7. Apague o `\hypersetup` e o `\frenchspacing` do modelo antigo (a classe já os
   define).
8. Compile e leia os avisos da classe (`Class abntex2-ufv Warning`): eles dizem o que falta
   ou o que ainda pode ser apagado.

> **Da 1.5/1.6 para a 1.7:** a classe deixou de carregar `graphicx`, `csquotes`,
> `microtype`, `booktabs`, `tabularx`, `multirow` e `biblatex`. Acrescente-os ao
> preâmbulo (veja o `doc/template/template.tex`). A opção `nobiblatex` foi
> removida (é ignorada com um aviso).

Antes e depois:

```latex
% versão 1.3.1
\documentclass[12pt, openright, oneside, a4paper, english, brazilian]{abntex2}
\usepackage{abntex2-UFV}
% ... fontenc, indentfirst, graphicx, csquotes, microtype, booktabs, tabularx,
% multirow, biblatex, xurl, \setlength{...}

% versão 1.7 ou posterior
\documentclass{abntex2-ufv}
\usepackage{graphicx}
\graphicspath{{imagens/}}
\usepackage{csquotes}
\usepackage[final]{microtype}
\usepackage[backend=biber, style=abnt, uniquename=init, giveninits,
            repeatfields, justify, noslsn]{biblatex}
\usepackage{xurl}
\addbibresource{referencias.bib}
```

## Download e Overleaf

Cada versão é publicada em [Releases](https://github.com/Smarzaro/abntex2-ufv/releases) com três arquivos:

| Arquivo | Para quê |
|---|---|
| [`abntex2-ufv-template.zip`](https://github.com/Smarzaro/abntex2-ufv/releases/latest/download/abntex2-ufv-template.zip) | projeto vazio (template), pronto para começar o trabalho |
| [`abntex2-ufv-example.zip`](https://github.com/Smarzaro/abntex2-ufv/releases/latest/download/abntex2-ufv-example.zip) | documentação com o trabalho de exemplo completo |
| `abntex2-ufv.zip` | pacote no formato da CTAN |

No **Overleaf**: *New Project* → *Upload Project* → escolha
`abntex2-ufv-template.zip` (ou o do exemplo). O projeto já traz o `abntex2-ufv.cls`
na raiz; use o compilador pdfLaTeX (o `biber` roda automaticamente).
Os links `.../releases/latest/download/...` sempre apontam para a versão mais recente.
As versões 1.5 e anteriores usam os nomes antigos (`abntex2-ufv-modelo.zip` e
`abntex2-ufv-guia.zip`).

## Requisitos

LaTeX de junho de 2022 ou mais recente (TeX Live ou MiKTeX 2022+), pdfLaTeX,
`biber` e os pacotes `abntex2`, `biblatex-abnt`, `acro`, `tgtermes`/`tgheros`,
`silence` e `etoolbox` (usados pela classe); o template usa também `csquotes`,
`microtype`, `graphicx`, `biblatex` e `xurl`. Todos estão incluídos no MiKTeX e
no TeX Live completo. A documentação usa ainda `booktabs`, `tabularx`,
`multirow`, `tikz`, `pgfplots`, `listings`, `tcolorbox`, `siunitx`, `xltabular`
e `colortbl`.

## Como citar

Use o botão **Cite this repository** do GitHub (arquivo
[`CITATION.cff`](CITATION.cff)) ou o DOI do Zenodo, que reúne todas as versões:
[10.5281/zenodo.23345952](https://doi.org/10.5281/zenodo.23345952).

Entrada completa para o `biblatex` (tipo `@software`; copie para o seu `referencias.bib`
e atualize `version` e `date` para a versão que você usou):

```bibtex
@software{smarzaro_abntex2-ufv,
  author       = {Smarzaro, Rodrigo},
  title        = {abntex2-ufv: classe {LaTeX} para trabalhos de conclusão de curso de
                  Sistemas de Informação da {UFV} ({Campus} Rio Paranaíba)},
  shorttitle   = {abntex2-ufv},
  version      = {2.0},
  date         = {2026-12-23},
  year         = {2026},
  organization = {Universidade Federal de Viçosa},
  location     = {Rio Paranaíba},
  url          = {https://github.com/Smarzaro/abntex2-ufv},
  doi          = {10.5281/zenodo.23345952},
  license      = {LPPL-1.3c},
  note         = {Classe LaTeX baseada no abnTeX2},
  langid       = {brazilian},
  keywords     = {LaTeX, abnTeX2, ABNT, UFV, TCC},
}
```

O DOI acima é o *conceito* (todas as versões); para citar uma versão específica, use o
DOI dela na página do Zenodo.

## Autor

- Rodrigo Smarzaro ([Universidade Federal de Viçosa](https://www.ufv.br))

## Licença

Distribuído sob a [LaTeX Project Public License (LPPL), versão 1.3c ou
posterior](https://www.latex-project.org/lppl.txt); veja o arquivo
[`LICENSE`](LICENSE) no repositório. Veja <https://github.com/abntex/abntex2/>
para a classe abnTeX2.
