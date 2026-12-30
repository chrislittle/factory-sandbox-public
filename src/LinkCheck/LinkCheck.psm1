#Requires -Version 7.2
# Loads one function per file from Private/ and Public/. The manifest
# (LinkCheck.psd1) says which functions are exported.
$ErrorActionPreference = 'Stop'

foreach ($folder in @('Private', 'Public')) {
    $dir = Join-Path $PSScriptRoot $folder
    if (-not (Test-Path -LiteralPath $dir)) { continue }
    foreach ($file in @(Get-ChildItem -LiteralPath $dir -Filter '*.ps1' -File | Sort-Object Name)) {
        . $file.FullName
    }
}
