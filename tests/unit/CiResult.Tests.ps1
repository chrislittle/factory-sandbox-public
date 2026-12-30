#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0' }
# The "CI result" job is what a person or a tool reads to know
# whether a commit passed. An aggregate job proven only on all-green runs can
# pass a red commit, so its own script is lifted out of ci.yml and RUN with
# each result GitHub can give.
BeforeAll {
    $script:repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..' '..'))
    $script:ciPath = Join-Path $script:repoRoot '.github' 'workflows' 'ci.yml'
    $script:lines = [System.IO.File]::ReadAllLines($script:ciPath)

    # The job ids under "jobs:", in the order ci.yml writes them.
    $jobsAt = [Array]::IndexOf($script:lines, 'jobs:')
    $script:jobIds = @($script:lines[($jobsAt + 1)..($script:lines.Count - 1)] |
            Where-Object { $_ -match '^  (?<id>[a-z][a-z0-9-]*):\s*$' } | ForEach-Object { $Matches['id'] })

    # The script of the step "Every job passed": the lines after its "run: |"
    # that are indented deeper than "run:".
    $stepAt = [Array]::FindIndex($script:lines, [Predicate[string]] { param($l) $l -match '^\s*- name: Every job passed\s*$' })
    $runAt = [Array]::FindIndex($script:lines, $stepAt, [Predicate[string]] { param($l) $l -match '^\s*run: \|\s*$' })
    $indent = ($script:lines[$runAt] -replace '^(\s*).*$', '$1').Length
    $body = foreach ($l in $script:lines[($runAt + 1)..($script:lines.Count - 1)]) {
        if ($l.Trim() -and (($l -replace '^(\s*).*$', '$1').Length -le $indent)) { break }
        $l
    }
    $script:resultScript = Join-Path $TestDrive 'ci-result.ps1'
    [System.IO.File]::WriteAllText($script:resultScript, ($body -join "`n"))

    function Invoke-LcCiResult {
        param([AllowEmptyString()][string]$Needs)
        $env:LC_NEEDS = $Needs
        try {
            $out = & pwsh -NoProfile -NonInteractive -File $script:resultScript 2>&1
            [pscustomobject]@{ Exit = $LASTEXITCODE; Output = ($out -join "`n") }
        }
        finally { Remove-Item Env:LC_NEEDS -ErrorAction SilentlyContinue }
    }
}

Describe 'the CI result job' {

    It 'ci.yml has the jobs Pester tests, Lint and CI result' {
        $script:jobIds | Should -Be @('tests', 'lint', 'ci-result')
        $names = @($script:lines | Where-Object { $_ -match '^    name: (?<n>.+)$' } | ForEach-Object { $Matches['n'] })
        $names | Should -Be @('Pester tests', 'Lint', 'CI result')
    }

    It 'is named exactly "CI result", needs every other job and always runs' {
        $resultAt = [Array]::IndexOf($script:lines, '  ci-result:')
        $script:lines[$resultAt + 1] | Should -Be '    name: CI result'
        $needs = [regex]::Match($script:lines[$resultAt + 2], '^\s*needs:\s*\[(?<n>[^\]]*)\]').Groups['n'].Value -split ',' | ForEach-Object Trim
        @($needs | Sort-Object) | Should -Be @($script:jobIds | Where-Object { $_ -ne 'ci-result' } | Sort-Object)
        $script:lines[$resultAt + 3] | Should -Match '^\s*if: \$\{\{ always\(\) \}\}\s*$' -Because 'it must run when a job it needs fails'
    }

    It 'reads only the repository and pins every action by its full commit SHA' {
        $script:lines | Should -Contain 'permissions:'
        $script:lines[[Array]::IndexOf($script:lines, 'permissions:') + 1] | Should -Be '  contents: read'
        $uses = @($script:lines | Where-Object { $_ -match '^\s*-?\s*uses:' })
        $uses.Count | Should -BeGreaterThan 0
        @($uses | Where-Object { $_ -notmatch 'uses: [\w.-]+/[\w.-]+@[0-9a-f]{40} # v\d' }) | Should -BeNullOrEmpty
    }

    It 'found its script in ci.yml' {
        [System.IO.File]::ReadAllText($script:resultScript) | Should -Match 'LC_NEEDS'
    }

    It 'passes when every job passed' {
        $r = Invoke-LcCiResult '{"tests":{"result":"success"},"lint":{"result":"success"}}'
        $r.Exit | Should -Be 0
    }

    It 'fails when a job is <_>' -ForEach @('failure', 'cancelled', 'skipped', '') {
        $r = Invoke-LcCiResult ('{"tests":{"result":"success"},"lint":{"result":"' + $_ + '"}}')
        $r.Exit | Should -Be 1
        $r.Output | Should -Match 'did not pass: lint'
    }

    It 'fails when no job result came: <_>' -ForEach @('{}', '', 'null') {
        $r = Invoke-LcCiResult $_
        $r.Exit | Should -Be 1
    }
}
