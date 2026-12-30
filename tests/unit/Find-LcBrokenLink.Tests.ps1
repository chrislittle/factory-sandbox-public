#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0' }
# Find-LcBrokenLink runs on real files in the test drive (LC-MISSING-FILE-1).
BeforeAll {
    . (Join-Path $PSScriptRoot '_Import.ps1')

    function New-LcFolder {
        <# A new folder in the test drive with the given documents: relative path = text. #>
        param([hashtable]$Files)
        $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        foreach ($name in $Files.Keys) {
            $file = Join-Path $dir $name
            New-Item -ItemType Directory -Path (Split-Path $file -Parent) -Force | Out-Null
            [System.IO.File]::WriteAllText($file, $Files[$name])
        }
        $dir
    }

    function Get-LcBrokenTarget {
        <# The broken targets of a folder, as File=Target, in the order given. #>
        param([hashtable]$Files)
        @(Find-LcBrokenLink -Path (New-LcFolder $Files) | ForEach-Object { "$($_.File)=$($_.Target)" })
    }
}

Describe 'Find-LcBrokenLink: what one result says' {

    It 'gives the file, the line, the target and the reason missing-file' {
        $found = @(Find-LcBrokenLink -Path (New-LcFolder @{ 'setup.md' = "# Setup`n`nFirst [x](install.md)." }))
        $found.Count | Should -Be 1
        $found[0].File | Should -BeExactly 'setup.md'
        $found[0].Line | Should -Be 3
        $found[0].Target | Should -BeExactly 'install.md'
        $found[0].Reason | Should -BeExactly 'missing-file'
        @($found[0].PSObject.Properties.Name) | Should -Be @('File', 'Line', 'Target', 'Reason')
    }

    It 'gives nothing when the file exists' {
        @(Find-LcBrokenLink -Path (New-LcFolder @{ 'setup.md' = '[x](install.md)'; 'install.md' = 'Install.' })).Count | Should -Be 0
    }
}

Describe 'Find-LcBrokenLink: how a target is read' {

    It 'drops the part after # when the file exists' {
        Get-LcBrokenTarget @{ 'setup.md' = '[x](install.md#step-2)'; 'install.md' = 'Install.' } | Should -BeNullOrEmpty
    }

    It 'finds a link with a heading part when the file does not exist' {
        Get-LcBrokenTarget @{ 'setup.md' = '[x](install.md#step-2)' } | Should -Be @('setup.md=install.md#step-2')
    }

    It 'reads ../b.md from the folder of the document' {
        Get-LcBrokenTarget @{ 'docs/a.md' = '[x](../b.md)'; 'b.md' = 'B.' } | Should -BeNullOrEmpty
    }

    It 'does not find b.md of the folder above for a link to b.md' {
        Get-LcBrokenTarget @{ 'docs/a.md' = '[x](b.md)'; 'b.md' = 'B.' } | Should -Be @('docs/a.md=b.md')
    }

    It 'reads /b.md from the folder of -Path' {
        Get-LcBrokenTarget @{ 'docs/a.md' = '[x](/b.md)'; 'b.md' = 'B.' } | Should -BeNullOrEmpty
    }

    It 'finds /b.md when it is only in the folder of the document' {
        Get-LcBrokenTarget @{ 'docs/a.md' = '[x](/b.md)'; 'docs/b.md' = 'B.' } | Should -Be @('docs/a.md=/b.md')
    }

    It 'accepts a link to a folder that exists' {
        Get-LcBrokenTarget @{ 'a.md' = '[x](docs)'; 'docs/b.md' = 'B.' } | Should -BeNullOrEmpty
    }

    It 'gives no result for a <Kind> link' -ForEach @(
        @{ Kind = 'heading'; Text = '[x](#setup)' }
        @{ Kind = 'web'; Text = '[x](https://example.com)' }
    ) {
        Get-LcBrokenTarget @{ 'a.md' = $Text } | Should -BeNullOrEmpty
    }
}

Describe 'Find-LcBrokenLink: the folder' {

    It 'gives two results in two documents in the order of the path' {
        Get-LcBrokenTarget @{ 'b.md' = '[x](no-b.md)'; 'a/c.md' = '[x](no-c.md)' } | Should -Be @('a/c.md=no-c.md', 'b.md=no-b.md')
    }

    It 'gives two results in one document in the order of the line' {
        Get-LcBrokenTarget @{ 'a.md' = "[x](two.md)`n[y](one.md) [z](zero.md)" } | Should -Be @('a.md=two.md', 'a.md=one.md', 'a.md=zero.md')
    }

    It 'throws for a folder that does not exist' {
        { Find-LcBrokenLink -Path (Join-Path $TestDrive 'missing') } | Should -Throw '*does not exist*'
    }
}
