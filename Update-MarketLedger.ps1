[CmdletBinding()]
param(
    [string] $Source = (Join-Path $PSScriptRoot 'MarketLedger'),
    [string] $GameFolder
)

$ErrorActionPreference = 'Stop'
if (-not $GameFolder) {
    $GameFolder = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft').InstallPath
}
if (-not $GameFolder) {
    throw 'Set -GameFolder to the path of your _forever_ folder.'
}

$addonRoot = Join-Path $GameFolder 'Interface\AddOns'
if (-not (Test-Path -LiteralPath $addonRoot -PathType Container)) {
    throw 'Set -GameFolder to the _forever_ folder that contains Interface\AddOns.'
}

$addonRoot = (Resolve-Path -LiteralPath $addonRoot).ProviderPath
$sourceRoot = (Resolve-Path -LiteralPath $Source).ProviderPath
$target = [System.IO.Path]::GetFullPath((Join-Path $addonRoot 'MarketLedger'))
if ($sourceRoot.TrimEnd('\') -eq $target.TrimEnd('\')) {
    throw 'Choose a source folder outside the game installation.'
}

$manifest = Join-Path $sourceRoot 'MarketLedger.toc'
$luaFiles = @(
    Get-Content -LiteralPath $manifest | Where-Object { $_ -match '^[A-Za-z0-9_-]+\.lua$' }
)
if ($luaFiles.Count -eq 0) {
    throw 'The Market Ledger manifest must list its Lua files.'
}
$files = $luaFiles + @('README.md', 'MarketLedger.toc')
foreach ($file in $files) {
    if (-not (Test-Path -LiteralPath (Join-Path $sourceRoot $file) -PathType Leaf)) {
        throw "Missing source file: $file"
    }
}

New-Item -ItemType Directory -Path $target -Force | Out-Null
foreach ($file in $files) {
    $original = Join-Path $sourceRoot $file
    $installed = Join-Path $target $file
    Copy-Item -LiteralPath $original -Destination $installed -Force
    if ((Get-FileHash -LiteralPath $original).Hash -ne (Get-FileHash -LiteralPath $installed).Hash) {
        throw "Installed file does not match the source: $file"
    }
}

Write-Output "Installed and verified Market Ledger in $target"
