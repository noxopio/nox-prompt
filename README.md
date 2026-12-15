# nox-prompt

Prompt editorial en dos líneas para bash (Git Bash, Linux, WSL) y PowerShell:

```
▌NOX  ~/ruta  ⎇ rama  ✔  21:07
└─➜
```

- `✔`/`✘` indica si el último comando terminó bien.
- La rama de git solo aparece dentro de un repositorio.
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

Una fuente con los símbolos `▌ ⎇ ✔ ✘ ➜ └─`, como **Cascadia Code** (viene con Windows Terminal) o cualquier Nerd Font.

## Personalizar

| Variable | Por defecto | Efecto |
|---|---|---|
| `NOX_PROMPT_NAME` | `NOX` | Texto de la etiqueta |
| `NOX_PROMPT_TIME` | `1` | `0` oculta la hora |

- bash: `export NOX_PROMPT_NAME=DEV` en `~/.bashrc`.
- PowerShell: `$env:NOX_PROMPT_NAME = 'DEV'` en `$PROFILE`, antes del bloque de nox-prompt.

## Actualizar y desinstalar

```bash
git pull && bash install.sh                                 # actualizar
bash install.sh --uninstall                                 # quitar de bash
powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall   # quitar de PowerShell
```
# nox-prompt
