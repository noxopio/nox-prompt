# nox-prompt

Prompt editorial en dos líneas para bash (Git Bash, Linux, WSL) y PowerShell:

```
▌usuario  ~/ruta  ⎇ rama  ⬢ 22.23  ✔  21:07
└─➜
```

Tras un comando lento que falla:

```
▌usuario  ~/ruta  ⎇ rama  ⬢ 22.23  ✘ 1  ⏱ 48s  21:08
└─➜
```

- La etiqueta es tu usuario (`usuario@equipo` en sesiones SSH).
- `✔`/`✘` indica si el último comando terminó bien; si falló, muestra su código de salida.
- `⏱` muestra cuánto tardó el último comando si pasó de 3 s.
- `⬢` muestra la versión de Node en carpetas con `package.json` (se consulta una vez por sesión y se guarda en caché).
- La rama de git solo aparece dentro de un repositorio. Se lee de `.git/HEAD` sin ejecutar `git`, así el prompt es instantáneo también en Windows (soporta worktrees, submódulos y HEAD desacoplado).
- En bash, cada comando se guarda al momento en el historial (`history -a`), compartido entre terminales.
- Los colores son ANSI, así que se adaptan al esquema de color de la terminal.

## Instalar

```bash
git clone https://github.com/noxopio/nox-prompt nox-prompt
cd nox-prompt

# bash (Git Bash, Linux, WSL)
bash install.sh

# PowerShell (desde PowerShell o desde bash)
powershell -ExecutionPolicy Bypass -File install.ps1 -SetExecutionPolicy
```

Abre una terminal nueva. Se pueden ejecutar varias veces: si ya está instalado, lo actualiza sin duplicar nada.

**Qué hacen:**
- Copian el prompt a `~/.nox-prompt/`.
- Añaden un bloque entre los marcadores `# >>> nox-prompt >>>` y `# <<< nox-prompt <<<` a `~/.bashrc` y a `$PROFILE`.
- Antes de tocarlos, guardan una copia `.bak-nox`.

`-SetExecutionPolicy` pone la política de ejecución de tu usuario en `RemoteSigned`. Sin ella, Windows no carga el perfil de PowerShell y el prompt no aparece.

## Requisitos

Una fuente con los símbolos `▌ ⎇ ⬢ ✔ ✘ ⏱ ➜ └─`, como **Cascadia Code** (viene con Windows Terminal) o cualquier Nerd Font.

## Personalizar

| Variable | Por defecto | Efecto |
|---|---|---|
| `NOX_PROMPT_NAME` | usuario | Texto de la etiqueta |
| `NOX_PROMPT_TIME` | `1` | `0` oculta la hora |
| `NOX_PROMPT_MIN_SECS` | `3` | Segundos mínimos para mostrar `⏱` |
| `NOX_PROMPT_NODE` | `1` | `0` oculta la versión de Node |

- bash: `export NOX_PROMPT_NAME=DEV` en `~/.bashrc`.
- PowerShell: `$env:NOX_PROMPT_NAME = 'DEV'` en `$PROFILE`, antes del bloque de nox-prompt.

## Actualizar y desinstalar

```bash
git pull && bash install.sh                                 # actualizar
bash install.sh --uninstall                                 # quitar de bash
powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall   # quitar de PowerShell
```
# nox-prompt
