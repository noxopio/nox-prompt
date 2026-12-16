# nox-prompt

Prompt editorial en dos líneas para bash (Git Bash, Linux, WSL) y PowerShell:

```
▌usuario  ~/ruta  ⎇ rama  ✔  21:07
└─➜
```

Tras un comando lento que falla:

```
▌usuario  ~/ruta  ⎇ rama  ✘ 1  ⏱ 48s  21:08
└─➜
```

- La etiqueta es tu usuario (`usuario@equipo` en sesiones SSH).
- `✔`/`✘` indica si el último comando terminó bien; si falló, muestra su código de salida.
- `⏱` muestra cuánto tardó el último comando si pasó de 3 s.
- La rama de git solo aparece dentro de un repositorio. Se lee de `.git/HEAD` sin ejecutar `git`, así el prompt es instantáneo también en Windows (soporta worktrees, submódulos y HEAD desacoplado).
- En bash, cada comando se guarda al momento en el historial (`history -a`), compartido entre terminales.
- Los colores son ANSI, así que se adaptan al esquema de color de la terminal.

### Tema póster

Con `NOX_PROMPT_THEME=poster` el prompt usa la estética del modo Póster del Launch Pad: tinta, magenta, rótulos en mayúsculas y marcas de corte.

```
┌ _USUARIO[~/ruta] │ ⎇ RAMA │ OK │ 21:07
└─>>
```

Si el comando falla, el código sale en un bloque magenta relleno (` ERR 1 `), y la duración aparece como `T+48S`. El magenta es `#d6145f` en terminales con color verdadero (Windows Terminal o `COLORTERM=truecolor`); en las demás se usa el magenta ANSI.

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

## Temas para Windows Terminal (opcional)

```bash
bash install.sh --terminal                                       # desde Git Bash
powershell -ExecutionPolicy Bypass -File install.ps1 -Terminal   # desde PowerShell
```

Añade a Windows Terminal 7 esquemas de color (Nox Blood, Echo, Mono, Red Paper, Swiss, Poster y Poster Noir) y 6 perfiles para elegir desde el menú ▾:

| Perfil | Prompt |
|---|---|
| Nox · Swiss, Nox · Red Paper, Nox · Blood, Nox · Mono | clásico |
| Nox · Poster (papel) | póster |
| Nox · Poster Noir (negro) | póster, magenta `ff3d82` |

- Los perfiles abren Git Bash; si no está instalado, abren PowerShell.
- No llevan imágenes. Para poner una: Configuración → el perfil → Apariencia → Imagen de fondo.
- No modifica tu `settings.json`: se instalan como un fragmento en `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\nox-prompt\`. Tus cambios desde Configuración se guardan aparte y se conservan al reinstalar.
- `--uninstall` / `-Uninstall` también los quita.

## Requisitos

Una fuente con los símbolos `▌ ⎇ ✔ ✘ ⏱ ➜ └─` (y `┌ │` para el tema póster), como **Cascadia Code** (viene con Windows Terminal) o cualquier Nerd Font.

## Personalizar

| Variable | Por defecto | Efecto |
|---|---|---|
| `NOX_PROMPT_NAME` | usuario | Texto de la etiqueta |
| `NOX_PROMPT_TIME` | `1` | `0` oculta la hora |
| `NOX_PROMPT_MIN_SECS` | `3` | Segundos mínimos para mostrar `⏱` |
| `NOX_PROMPT_THEME` | `classic` | `poster` activa el [tema póster](#tema-póster) |
| `NOX_PROMPT_MAGENTA` | `d6145f` | Magenta del tema póster (`RRGGBB`); `ff3d82` se lee mejor sobre fondo negro |

- bash: `export NOX_PROMPT_NAME=DEV` en `~/.bashrc` (el tema se puede cambiar en vivo: `NOX_PROMPT_THEME=poster`).
- PowerShell: `$env:NOX_PROMPT_NAME = 'DEV'` en `$PROFILE`, antes del bloque de nox-prompt.

### Un tema por perfil en Windows Terminal

Para elegir el tema desde el menú ▾ de Windows Terminal, crea un perfil por tema y pásale las variables al arrancar Git Bash:

```json
"commandline": "\"C:\\Program Files\\Git\\bin\\bash.exe\" -c \"NOX_PROMPT_THEME=poster NOX_PROMPT_MAGENTA=ff3d82 exec /usr/bin/bash -i -l\""
```

Las pestañas sin variables siguen con el prompt clásico. Combínalo con un `colorScheme` propio: papel `#F3F2EE` con tinta `#0B0B0C` para el póster claro, o negro `#0B0B0C` con `ff3d82` para el oscuro.

## Actualizar y desinstalar

```bash
git pull && bash install.sh                                 # actualizar
bash install.sh --uninstall                                 # quitar de bash
powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall   # quitar de PowerShell
```
