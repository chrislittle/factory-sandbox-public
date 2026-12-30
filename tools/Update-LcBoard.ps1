#Requires -Version 7
<#
.SYNOPSIS
    Prints the open board, built from the Open board line of each work item in
    docs/backlog. Writes no file.
.DESCRIPTION
    The board is SHOWN, never stored. A committed board is one block that every
    pull request which opens or closes an item rewrites, so any two pull
    requests in flight collide over it. A row lives with its item, as one line
    anywhere in the item's file:

        > **Open board** | <section> | <order> | **<ITEM-ID>** | <text> |

    A line inside a fenced code block is an example, not a row.

    -Check prints nothing and exits 1 when a row is malformed or names a
    section the board does not know. tests/unit/Ledger.Tests.ps1 holds the
    rest of the rules.
#>
[CmdletBinding()]
param(
    [string]$Root = (Join-Path $PSScriptRoot '..'),
    [switch]$Check
)

$ErrorActionPreference = 'Stop'

function Get-LcBoardSection {
    <# The sections the board knows, in the order it prints them. #>
    @(
        'Waiting on the owner'
        'Open work'
        'Assessed and recorded, not wanted yet'
        'Closed since this list was last checked'
    )
}

function Get-LcBoardRow {
    <#
        Every Open board line in the item files under $Root/docs/backlog, with
        the fields it parsed and, for a malformed line, a Problem.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Root)

    $dir = Join-Path $Root 'docs' 'backlog'
    $files = @(Get-ChildItem -LiteralPath $dir -Filter '*.md' -File | Where-Object Name -ne 'README.md' | Sort-Object Name)
    foreach ($f in $files) {
        $inFence = $false
        $lineNo = 0
        foreach ($line in [System.IO.File]::ReadAllLines($f.FullName)) {
            $lineNo++
            if ($line -match '^\s*```') { $inFence = -not $inFence; continue }
            if ($inFence) { continue }
            if ($line -notmatch '^>\s*\*\*Open board\*\*') { continue }
            $m = [regex]::Match($line, '^>\s*\*\*Open board\*\*\s*\|\s*(?<section>[^|]+?)\s*\|\s*(?<order>[^|]+?)\s*\|\s*\*\*(?<label>[A-Z][A-Z0-9-]*[0-9])\*\*\s*\|\s*(?<text>.+?)\s*\|\s*$')
            $problem = $null
            if (-not $m.Success) { $problem = 'is not "> **Open board** | <section> | <order> | **<ITEM-ID>** | <text> |"' }
            elseif ($m.Groups['section'].Value -notin (Get-LcBoardSection)) { $problem = "names the section '$($m.Groups['section'].Value)', which the board does not know" }
            elseif ($m.Groups['order'].Value -notmatch '^\d+$') { $problem = "has the order '$($m.Groups['order'].Value)', which is not a whole number" }
            [pscustomobject]@{
                File    = $f.Name
                Line    = $lineNo
                Section = $m.Groups['section'].Value
                Order   = $(if ($m.Groups['order'].Value -match '^\d+$') { [int]$m.Groups['order'].Value } else { 0 })
                Label   = $m.Groups['label'].Value
                Text    = $m.Groups['text'].Value
                Problem = $problem
            }
        }
    }
}

# Dot-sourced by the tests for its functions: print nothing then.
if ($MyInvocation.InvocationName -eq '.') { return }

$Root = [System.IO.Path]::GetFullPath($Root)
$rows = @(Get-LcBoardRow -Root $Root)
$bad = @($rows | Where-Object Problem)
if ($bad.Count) {
    foreach ($r in $bad) { Write-Host "$($r.File):$($r.Line) $($r.Problem)" -ForegroundColor Red }
    exit 1
}
if ($Check) { exit 0 }

foreach ($section in Get-LcBoardSection) {
    $inSection = @($rows | Where-Object Section -eq $section | Sort-Object Order, Label)
    if (-not $inSection.Count) { continue }
    Write-Output ''
    Write-Output "## $section"
    Write-Output ''
    Write-Output '| # | Item | What |'
    Write-Output '|---|---|---|'
    foreach ($r in $inSection) { Write-Output ('| {0} | **{1}** | {2} |' -f $r.Order, $r.Label, $r.Text) }
}
