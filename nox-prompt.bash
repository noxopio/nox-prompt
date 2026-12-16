# nox-prompt (bash) — prompt editorial en dos líneas
#   ▌usuario  ~/ruta  ⎇ rama  ✘ 1  ⏱ 12s  21:07
#   └─➜
# Cada parte solo aparece cuando aplica: rama dentro de un repo,
# código si el comando falla, duración si tardó >= NOX_PROMPT_MIN_SECS.
# Personalización (definir antes de cargar este archivo o en ~/.bashrc):
#   NOX_PROMPT_NAME=texto    etiqueta (por defecto: usuario; usuario@equipo en SSH)
#   NOX_PROMPT_TIME=1        0 para ocultar la hora
#   NOX_PROMPT_MIN_SECS=3    duración mínima para mostrar ⏱
#   NOX_PROMPT_THEME=poster  estética del modo Póster del Launch Pad (por defecto: classic)
#   NOX_PROMPT_MAGENTA=RRGGBB  magenta del tema póster (por defecto d6145f; ff3d82 en fondo negro)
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

# Tema «póster» (NOX_PROMPT_THEME=poster), la estética del modo Póster del Launch Pad:
#   ┌ _USUARIO[~/ruta] │ ⎇ RAMA │ OK │ T+12S │ 21:07
#   └─>>
# Tinta = color de primer plano de la terminal; magenta #d6145f en truecolor si la terminal lo
# anuncia (COLORTERM o Windows Terminal), si no el magenta ANSI. Un fallo es un bloque magenta relleno.
# Argumentos: código de salida, etiqueta, duración ya formateada (vacía si no aplica).
__nox_prompt_poster() {
    local code=$1 dur=$3
    local MAG="\[\e[35m\]" MAGBG="\[\e[97;45m\]"
    if [[ $COLORTERM == truecolor || $COLORTERM == 24bit || -n $WT_SESSION ]]; then
        # NOX_PROMPT_MAGENTA=RRGGBB cambia el magenta (p. ej. ff3d82 para fondos negros)
        local hex=${NOX_PROMPT_MAGENTA:-d6145f}
        [[ $hex =~ ^#?([0-9A-Fa-f]{6})$ ]] || hex=d6145f
        hex=${hex#\#}
        local rgb="$((16#${hex:0:2}));$((16#${hex:2:2}));$((16#${hex:4:2}))"
        MAG="\[\e[38;2;${rgb}m\]" MAGBG="\[\e[1;97;48;2;${rgb}m\]"
    fi
    local INK="\[\e[1m\]" GRIS="\[\e[90m\]" RESET="\[\e[0m\]"
    local SEP=" ${GRIS}│${RESET} "

    # Mayúsculas como los rótulos del póster; \h (equipo en SSH) no debe pasar a \H
    local name=${2^^}
    name=${name//\\H/\\h}

    local line="${GRIS}┌${RESET} ${INK}_${name}${RESET}${MAG}[${RESET}\w${MAG}]${RESET}"
    [[ -n $__NOX_BRANCH ]] && line+="${SEP}${INK}⎇ ${__NOX_BRANCH^^}${RESET}"
    if [[ $code -ne 0 ]]; then
        line+="${SEP}${MAGBG} ERR ${code} ${RESET}"
    else
        line+="${SEP}${INK}OK${RESET}"
    fi
    [[ -n $dur ]] && line+="${SEP}${MAG}T+${dur^^}${RESET}"
    [[ "${NOX_PROMPT_TIME:-1}" != "0" ]] && line+="${SEP}${GRIS}\A${RESET}"

    PS1="\n${line}\n${GRIS}└─${RESET}${MAG}>>${RESET} "
}

nox_prompt() {
    local EXIT_CODE=$?
    local VERDE="\[\e[1;32m\]" MAGENTA="\[\e[1;35m\]" CIAN="\[\e[1;36m\]" AMARILLO="\[\e[33m\]"
    local ROJO="\[\e[1;31m\]" GRIS="\[\e[90m\]" NEGRITA="\[\e[1m\]" RESET="\[\e[0m\]"

    # Duración del último comando (inicio guardado por PS0, ver abajo); texto sin color en $DUR
    local DUR=""
    if [[ -n $__nox_t0 ]]; then
        local secs=$(( EPOCHSECONDS - __nox_t0 ))
        if (( secs >= ${NOX_PROMPT_MIN_SECS:-3} )); then
            if (( secs >= 60 )); then
                printf -v DUR '%dm%02ds' $((secs / 60)) $((secs % 60))
            else
                DUR="${secs}s"
            fi
        fi
        unset __nox_t0
    fi

    # $USERNAME/$USER en vez de \u: en Git Bash con dominio \u da "DOMINIO+usuario"
    local NAME=${NOX_PROMPT_NAME:-${USERNAME:-${USER:-'\u'}}}
    [[ -z $NOX_PROMPT_NAME && -n $SSH_CONNECTION ]] && NAME+='@\h'

    __nox_git_branch

    if [[ ${NOX_PROMPT_THEME:-classic} == poster ]]; then
        __nox_prompt_poster "$EXIT_CODE" "$NAME" "$DUR"
        return $EXIT_CODE
    fi

    local DURATION=""
    [[ -n $DUR ]] && DURATION="  ${AMARILLO}⏱ ${DUR}${RESET}"

    local GIT_BRANCH=""
    [[ -n $__NOX_BRANCH ]] && GIT_BRANCH="  ${CIAN}⎇ ${__NOX_BRANCH}${RESET}"

    local STATUS_ICON="${VERDE}✔${RESET}"
    [[ $EXIT_CODE -ne 0 ]] && STATUS_ICON="${ROJO}✘ ${EXIT_CODE}${RESET}"

    local TIME=""
    [[ "${NOX_PROMPT_TIME:-1}" != "0" ]] && TIME="  ${GRIS}\A${RESET}"

    PS1="\n${ROJO}▌${RESET}${NEGRITA}${NAME}${RESET}  ${MAGENTA}\w${RESET}${GIT_BRANCH}  ${STATUS_ICON}${DURATION}${TIME}\n${GRIS}└─${ROJO}➜ ${RESET}"
    return $EXIT_CODE
}

# PS0 se muestra justo antes de ejecutar cada comando: la asignación dentro del
# subíndice guarda la hora de inicio sin lanzar procesos y no imprime nada.
# Si ya había un PS0 propio, se conserva.
[[ $PS0 == *__nox_t0* ]] || PS0="${PS0}"'${__nox_d[__nox_t0=EPOCHSECONDS]}'

# history -a va después para que nox_prompt capture el $? real del último comando.
PROMPT_COMMAND="nox_prompt; history -a"   # guarda el historial en cada comando
