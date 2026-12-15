# nox-prompt (PowerShell 5.1 / 7) - prompt editorial en dos lineas
# Archivo solo ASCII a proposito: los simbolos se generan con [char] para evitar problemas de codificacion.
# Personalizacion (antes de cargar este archivo, en $PROFILE):
#   $env:NOX_PROMPT_NAME = 'NOX'    texto de la etiqueta
#   $env:NOX_PROMPT_TIME = '0'      para ocultar la hora

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function prompt {
    $ok = $?
    $e = [char]27
    $bar = [char]0x258C; $branchIcon = [char]0x2387; $arrow = [char]0x279C
    $check = [char]0x2714; $cross = [char]0x2718; $corner = "$([char]0x2514)$([char]0x2500)"
    $name = if ($env:NOX_PROMPT_NAME) { $env:NOX_PROMPT_NAME } else { 'NOX' }

    $path = $ExecutionContext.SessionState.Path.CurrentLocation.Path
    if ($path.StartsWith($HOME, [StringComparison]::OrdinalIgnoreCase)) { $path = '~' + $path.Substring($HOME.Length) }

    $branch = ''
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $b = git symbolic-ref --short HEAD 2>$null
        if (-not $b) { $b = git rev-parse --short HEAD 2>$null }
        if ($b) { $branch = "  $e[1;36m$branchIcon $b$e[0m" }
    }

    $status = if ($ok) { "$e[1;32m$check$e[0m" } else { "$e[1;31m$cross$e[0m" }
    $time = if ($env:NOX_PROMPT_TIME -eq '0') { '' } else { "  $e[90m$(Get-Date -Format 'HH:mm')$e[0m" }

    "`n$e[1;31m$bar$e[0m$e[1m$name$e[0m  $e[1;35m$path$e[0m$branch  $status$time`n$e[90m$corner$e[1;31m$arrow $e[0m"
}
