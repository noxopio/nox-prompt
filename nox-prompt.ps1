# nox-prompt (PowerShell 5.1 / 7) - prompt editorial en dos lineas
# Archivo solo ASCII a proposito: los simbolos se generan con [char] para evitar problemas de codificacion.
# Personalizacion (antes de cargar este archivo, en $PROFILE):
#   $env:NOX_PROMPT_NAME = 'texto'  etiqueta (por defecto: usuario; usuario@equipo en SSH)
#   $env:NOX_PROMPT_TIME = '0'      para ocultar la hora
#   $env:NOX_PROMPT_MIN_SECS = '3'  duracion minima para mostrarla
#   $env:NOX_PROMPT_NODE = '0'      para ocultar la version de Node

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

# Version de Node (major.minor). Ejecuta `node -v` solo la primera vez y cuando
# cambia $env:Path (p.ej. tras `nvm use`); el resto de veces usa la cache.
function Get-NoxNodeVersion {
    if ($global:__NoxNodePath -ne $env:Path) {
        $global:__NoxNodePath = $env:Path
        $global:__NoxNodeVer = ''
        if (Get-Command node -CommandType Application -ErrorAction SilentlyContinue) {
            $v = (& node -v 2>$null) -replace '^v', ''
            if ($v) { $global:__NoxNodeVer = $v.Substring(0, $v.LastIndexOf('.')) }
        }
    }
    $global:__NoxNodeVer
}

function prompt {
    $ok = $?
    $code = $global:LASTEXITCODE
    $e = [char]27
    $bar = [char]0x258C; $branchIcon = [char]0x2387; $arrow = [char]0x279C
    $check = [char]0x2714; $cross = [char]0x2718; $corner = "$([char]0x2514)$([char]0x2500)"
    $hexagon = [char]0x2B22; $timer = [char]0x23F1
    $name = if ($env:NOX_PROMPT_NAME) { $env:NOX_PROMPT_NAME }
            elseif ($env:SSH_CONNECTION) { "$env:USERNAME@$env:COMPUTERNAME" }
            else { $env:USERNAME }

    $path = $ExecutionContext.SessionState.Path.CurrentLocation.Path
    if ($path.StartsWith($HOME, [StringComparison]::OrdinalIgnoreCase)) { $path = '~' + $path.Substring($HOME.Length) }
    $fsPath = $ExecutionContext.SessionState.Path.CurrentFileSystemLocation.Path

    $branch = ''
    $b = Get-NoxGitBranch $fsPath
    if ($b) { $branch = "  $e[1;36m$branchIcon $b$e[0m" }

    $node = ''
    if ($env:NOX_PROMPT_NODE -ne '0' -and (Test-Path -LiteralPath (Join-Path $fsPath 'package.json'))) {
        $nv = Get-NoxNodeVersion
        if ($nv) { $node = "  $e[1;32m$hexagon $nv$e[0m" }
    }

    $status = if ($ok) { "$e[1;32m$check$e[0m" }
              elseif ($code) { "$e[1;31m$cross $code$e[0m" }
              else { "$e[1;31m$cross$e[0m" }

    # Duracion del ultimo comando (del historial; se muestra una sola vez por comando)
    $duration = ''
    $last = Get-History -Count 1
    if ($last -and $last.Id -ne $global:__NoxLastHistId) {
        $global:__NoxLastHistId = $last.Id
        $min = if ($env:NOX_PROMPT_MIN_SECS) { [int]$env:NOX_PROMPT_MIN_SECS } else { 3 }
        $secs = [int][Math]::Floor(($last.EndExecutionTime - $last.StartExecutionTime).TotalSeconds)
        if ($secs -ge $min) {
            $d = if ($secs -ge 60) { '{0}m{1:00}s' -f [int][Math]::Floor($secs / 60), ($secs % 60) } else { "${secs}s" }
            $duration = "  $e[33m$timer $d$e[0m"
        }
    }

    $time = if ($env:NOX_PROMPT_TIME -eq '0') { '' } else { "  $e[90m$(Get-Date -Format 'HH:mm')$e[0m" }

    $global:LASTEXITCODE = $code   # el prompt no debe alterar el codigo de salida
    "`n$e[1;31m$bar$e[0m$e[1m$name$e[0m  $e[1;35m$path$e[0m$branch$node  $status$duration$time`n$e[90m$corner$e[1;31m$arrow $e[0m"
}
