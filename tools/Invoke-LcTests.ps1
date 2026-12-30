#Requires -Version 7
<#
.SYNOPSIS
    The one way to run this repository's checks: the Pester suite on the pinned
    Pester version and, unless -TestsOnly, PSScriptAnalyzer on src and tools.

.DESCRIPTION
    It PINS the Pester version CI installs. A bare Invoke-Pester takes the
    newest installed version, which can be another major version than CI's.

    It fails on Pester's verdict, not only on the failed count: a Describe that
    throws while Pester reads it runs only the tests found before the throw and
    reports "0 failed". A container error, a failed BeforeAll or AfterAll
    block, or a run that found no test, fails the run. The exit code is 0 only
    when the run passed.

.PARAMETER TestPath
    A folder or ONE test file. Default: tests/unit.

.PARAMETER TestsOnly
    Run the Pester tests alone, with no analyzer.

.PARAMETER LintOnly
    Run the analyzer alone, with no Pester tests (the CI job "Lint").
#>
[CmdletBinding()]
param(
    # The versions .github/workflows/ci.yml installs. Change both together.
    [Parameter()][string]$PesterVersion = '5.9.1',
    [Parameter()][string]$AnalyzerVersion = '1.25.0',
    [Parameter()][string]$TestPath = 'tests/unit',
    [Parameter()][switch]$TestsOnly,
    [Parameter()][switch]$LintOnly
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
Push-Location $repoRoot
try {
    # Pin Pester BEFORE anything else loads it: PSScriptAnalyzer loads the
    # Pester assembly, and after that another Pester version does not import.
    if (-not $LintOnly) {
        if (-not (Get-Module Pester -ListAvailable | Where-Object { $_.Version -eq [version]$PesterVersion })) {
            throw "Pester $PesterVersion is not installed. Install it with: Install-Module Pester -RequiredVersion $PesterVersion -Force -SkipPublisherCheck -Scope CurrentUser"
        }
        Import-Module Pester -RequiredVersion $PesterVersion -Force
    }

    if (-not $TestsOnly) {
        Write-Host 'PSScriptAnalyzer...' -ForegroundColor Cyan
        if (-not (Get-Module PSScriptAnalyzer -ListAvailable | Where-Object { $_.Version -eq [version]$AnalyzerVersion })) {
            throw "PSScriptAnalyzer $AnalyzerVersion is not installed. Install it with: Install-Module PSScriptAnalyzer -RequiredVersion $AnalyzerVersion -Force -Scope CurrentUser"
        }
        Import-Module PSScriptAnalyzer -RequiredVersion $AnalyzerVersion -Force
        $found = @(@('src', 'tools') | Where-Object { Test-Path -LiteralPath $_ } | ForEach-Object {
                Invoke-ScriptAnalyzer -Path $_ -Recurse -Settings ./PSScriptAnalyzerSettings.psd1
            })
        if ($found.Count) {
            $found | Format-Table -AutoSize | Out-String | Write-Host
            Write-Host "  $($found.Count) PSScriptAnalyzer finding(s)." -ForegroundColor Red
            exit 1
        }
        Write-Host '  clean' -ForegroundColor Green
    }

    if (-not $LintOnly) {
        Write-Host "Pester $PesterVersion on $TestPath..." -ForegroundColor Cyan
        $config = New-PesterConfiguration
        $config.Run.Path = $TestPath
        $config.Run.PassThru = $true
        $config.Output.Verbosity = 'Normal'
        $result = Invoke-Pester -Configuration $config

        $containerErrors = @($result.Containers | Where-Object { $_.ErrorRecord.Count -gt 0 })
        $problems = @()
        if ($result.Result -ne 'Passed') { $problems += "Pester says the run is $($result.Result)." }
        if ($result.FailedCount) { $problems += "$($result.FailedCount) test(s) failed." }
        if ($result.FailedBlocksCount) { $problems += "$($result.FailedBlocksCount) block(s) failed in BeforeAll or AfterAll." }
        if ($containerErrors.Count) { $problems += "$($containerErrors.Count) file(s) threw while Pester read them: $(($containerErrors | ForEach-Object { Split-Path ([string]$_.Item) -Leaf }) -join ', ')." }
        if ($result.TotalCount -eq 0 -or $result.PassedCount -eq 0) { $problems += 'No test passed, so the run proves nothing.' }
        if ($problems.Count) {
            foreach ($line in $problems) { Write-Host "  $line" -ForegroundColor Red }
            exit 1
        }
        Write-Host ('  {0} passed, {1} skipped' -f $result.PassedCount, $result.SkippedCount) -ForegroundColor Green
    }
    $global:LASTEXITCODE = 0
}
finally {
    Pop-Location
}
