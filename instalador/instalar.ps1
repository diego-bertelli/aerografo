# Aerografo - instalador. PowerShell 5, sin permisos de administrador. Solo baja modelos de IA si la persona lo acepta.
param(
    [string]$Destino = (Join-Path $env:LOCALAPPDATA 'Programs\Aerografo'),
    [switch]$SinAccesos
)
$ErrorActionPreference = 'Stop'
$aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$paquete = Join-Path (Split-Path -Parent $aqui) 'paquete'
if (-not (Test-Path (Join-Path $paquete 'app.py'))) { Write-Host 'No encuentro la carpeta "paquete": descomprimí TODO el .zip antes de instalar.' -ForegroundColor Red; exit 1 }
$marca = Join-Path $Destino '.aerografo-instalado'
if ((Test-Path $Destino) -and -not (Test-Path $marca)) {
    Write-Host "La carpeta $Destino ya existe y no es de Aerografo: no la toco." -ForegroundColor Red; exit 1
}
Get-Process -Name pythonw, python -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($Destino, [StringComparison]::OrdinalIgnoreCase) } | ForEach-Object {
    Write-Host 'Cerrá Aerografo antes de instalar.' -ForegroundColor Red; exit 1 }
Write-Host "Instalando Aerografo en $Destino ..."
if (Test-Path $Destino) { Remove-Item -LiteralPath $Destino -Recurse -Force }
New-Item -ItemType Directory -Path $Destino -Force | Out-Null
Copy-Item -Path (Join-Path $paquete '*') -Destination $Destino -Recurse -Force
Set-Content -LiteralPath $marca -Value (Get-Date -Format s)
if (-not $SinAccesos) {
    $sh = New-Object -ComObject WScript.Shell
    $carpetaMenu = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
    $lnk = $sh.CreateShortcut((Join-Path $carpetaMenu 'Aerografo.lnk'))
    $lnk.TargetPath = Join-Path $Destino 'Aerografo.bat'; $lnk.WorkingDirectory = $Destino; $lnk.WindowStyle = 7; $lnk.IconLocation = (Join-Path $Destino 'recursos\aerografo.ico')
    $lnk.Description = 'Aerografo: editor de fotos local'; $lnk.Save()
    $resp = if ($env:AEROGRAFO_SIN_PAUSA -eq '1') { 'n' } else { Read-Host '¿Crear también un acceso en el Escritorio? (s/n)' }
    if ($resp -match '^[sSyY]') {
        $l2 = $sh.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Aerografo.lnk'))
        $l2.TargetPath = Join-Path $Destino 'Aerografo.bat'; $l2.WorkingDirectory = $Destino; $l2.WindowStyle = 7; $l2.IconLocation = (Join-Path $Destino 'recursos\aerografo.ico'); $l2.Save()
    }
}
Write-Host ''
Write-Host 'Listo. Abrí Aerografo desde el menú Inicio.' -ForegroundColor Green
Write-Host 'Los modelos de IA (quitar fondo, borrar objetos, mejorar resolución) son opcionales.'
if ($env:AEROGRAFO_SIN_PAUSA -ne '1') {
    $r = Read-Host '¿Querés ver cuáles faltan y bajarlos ahora? Se verifican con SHA-256. (s/n)'
    if ($r -match '^[sSyY]') { & (Join-Path $Destino 'modelos.ps1') }
    else { Write-Host 'Cuando quieras: Bajar-modelos-IA.bat, en la carpeta de Aerografo.' }
}
