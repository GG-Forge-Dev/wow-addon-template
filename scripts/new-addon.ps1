<#
.SYNOPSIS
Crea un addon nuevo del catálogo de GG Forge a partir de esta plantilla.

.EXAMPLE
.\scripts\new-addon.ps1 -Name BagWatch -Slash /bagwatch
Crea ..\bag-watch con BagWatch.toc, el comando /bagwatch, git iniciado y las
herramientas de pruebas instaladas.

.PARAMETER Name
Nombre del addon en PascalCase, sin espacios (BagWatch). Es el nombre de la
carpeta en Interface\AddOns, del .toc y de las SavedVariables.

.PARAMETER Slash
Comando de chat principal. Por defecto, el nombre en minúsculas.

.PARAMETER Repo
Nombre del repositorio y de la carpeta. Por defecto, el nombre en kebab-case.

.PARAMETER Destination
Carpeta donde se crea. Por defecto, la carpeta que contiene la plantilla.
#>
param(
    [Parameter(Mandatory = $true)][ValidatePattern('^[A-Z][A-Za-z0-9]+$')][string]$Name,
    [string]$Slash,
    [string]$Repo,
    [string]$Destination
)
$ErrorActionPreference = 'Stop'

$template = Split-Path -Parent $PSScriptRoot
$lower = $Name.ToLowerInvariant()
if (-not $Slash) { $Slash = "/$lower" }
if (-not $Slash.StartsWith('/')) { $Slash = "/$Slash" }
if (-not $Repo) { $Repo = ($Name -creplace '(?<=[a-z0-9])([A-Z])', '-$1').ToLowerInvariant() }
if (-not $Destination) { $Destination = Split-Path -Parent $template }
$target = Join-Path $Destination $Repo
if (Test-Path $target) { throw "Ya existe $target" }

# Copia todo menos git, dependencias instaladas y este script.
$skip = @('.git', 'node_modules', 'scripts')
New-Item -ItemType Directory -Path $target | Out-Null
Get-ChildItem -Path $template -Force | Where-Object { $skip -notcontains $_.Name } |
    ForEach-Object { Copy-Item -Path $_.FullName -Destination $target -Recurse -Force }
Get-ChildItem -Path $target -Recurse -Force -Directory -Filter node_modules |
    Remove-Item -Recurse -Force

# Cambia los nombres de la plantilla en todos los archivos de texto. El orden
# importa: primero lo más largo, para no pisar trozos. Distingue mayúsculas
# (por eso es una lista de pares y no un hashtable, que no las distingue).
$replacements = @(
    @('/addontemplate', $Slash),
    @('addon-template', $Repo),
    @('ADDONTEMPLATE', $Name.ToUpperInvariant()),
    @('AddonTemplate', $Name),
    @('addontemplate', $lower)
)
$utf8 = New-Object System.Text.UTF8Encoding($false)
Get-ChildItem -Path $target -Recurse -Force -File |
    Where-Object { $_.Extension -ne '.tga' -and $_.FullName -notmatch '\\Libs\\' -and $_.Name -ne 'package-lock.json' } |
    ForEach-Object {
        $text = [System.IO.File]::ReadAllText($_.FullName, $utf8)
        $new = $text
        foreach ($pair in $replacements) { $new = $new.Replace($pair[0], $pair[1]) }
        if ($new -ne $text) { [System.IO.File]::WriteAllText($_.FullName, $new, $utf8) }
    }
Rename-Item -Path (Join-Path $target 'AddonTemplate.toc') -NewName "$Name.toc"

Push-Location $target
try {
    git init -q -b main
    Push-Location tools
    npm ci --no-fund --no-audit --silent
    Pop-Location
    node tools/check.js
    node tools/test.js
} finally {
    Pop-Location
}
Write-Host ""
Write-Host "Listo: $target"
Write-Host "Siguiente: cambia lo marcado con EJEMPLO en Core.lua y los textos de Locales.lua."
Write-Host "Para publicar, sigue docs/publicar.md."
