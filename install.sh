#!/usr/bin/env bash
# Instala (o desinstala) el prompt NOX para bash.
#   bash install.sh             instala / actualiza
#   bash install.sh --uninstall quita el bloque de ~/.bashrc y ~/.nox-prompt
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_DIR="$HOME/.nox-prompt"
RC="$HOME/.bashrc"
START="# >>> nox-prompt >>>"
END="# <<< nox-prompt <<<"

remove_block() {
    [ -f "$RC" ] && sed -i "/^$START\$/,/^$END\$/d" "$RC"
}

if [ "${1:-}" = "--uninstall" ]; then
    [ -f "$RC" ] && cp "$RC" "$RC.bak-nox"
    remove_block
    rm -rf "$DEST_DIR"
    echo "nox-prompt desinstalado (copia de seguridad: $RC.bak-nox). Abre una terminal nueva."
    exit 0
fi

mkdir -p "$DEST_DIR"
cp "$SRC_DIR/nox-prompt.bash" "$DEST_DIR/nox-prompt.bash"

touch "$RC"
cp "$RC" "$RC.bak-nox"

# Aviso si el .bashrc ya define su propio prompt (el bloque de nox-prompt va al final y manda,
# salvo que algo posterior vuelva a cambiar PROMPT_COMMAND).
if grep -qE '^[^#]*(PROMPT_COMMAND=|PS1=)' <(sed "/^$START\$/,/^$END\$/d" "$RC"); then
    echo "Aviso: tu ~/.bashrc ya define PS1 o PROMPT_COMMAND; nox-prompt se carga al final y lo sustituye."
fi

remove_block
[ -s "$RC" ] && [ "$(tail -c1 "$RC")" != "" ] && echo >> "$RC"
cat >> "$RC" <<EOF
$START
[ -f "\$HOME/.nox-prompt/nox-prompt.bash" ] && source "\$HOME/.nox-prompt/nox-prompt.bash"
$END
EOF

echo "nox-prompt instalado en $DEST_DIR (copia de seguridad: $RC.bak-nox)."
echo "Abre una terminal nueva o ejecuta: source ~/.bashrc"
