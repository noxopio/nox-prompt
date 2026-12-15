# nox-prompt (bash) — prompt editorial en dos líneas
#   ▌usuario  ~/ruta  ⎇ rama  ⬢ 22.23  ✘ 1  ⏱ 12s  21:07
#   └─➜
# Cada parte solo aparece cuando aplica: rama dentro de un repo, Node con package.json,
# código si el comando falla, duración si tardó >= NOX_PROMPT_MIN_SECS.
# Personalización (definir antes de cargar este archivo o en ~/.bashrc):
#   NOX_PROMPT_NAME=texto    etiqueta (por defecto: usuario; usuario@equipo en SSH)
#   NOX_PROMPT_TIME=1        0 para ocultar la hora
#   NOX_PROMPT_MIN_SECS=3    duración mínima para mostrar ⏱
#   NOX_PROMPT_NODE=1        0 para ocultar la versión de Node
# Los colores son ANSI: cada esquema de la terminal los adapta.

# Rama git en bash puro (sin lanzar git.exe, que en Windows cuesta ~0.8 s por llamada).
# Deja el resultado en $__NOX_BRANCH (vacío fuera de un repo).
__nox_git_branch() {
    __NOX_BRANCH=""
    local dir=$PWD gitdir head line
    while :; do
        if [[ -d $dir/.git ]]; then
            gitdir=$dir/.git; break
        elif [[ -f $dir/.git ]]; then
            # worktree / submódulo: el archivo .git contiene "gitdir: <ruta>"
            read -r line < "$dir/.git" || return
            gitdir=${line#gitdir: }
            [[ $gitdir != /* && $gitdir != [A-Za-z]:* ]] && gitdir=$dir/$gitdir
            break
        fi
        [[ -z $dir || $dir == / ]] && return
        dir=${dir%/*}
    done
    [[ -r $gitdir/HEAD ]] || return
    read -r head < "$gitdir/HEAD" || return
    if [[ $head == ref:* ]]; then
        __NOX_BRANCH=${head#ref: }
        __NOX_BRANCH=${__NOX_BRANCH#refs/heads/}
    else
        __NOX_BRANCH=${head:0:7}   # HEAD desacoplado
    fi
}

# Versión de Node (major.minor) en $__NOX_NODE_VER. Ejecuta `node -v` solo la primera
# vez y cuando cambia $PATH (p.ej. tras `nvm use`); el resto de veces usa la caché.
__nox_node_version() {
    [[ $__NOX_NODE_PATH == "$PATH" ]] && return
    __NOX_NODE_PATH=$PATH
    __NOX_NODE_VER=""
    local v
    command -v node &>/dev/null || return
    v=$(node -v 2>/dev/null) || return
    v=${v#v}
    __NOX_NODE_VER=${v%.*}
}

nox_prompt() {
    local EXIT_CODE=$?
    local VERDE="\[\e[1;32m\]" MAGENTA="\[\e[1;35m\]" CIAN="\[\e[1;36m\]" AMARILLO="\[\e[33m\]"
    local ROJO="\[\e[1;31m\]" GRIS="\[\e[90m\]" NEGRITA="\[\e[1m\]" RESET="\[\e[0m\]"

    # Duración del último comando (inicio guardado por PS0, ver abajo)
    local DURATION=""
    if [[ -n $__nox_t0 ]]; then
        local secs=$(( EPOCHSECONDS - __nox_t0 ))
        if (( secs >= ${NOX_PROMPT_MIN_SECS:-3} )); then
            if (( secs >= 60 )); then
                printf -v DURATION '%dm%02ds' $((secs / 60)) $((secs % 60))
            else
                DURATION="${secs}s"
            fi
            DURATION="  ${AMARILLO}⏱ ${DURATION}${RESET}"
        fi
        unset __nox_t0
    fi

    # $USERNAME/$USER en vez de \u: en Git Bash con dominio \u da "DOMINIO+usuario"
    local NAME=${NOX_PROMPT_NAME:-${USERNAME:-${USER:-'\u'}}}
    [[ -z $NOX_PROMPT_NAME && -n $SSH_CONNECTION ]] && NAME+='@\h'

    local GIT_BRANCH=""
    __nox_git_branch
    [[ -n $__NOX_BRANCH ]] && GIT_BRANCH="  ${CIAN}⎇ ${__NOX_BRANCH}${RESET}"

    local NODE=""
    if [[ ${NOX_PROMPT_NODE:-1} != 0 && -f package.json ]]; then
        __nox_node_version
        [[ -n $__NOX_NODE_VER ]] && NODE="  ${VERDE}⬢ ${__NOX_NODE_VER}${RESET}"
    fi

    local STATUS_ICON="${VERDE}✔${RESET}"
    [[ $EXIT_CODE -ne 0 ]] && STATUS_ICON="${ROJO}✘ ${EXIT_CODE}${RESET}"

    local TIME=""
    [[ "${NOX_PROMPT_TIME:-1}" != "0" ]] && TIME="  ${GRIS}\A${RESET}"

    PS1="\n${ROJO}▌${RESET}${NEGRITA}${NAME}${RESET}  ${MAGENTA}\w${RESET}${GIT_BRANCH}${NODE}  ${STATUS_ICON}${DURATION}${TIME}\n${GRIS}└─${ROJO}➜ ${RESET}"
    return $EXIT_CODE
}

# PS0 se muestra justo antes de ejecutar cada comando: la asignación dentro del
# subíndice guarda la hora de inicio sin lanzar procesos y no imprime nada.
# Si ya había un PS0 propio, se conserva.
[[ $PS0 == *__nox_t0* ]] || PS0="${PS0}"'${__nox_d[__nox_t0=EPOCHSECONDS]}'

# history -a va después para que nox_prompt capture el $? real del último comando.
PROMPT_COMMAND="nox_prompt; history -a"   # guarda el historial en cada comando
