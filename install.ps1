# Instala (o desinstala) el prompt NOX para PowerShell.
#   powershell -ExecutionPolicy Bypass -File install.ps1                      instala / actualiza
#   powershell -ExecutionPolicy Bypass -File install.ps1 -SetExecutionPolicy  ademas permite cargar el perfil
#   powershell -ExecutionPolicy Bypass -File install.ps1 -Terminal            ademas instala los temas Nox de Windows Terminal
#   powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall           desinstala (prompt y temas)
param([switch]$Uninstall, [switch]$SetExecutionPolicy, [switch]$Terminal)
$ErrorActionPreference = 'Stop'

$destDir = Join-Path $HOME '.nox-prompt'
# Fragmento de Windows Terminal: esquemas y perfiles Nox sin tocar settings.json (se quitan borrando la carpeta)
$fragmentDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\nox-prompt'

function Install-NoxTerminal {
    $template = Join-Path $PSScriptRoot 'terminal\nox-prompt.json'
    $bash = Join-Path $env:ProgramFiles 'Git\bin\bash.exe'
    if (-not (Test-Path $bash)) {
        $git = Get-Command git -ErrorAction SilentlyContinue
        if ($git) { $bash = Join-Path (Split-Path (Split-Path $git.Source)) 'bin\bash.exe' }
    }
    if (Test-Path $bash) {
        # El bash.exe de Git prepara el entorno; exec deja una bash interactiva con las variables del tema
        $shell = 'Git Bash'
        $classic = "`"$bash`" -i -l"
        $poster = "`"$bash`" -c `"NOX_PROMPT_THEME=poster exec /usr/bin/bash -i -l`""
        $noir = "`"$bash`" -c `"NOX_PROMPT_THEME=poster NOX_PROMPT_MAGENTA=ff3d82 exec /usr/bin/bash -i -l`""
        $icon = Join-Path (Split-Path (Split-Path $bash)) 'mingw64\share\git\git-for-windows.ico'
    } else {
        $shell = 'PowerShell'
        $classic = 'powershell.exe'
        $poster = "powershell.exe -NoExit -Command `"`$env:NOX_PROMPT_THEME='poster'`""
        $noir = "powershell.exe -NoExit -Command `"`$env:NOX_PROMPT_THEME='poster'; `$env:NOX_PROMPT_MAGENTA='ff3d82'`""
        $icon = 'ms-appx:///ProfileIcons/{61c54bbd-c2c6-5271-96e7-009a87ff44bf}.png'
    }
    $json = { param($s) $s.Replace('\', '\\').Replace('"', '\"') }
    $text = [IO.File]::ReadAllText($template, [Text.Encoding]::UTF8)
    $text = $text.Replace('{{CMD_CLASSIC}}', (& $json $classic)).Replace('{{CMD_POSTER}}', (& $json $poster)).
                  Replace('{{CMD_NOIR}}', (& $json $noir)).Replace('{{ICON}}', (& $json $icon))
    New-Item -ItemType Directory -Force -Path $fragmentDir | Out-Null
    [IO.File]::WriteAllText((Join-Path $fragmentDir 'nox-prompt.json'), $text, (New-Object Text.UTF8Encoding $false))
    Write-Host "Temas Nox instalados en Windows Terminal (perfiles con $shell): abre Terminal y elige uno en el menu v."
}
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
    if (Test-Path $fragmentDir) { Remove-Item $fragmentDir -Recurse -Force; Write-Host "Temas Nox quitados de Windows Terminal." }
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
if ($Terminal) { Install-NoxTerminal }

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
