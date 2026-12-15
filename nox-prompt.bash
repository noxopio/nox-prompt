# nox-prompt (bash) — prompt editorial en dos líneas
#   ▌NOX  ~/ruta  ⎇ rama  ✔  21:07
#   └─➜
# Personalización (definir antes de cargar este archivo o en ~/.bashrc):
#   NOX_PROMPT_NAME=NOX   texto de la etiqueta
#   NOX_PROMPT_TIME=1     0 para ocultar la hora
# Los colores son ANSI: cada esquema de la terminal los adapta.

nox_prompt() {
    local EXIT_CODE=$?
    local VERDE="\[\e[1;32m\]" MAGENTA="\[\e[1;35m\]" CIAN="\[\e[1;36m\]"
    local ROJO="\[\e[1;31m\]" GRIS="\[\e[90m\]" NEGRITA="\[\e[1m\]" RESET="\[\e[0m\]"

    local GIT_BRANCH=""
    if git rev-parse --is-inside-work-tree &>/dev/null; then
        local BRANCH_NAME
        BRANCH_NAME=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
        GIT_BRANCH="  ${CIAN}⎇ ${BRANCH_NAME}${RESET}"
    fi

    local STATUS_ICON="${VERDE}✔${RESET}"
    [[ $EXIT_CODE -ne 0 ]] && STATUS_ICON="${ROJO}✘${RESET}"

    local TIME=""
    [[ "${NOX_PROMPT_TIME:-1}" != "0" ]] && TIME="  ${GRIS}\A${RESET}"

    PS1="\n${ROJO}▌${RESET}${NEGRITA}${NOX_PROMPT_NAME:-NOX}${RESET}  ${MAGENTA}\w${RESET}${GIT_BRANCH}  ${STATUS_ICON}${TIME}\n${GRIS}└─${ROJO}➜ ${RESET}"
    return $EXIT_CODE
}

PROMPT_COMMAND=nox_prompt
