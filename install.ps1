# Instala (o desinstala) el prompt NOX para PowerShell.
#   powershell -ExecutionPolicy Bypass -File install.ps1                      instala / actualiza
#   powershell -ExecutionPolicy Bypass -File install.ps1 -SetExecutionPolicy  ademas permite cargar el perfil
#   powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall           desinstala
param([switch]$Uninstall, [switch]$SetExecutionPolicy)
$ErrorActionPreference = 'Stop'

$destDir = Join-Path $HOME '.nox-prompt'
$start = '# >>> nox-prompt >>>'
$end = '# <<< nox-prompt <<<'
$profilePath = $PROFILE.CurrentUserCurrentHost

function Remove-NoxBlock([string]$text) {
    $pattern = '(?ms)^' + [regex]::Escape($start) + '.*?' + [regex]::Escape($end) + '\r?\n?'
    return [regex]::Replace($text, $pattern, '')
}

$current = if (Test-Path $profilePath) { Get-Content -Raw $profilePath } else { '' }
if ($null -eq $current) { $current = '' }
if (Test-Path $profilePath) { Copy-Item $profilePath "$profilePath.bak-nox" -Force }

if ($Uninstall) {
    if (Test-Path $profilePath) { Set-Content -Path $profilePath -Value (Remove-NoxBlock $current) -Encoding UTF8 -NoNewline }
    if (Test-Path $destDir) { Remove-Item $destDir -Recurse -Force }
    Write-Host "nox-prompt desinstalado. Abre una ventana nueva de PowerShell."
    return
}

New-Item -ItemType Directory -Force -Path $destDir | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'nox-prompt.ps1') (Join-Path $destDir 'nox-prompt.ps1') -Force

New-Item -ItemType Directory -Force -Path (Split-Path $profilePath) | Out-Null
$clean = (Remove-NoxBlock $current).TrimEnd()
$block = @"
$start
`$noxPrompt = Join-Path `$HOME '.nox-prompt\nox-prompt.ps1'
if (Test-Path `$noxPrompt) { . `$noxPrompt }
$end
"@
$new = if ($clean) { "$clean`r`n`r`n$block`r`n" } else { "$block`r`n" }
Set-Content -Path $profilePath -Value $new -Encoding UTF8 -NoNewline
Write-Host "nox-prompt instalado en $destDir y cargado desde $profilePath"

$policy = Get-ExecutionPolicy -Scope CurrentUser
$machine = Get-ExecutionPolicy -Scope LocalMachine
if ($policy -in 'Undefined', 'Restricted', 'AllSigned' -and $machine -in 'Undefined', 'Restricted', 'AllSigned') {
    if ($SetExecutionPolicy) {
        Set-ExecutionPolicy -Scope CurrentUser RemoteSigned -Force -ErrorAction SilentlyContinue
        Write-Host "Politica de ejecucion de tu usuario: RemoteSigned (permite cargar el perfil)."
    } else {
        Write-Warning "La politica de ejecucion no permite cargar el perfil. Vuelve a ejecutar con -SetExecutionPolicy o ejecuta: Set-ExecutionPolicy -Scope CurrentUser RemoteSigned"
    }
}
Write-Host "Abre una ventana nueva de PowerShell."
