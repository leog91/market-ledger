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
$sourceFiles = @($luaFiles | ForEach-Object { Join-Path $sourceRoot $_ })
$sourceFiles += $manifest, (Join-Path $PSScriptRoot 'README.md')
foreach ($file in $sourceFiles) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Missing source file: $file"
    }
}

New-Item -ItemType Directory -Path $target -Force | Out-Null
foreach ($file in $sourceFiles) {
    $installed = Join-Path $target (Split-Path -Leaf $file)
    Copy-Item -LiteralPath $file -Destination $installed -Force
    if ((Get-FileHash -LiteralPath $file).Hash -ne (Get-FileHash -LiteralPath $installed).Hash) {
        throw "Installed file does not match the source: $file"
    }
}

Write-Output "Installed and verified Market Ledger in $target"
