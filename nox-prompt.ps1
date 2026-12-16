# nox-prompt (PowerShell 5.1 / 7) - prompt editorial en dos lineas
# Archivo solo ASCII a proposito: los simbolos se generan con [char] para evitar problemas de codificacion.
# Personalizacion (antes de cargar este archivo, en $PROFILE):
#   $env:NOX_PROMPT_NAME = 'texto'  etiqueta (por defecto: usuario; usuario@equipo en SSH)
#   $env:NOX_PROMPT_TIME = '0'      para ocultar la hora
#   $env:NOX_PROMPT_MIN_SECS = '3'  duracion minima para mostrarla
#   $env:NOX_PROMPT_THEME = 'poster'  estetica del modo Poster del Launch Pad:
#       + _USUARIO[~/ruta] | RAMA | OK | T+12S | 21:07
#       +->>
#   $env:NOX_PROMPT_MAGENTA = 'ff3d82'  magenta del tema poster (por defecto d6145f; ff3d82 en fondo negro)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Rama git leyendo .git/HEAD directamente (sin lanzar git.exe, que en Windows
# puede costar casi 1 s por llamada). Devuelve '' fuera de un repositorio.
function Get-NoxGitBranch([string]$dir) {
    while ($dir) {
        $dotGit = Join-Path $dir '.git'
        if (Test-Path -LiteralPath $dotGit -PathType Container) { $gitDir = $dotGit; break }
        if (Test-Path -LiteralPath $dotGit -PathType Leaf) {
            # worktree / submodulo: el archivo .git contiene "gitdir: <ruta>"
            $line = Get-Content -LiteralPath $dotGit -TotalCount 1 -ErrorAction SilentlyContinue
            if ($line -notmatch '^gitdir:\s*(.+)$') { return '' }
            $gitDir = $Matches[1].Trim()
            if (-not [IO.Path]::IsPathRooted($gitDir)) { $gitDir = Join-Path $dir $gitDir }
            break
        }
        $dir = [IO.Path]::GetDirectoryName($dir)   # null al llegar a la raiz
    }
    if (-not $dir) { return '' }
    $head = Get-Content -LiteralPath (Join-Path $gitDir 'HEAD') -TotalCount 1 -ErrorAction SilentlyContinue
    if (-not $head) { return '' }
    if ($head -match '^ref:\s*(?:refs/heads/)?(.+)$') { return $Matches[1].Trim() }
    return $head.Substring(0, [Math]::Min(7, $head.Length))  # HEAD desacoplado
}

function prompt {
    $ok = $?
    $code = $global:LASTEXITCODE
    $e = [char]27
    $bar = [char]0x258C; $branchIcon = [char]0x2387; $arrow = [char]0x279C
    $check = [char]0x2714; $cross = [char]0x2718; $corner = "$([char]0x2514)$([char]0x2500)"
    $timer = [char]0x23F1
    $name = if ($env:NOX_PROMPT_NAME) { $env:NOX_PROMPT_NAME }
            elseif ($env:SSH_CONNECTION) { "$env:USERNAME@$env:COMPUTERNAME" }
            else { $env:USERNAME }

    $path = $ExecutionContext.SessionState.Path.CurrentLocation.Path
    if ($path.StartsWith($HOME, [StringComparison]::OrdinalIgnoreCase)) { $path = '~' + $path.Substring($HOME.Length) }
    $fsPath = $ExecutionContext.SessionState.Path.CurrentFileSystemLocation.Path

    $branch = ''
    $b = Get-NoxGitBranch $fsPath
    if ($b) { $branch = "  $e[1;36m$branchIcon $b$e[0m" }

    $status = if ($ok) { "$e[1;32m$check$e[0m" }
              elseif ($code) { "$e[1;31m$cross $code$e[0m" }
              else { "$e[1;31m$cross$e[0m" }

    # Duracion del ultimo comando (del historial; se muestra una sola vez por comando)
    $d = ''
    $last = Get-History -Count 1
    if ($last -and $last.Id -ne $global:__NoxLastHistId) {
        $global:__NoxLastHistId = $last.Id
        $min = if ($env:NOX_PROMPT_MIN_SECS) { [int]$env:NOX_PROMPT_MIN_SECS } else { 3 }
        $secs = [int][Math]::Floor(($last.EndExecutionTime - $last.StartExecutionTime).TotalSeconds)
        if ($secs -ge $min) {
            $d = if ($secs -ge 60) { '{0}m{1:00}s' -f [int][Math]::Floor($secs / 60), ($secs % 60) } else { "${secs}s" }
        }
    }
    $clock = if ($env:NOX_PROMPT_TIME -eq '0') { '' } else { Get-Date -Format 'HH:mm' }

    $global:LASTEXITCODE = $code   # el prompt no debe alterar el codigo de salida

    if ($env:NOX_PROMPT_THEME -eq 'poster') {
        # Tema poster: la estetica del modo Poster del Launch Pad (ver cabecera)
        $mag = "$e[35m"; $magBg = "$e[97;45m"
        if ($env:WT_SESSION -or $env:COLORTERM -in 'truecolor', '24bit') {
            $hex = if ($env:NOX_PROMPT_MAGENTA -match '^#?([0-9A-Fa-f]{6})$') { $Matches[1] } else { 'd6145f' }
            $rgb = (0, 2, 4 | ForEach-Object { [Convert]::ToInt32($hex.Substring($_, 2), 16) }) -join ';'
            $mag = "$e[38;2;${rgb}m"; $magBg = "$e[1;97;48;2;${rgb}m"
        }
        $r = "$e[0m"; $ink = "$e[1m"; $grey = "$e[90m"
        $sep = " $grey$([char]0x2502)$r "
        $line = "$grey$([char]0x250C)$r ${ink}_$($name.ToUpper())$r$mag[$r$path$mag]$r"
        if ($b) { $line += "$sep$ink$branchIcon $($b.ToUpper())$r" }
        $line += if ($ok) { "${sep}${ink}OK$r" }
                 elseif ($code) { "$sep$magBg ERR $code $r" }
                 else { "$sep$magBg ERR $r" }
        if ($d) { $line += "$sep${mag}T+$($d.ToUpper())$r" }
        if ($clock) { $line += "$sep$grey$clock$r" }
        return "`n$line`n$grey$corner$r$mag>>$r "
    }

    $duration = if ($d) { "  $e[33m$timer $d$e[0m" } else { '' }
    $time = if ($clock) { "  $e[90m$clock$e[0m" } else { '' }
    "`n$e[1;31m$bar$e[0m$e[1m$name$e[0m  $e[1;35m$path$e[0m$branch  $status$duration$time`n$e[90m$corner$e[1;31m$arrow $e[0m"
}
