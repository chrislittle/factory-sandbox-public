#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0' }
# tools/Invoke-LcTests.ps1 is what CI's "Pester tests" job runs, so its exit
# code is what "CI result" reads. A runner that exits 0 on a file that threw
# while Pester read it, or on a run that found no test, makes a red commit
# green. Each case runs the real runner in its own pwsh on a planted folder.
BeforeAll {
    $script:repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..' '..'))
    $script:runner = Join-Path $script:repoRoot 'tools' 'Invoke-LcTests.ps1'

    function Invoke-LcRunnerOn {
        param([hashtable]$Files)
        $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        foreach ($name in $Files.Keys) {
            [System.IO.File]::WriteAllText((Join-Path $dir $name), $Files[$name])
        }
        $out = & pwsh -NoProfile -NonInteractive -File $script:runner -TestsOnly -TestPath $dir 2>&1
        [pscustomobject]@{ Exit = $LASTEXITCODE; Output = ($out -join "`n") }
    }
}

Describe 'the test runner' {

    It 'exits 0 when every test passed' {
        $r = Invoke-LcRunnerOn @{ 'Good.Tests.ps1' = "Describe 'a' { It 'b' { 1 | Should -Be 1 } }" }
        $r.Exit | Should -Be 0
        $r.Output | Should -Match '1 passed'
    }

    It 'exits 1 when a test fails' {
        $r = Invoke-LcRunnerOn @{
            'Good.Tests.ps1' = "Describe 'a' { It 'b' { 1 | Should -Be 1 } }"
            'Bad.Tests.ps1'  = "Describe 'c' { It 'd' { 1 | Should -Be 2 } }"
        }
        $r.Exit | Should -Be 1
        $r.Output | Should -Match '1 test\(s\) failed'
    }

    It 'exits 1 when a file throws while Pester reads it' {
        $r = Invoke-LcRunnerOn @{
            'Good.Tests.ps1'  = "Describe 'a' { It 'b' { 1 | Should -Be 1 } }"
            'Throw.Tests.ps1' = "Describe 'c' { throw 'broken file' }"
        }
        $r.Exit | Should -Be 1
        $r.Output | Should -Match 'threw while Pester read them: Throw\.Tests\.ps1'
    }

    It 'exits 1 when a BeforeAll block fails' {
        $r = Invoke-LcRunnerOn @{
            'Good.Tests.ps1'      = "Describe 'a' { It 'b' { 1 | Should -Be 1 } }"
            'BeforeAll.Tests.ps1' = "Describe 'c' { BeforeAll { throw 'setup broke' }; It 'd' { 1 | Should -Be 1 } }"
        }
        $r.Exit | Should -Be 1
    }

    It 'exits 1 when it finds no test' {
        $r = Invoke-LcRunnerOn @{ 'Empty.Tests.ps1' = "Describe 'a' { }" }
        $r.Exit | Should -Be 1
        $r.Output | Should -Match 'No test passed'
    }
}
