#!/bin/sh
# Compila os documentos de teste em tests/ e falha se algum tiver erro, referência
# indefinida ou citação indefinida. Os de tests/mensagens/ conferem os erros e avisos da
# classe: compilam uma vez e comparam o log com as linhas "% ESPERA:" e "% NAOESPERA:".
# Uso (na raiz do repositório):
#   sh scripts/run-tests.sh                 todos
#   sh scripts/run-tests.sh t7 mensagens    só os indicados (prefixo do nome antes do hífen)
#   TESTES_PARALELOS=1 sh scripts/run-tests.sh    um por vez (padrão: 4)
# O abntex2-ufv.cls é procurado em tex/ (na raiz do repositório).
set -u
raiz="$(cd "$(dirname "$0")/.." && pwd)"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) sep=';'; raiz="$(cd "$raiz" && pwd -W)" ;; # caminho no formato do Windows
  *) sep=':' ;;
esac
export TEXINPUTS="${raiz}/tex//${sep}"
cd "$raiz/tests" || exit 1
# limite de tempo por documento (evita travar o CI em caso de laço), se o timeout existir
if command -v timeout >/dev/null 2>&1; then limite="timeout 300"; else limite=""; fi

# compila um documento com um motor; imprime o resultado e devolve 1 se falhar
documento() { # $1 = nome, $2 = -pdf ou -lualatex, $3 = 1 se estrito
  nome="$1"; motor="$2"; estrito="$3"; id="$nome ($motor)"
  saida="build/${motor#-}"; tela="$saida/$nome.tela"; log="$saida/$nome.log"
  if ! $limite latexmk "$motor" -interaction=nonstopmode -outdir="$saida" "$nome.tex" < /dev/null > "$tela" 2>&1; then
    echo "FALHA: erro de compilação em $id"; tail -n 25 "$tela"; return 1
  fi
  if grep -E "^!|There were undefined references|Citation .* undefined|Please \(re\)run|Rerun to get" "$log"; then
    echo "FALHA: problemas no log de $id"; return 1
  fi
  if [ "$estrito" = 1 ]; then
    if grep -E "^Package hyperref Warning|^Class (abntex2-ufv|memoir) Warning|^LaTeX Font Warning|Font shape .* undefined" "$log"; then
      echo "FALHA: avisos no log de $id"; return 1
    fi
    if [ "$nome" = "t9-tabela-larga" ]; then
      if ! grep -q "^Overfull .hbox" "$log"; then
        echo "FALHA: $id deveria gerar Overfull \\hbox (conteúdo mais largo que a página)"; return 1
      fi
    elif grep -E "^Overfull .hbox" "$log"; then
      echo "FALHA: Overfull \\hbox no log de $id"; return 1
    fi
  fi
  echo "ok     $id"
}

# confere as mensagens da classe em uma única compilação
mensagem() { # $1 = nome (em tests/mensagens)
  nome="$1"; fonte="mensagens/$nome.tex"; saida="build/mensagens"; log="$saida/$nome.log"
  if $limite pdflatex -interaction=nonstopmode -output-directory="$saida" "$fonte" < /dev/null > /dev/null 2>&1
  then obtido=ok; else obtido=erro; fi
  esperado="$(sed -n 's/^% RESULTADO: //p' "$fonte" | tr -d '\r')"; ruim=0
  [ "$obtido" = "$esperado" ] || { echo "  resultado: $obtido (esperado: $esperado)"; ruim=1; }
  sed -n 's/^% ESPERA: //p' "$fonte" | tr -d '\r' > "$saida/$nome.sim"
  while IFS= read -r l; do
    grep -qF -- "$l" "$log" || { echo "  faltou no log: $l"; ruim=1; }
  done < "$saida/$nome.sim"
  sed -n 's/^% NAOESPERA: //p' "$fonte" | tr -d '\r' > "$saida/$nome.nao"
  while IFS= read -r l; do
    if grep -qF -- "$l" "$log"; then echo "  não deveria estar no log: $l"; ruim=1; fi
  done < "$saida/$nome.nao"
  if [ "$ruim" = 1 ]; then echo "FALHA: mensagens/$nome"; return 1; fi
  echo "ok     mensagens/$nome"
}

if [ "${1:-}" = "--um" ]; then   # uso interno: um item da fila (a linha inteira num só argumento)
  # shellcheck disable=SC2086
  set -- $2
  if [ "$1" = mensagem ]; then mensagem "$2"; else documento "$2" "$3" "$4"; fi
  exit $?
fi

# evita resíduos de execuções anteriores (e mantém os dos testes não pedidos)
[ $# -gt 0 ] || rm -rf build
mkdir -p build/pdf build/lualatex build/mensagens
quer() { # $1 = grupo; verdadeiro se nenhum filtro foi dado ou se ele foi pedido
  [ -z "$filtro" ] && return 0
  case " $filtro " in *" $1 "*) return 0 ;; *) return 1 ;; esac
}
filtro="$*"
fila="build/fila.txt"; : > "$fila"
for t in t*.tex; do
  nome="${t%.tex}"
  quer "${nome%%-*}" || continue
  rm -f build/pdf/"$nome".* build/lualatex/"$nome".*
  # t7 em diante (listagens, ilustrações, fonte, apêndices, quadros longos, ufvsetup) também
  # compilam com LuaLaTeX e não podem ter avisos da classe, do hyperref, de fontes nem
  # Overfull (t9 deve ter Overfull)
  case "$nome" in
    t[1-6]-*) echo "documento $nome -pdf 0" >> "$fila" ;;
    *) echo "documento $nome -pdf 1" >> "$fila"; echo "documento $nome -lualatex 1" >> "$fila" ;;
  esac
done
if quer mensagens; then
  rm -f build/mensagens/*
  for t in mensagens/*.tex; do n="${t#mensagens/}"; echo "mensagem ${n%.tex}" >> "$fila"; done
fi
[ -s "$fila" ] || { echo "Nenhum teste corresponde a: $filtro"; exit 1; }

# o biber (Windows) se descompacta num cache na primeira execução: duas ao mesmo tempo colidem
command -v biber >/dev/null 2>&1 && biber --version >/dev/null 2>&1
# (-I, e não -L: a imagem do CI usa o xargs do BusyBox, que não tem -L)
xargs -P "${TESTES_PARALELOS:-4}" -I ITEM sh "$raiz/scripts/run-tests.sh" --um ITEM < "$fila" > build/resultado.txt 2>&1
cat build/resultado.txt
falhas="$(grep -c '^FALHA' build/resultado.txt)"; oks="$(grep -c '^ok ' build/resultado.txt)"
total="$(grep -c '' "$fila")"
echo "Testes: $total  ok: $oks  falhas: $falhas"
[ "$oks" -eq "$total" ]
