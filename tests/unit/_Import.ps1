# Dot-sourced by every test file of a module function: loads the module from
# this working copy, never an installed copy with the same name.
$script:linkCheckModule = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..' '..' 'src' 'LinkCheck' 'LinkCheck.psd1'))
Get-Module LinkCheck | Remove-Module -Force
Import-Module $script:linkCheckModule -Force -ErrorAction Stop
