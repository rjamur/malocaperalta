#!/usr/bin/env bash
set -euo pipefail

DIR="${1:-_historias}"

if [[ ! -d "$DIR" ]]; then
  echo "Erro: diretório '$DIR' não encontrado." >&2
  exit 1
fi

shopt -s nullglob
arquivos=("$DIR"/*.md "$DIR"/*.html)

if [[ ${#arquivos[@]} -eq 0 ]]; then
  echo "Nenhum arquivo .md ou .html encontrado em '$DIR'."
  exit 0
fi

awk '
BEGIN { total=0; ok=0; pend=0 }
FNR==1 {
  total++; delim=0; has_img=0; has_desc=0; layout_val="NENHUM"
}
/^---[[:space:]]*$/ { delim++; next }
delim==1 && /^layout:[[:space:]]*[^[:space:]]/ {
  sub(/^layout:[[:space:]]*/, "", $0)
  sub(/[[:space:]]*$/, "", $0)
  layout_val=$0
}
delim==1 && /^image:[[:space:]]*[^[:space:]]/ { has_img=1 }
delim==1 && /^description:[[:space:]]*[^[:space:]]/ { has_desc=1 }
ENDFILE {
  if (delim < 2) {
    pend++
    printf "[SEM FRONT MATTER] %s\n", FILENAME
  } else if (!has_img || !has_desc || layout_val == "null" || layout_val == "NENHUM") {
    pend++
    faltando = ""
    if (layout_val == "null" || layout_val == "NENHUM") faltando = faltando "layout(" layout_val ") "
    if (!has_img) faltando = faltando "image "
    if (!has_desc) faltando = faltando "description"
    printf "[PENDENTE] %-52s -> %s\n", FILENAME, faltando
  } else {
    ok++
  }
}
END {
  printf "\nResumo (%s): %d analisados (.md + .html) | %d completos | %d pendentes\n", DIR_NAME, total, ok, pend
  if (pend > 0) exit 1
}
' DIR_NAME="$DIR" "${arquivos[@]}"
