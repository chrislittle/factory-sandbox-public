#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0' }
# Get-LcLink runs on real files in the test drive, so these tests also cover
# the Markdown reader that it calls (ConvertFrom-LcMarkdown).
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

    function Get-LcTarget {
        <# The targets in one document, joined with a space. #>
        param([string]$Text)
        @(Get-LcLink -Path (New-LcFolder @{ 'a.md' = $Text }) | ForEach-Object Target) -join ' '
    }
}

Describe 'Get-LcLink: what one link says' {

    It 'gives the file, the line, the target and the kind' {
        $links = @(Get-LcLink -Path (New-LcFolder @{ 'a.md' = "# Title`n`nSee [the guide](guide.md) first." }))
        $links.Count | Should -Be 1
        $links[0].File | Should -BeExactly 'a.md'
        $links[0].Line | Should -Be 3
        $links[0].Target | Should -BeExactly 'guide.md'
        $links[0].Kind | Should -BeExactly 'file'
    }

    It 'counts lines the same with Windows line ends' {
        (Get-LcLink -Path (New-LcFolder @{ 'a.md' = "one`r`ntwo`r`n[x](y.md)" })).Line | Should -Be 3
    }

    It 'says that <Target> is a <Kind> link' -ForEach @(
        @{ Target = 'docs/guide.md'; Kind = 'file' }
        @{ Target = '../guide.md#setup'; Kind = 'file' }
        @{ Target = '#setup'; Kind = 'heading' }
        @{ Target = 'https://example.com/a'; Kind = 'web' }
        @{ Target = 'mailto:someone@example.com'; Kind = 'web' }
        @{ Target = '//example.com/a'; Kind = 'web' }
    ) {
        (Get-LcLink -Path (New-LcFolder @{ 'a.md' = "[x]($Target)" })).Kind | Should -BeExactly $Kind
    }
}

Describe 'Get-LcLink: which links it reads' {

    It 'reads two links on one line, in order' {
        Get-LcTarget 'See [one](b.md) and [two](a.md).' | Should -BeExactly 'b.md a.md'
    }

    It 'reads an image' {
        Get-LcTarget '![a picture](pictures/a.png)' | Should -BeExactly 'pictures/a.png'
    }

    It 'reads an image that is itself a link' {
        Get-LcTarget '[![a picture](a.png)](guide.md)' | Should -BeExactly 'a.png guide.md'
    }

    It 'reads the link around an image: <Text>' -ForEach @(
        @{ Text = '[![b](a.png)](guide.md "T")'; Want = 'a.png guide.md' }
        @{ Text = '[![b](a.png)](<my guide.md>)'; Want = 'a.png my guide.md' }
        @{ Text = '[![b](a.png) Guide](guide.md)'; Want = 'a.png guide.md' }
    ) {
        Get-LcTarget $Text | Should -BeExactly $Want
    }

    It 'reads an image after a link in the order of the text' {
        Get-LcTarget '[one](b.md) ![two](a.png)' | Should -BeExactly 'b.md a.png'
    }

    It 'reads a link one time when its text has <What>' -ForEach @(
        @{ What = 'parentheses'; Text = '[the guide (old)](guide.md)' }
        @{ What = 'brackets'; Text = '[see [1]](guide.md)' }
    ) {
        Get-LcTarget $Text | Should -BeExactly 'guide.md'
    }

    It 'leaves out the title of a link: <Text>' -ForEach @(
        @{ Text = '[x](guide.md "The guide")' }
        @{ Text = "[x](guide.md 'The guide')" }
        @{ Text = '[x](guide.md (The guide))' }
    ) {
        Get-LcTarget $Text | Should -BeExactly 'guide.md'
    }

    It 'reads no link when a backslash is before the bracket' {
        Get-LcTarget '\[x](no.md) [y](yes.md)' | Should -BeExactly 'yes.md'
    }

    It 'reads a target with a space in angle brackets' {
        Get-LcTarget '[x](<my guide.md>)' | Should -BeExactly 'my guide.md'
    }

    It 'reads no link in inline code, and still reads the link after it' {
        Get-LcTarget 'Write `[x](no.md)` like [this](yes.md).' | Should -BeExactly 'yes.md'
    }

    It 'reads no link in a code block fenced with <Fence>, and reads the link after it' -ForEach @(
        @{ Fence = '```' }
        @{ Fence = '~~~' }
    ) {
        Get-LcTarget "$Fence`n[x](no.md)`n$Fence`n[y](yes.md)" | Should -BeExactly 'yes.md'
    }

    It 'keeps a code block open at a shorter fence' {
        $long = '`' * 6
        $short = '`' * 3
        Get-LcTarget (@($long, '[x](no.md)', $short, '[y](no.md)', $long, '[z](yes.md)') -join "`n") | Should -BeExactly 'yes.md'
    }

    It 'keeps a code block open at <What>' -ForEach @(
        @{ What = 'a fence with text after it'; Inside = '``` more' }
        @{ What = 'a fence of the other character'; Inside = '~~~' }
        @{ What = 'a fence on the line of a list item'; Inside = '- ```' }
        @{ What = 'a fence in a quote'; Inside = '> ```' }
        @{ What = 'a fence indented by 4 spaces'; Inside = '    ```' }
    ) {
        Get-LcTarget (@('```', $Inside, '[x](no.md)', '```', '[y](yes.md)') -join "`n") | Should -BeExactly 'yes.md'
    }

    It 'closes a code block at a fence indented by 3 spaces' {
        Get-LcTarget (@('```', '[x](no.md)', '   ```', '[y](yes.md)') -join "`n") | Should -BeExactly 'yes.md'
    }

    It 'ends a code block in a quote where the quote ends' {
        Get-LcTarget (@('> ```', '> [x](no.md)', '', '[y](yes.md)') -join "`n") | Should -BeExactly 'yes.md'
    }

    It 'ends a code block in an inner quote where the inner quote ends' {
        Get-LcTarget (@('> > ```', '> > [x](no.md)', '> [y](yes.md)') -join "`n") | Should -BeExactly 'yes.md'
    }

    It 'starts a code block at the line that ends a quote' {
        Get-LcTarget (@('> ```', '> [x](no.md)', '```', '[y](no.md)', '```', '[z](yes.md)') -join "`n") | Should -BeExactly 'yes.md'
    }

    It 'starts no code block at a fence indented by 4 spaces <Where>' -ForEach @(
        @{ Where = 'after a paragraph'; Before = @('Some text.') }
        @{ Where = 'after a list that ended'; Before = @('- an item', '', 'Some text.') }
    ) {
        Get-LcTarget (@($Before + '    ```' + '[y](yes.md)') -join "`n") | Should -BeExactly 'yes.md'
    }

    It 'does not start a code block at inline code with three backticks' {
        Get-LcTarget (@('```code``` here', '[y](yes.md)') -join "`n") | Should -BeExactly 'yes.md'
    }

    It 'reads no link in a code block <Where>' -ForEach @(
        @{ Where = 'under a list item'; Lines = @('- a step:', '    ```', '    [x](no.md)', '    ```', '[y](yes.md)') }
        @{ Where = 'on the line of a list item'; Lines = @('- ```', '  [x](no.md)', '  ```', '[y](yes.md)') }
        @{ Where = 'on the line of a numbered item'; Lines = @('1. ```', '   [x](no.md)', '   ```', '[y](yes.md)') }
        @{ Where = 'in a quote'; Lines = @('> ```', '> [x](no.md)', '> ```', '[y](yes.md)') }
    ) {
        Get-LcTarget ($Lines -join "`n") | Should -BeExactly 'yes.md'
    }

    It 'gives nothing for a document with no link' {
        Get-LcTarget 'No link here (only this).' | Should -BeExactly ''
    }

    It 'gives nothing for an empty document' {
        Get-LcTarget '' | Should -BeExactly ''
    }
}

Describe 'Get-LcLink: which documents it reads' {

    It 'reads .md files in subfolders, in name order, and no other file' {
        $dir = New-LcFolder @{ 'b.md' = '[x](1.md)'; 'a/c.md' = '[x](2.md)'; 'a.txt' = '[x](3.md)' }
        @(Get-LcLink -Path $dir | ForEach-Object { "$($_.File)=$($_.Target)" }) | Should -Be @('a/c.md=2.md', 'b.md=1.md')
    }

    It 'reads a document in a hidden folder' {
        $dir = New-LcFolder @{ '.notes/a.md' = '[x](1.md)' }
        if ($IsWindows) { (Get-Item -LiteralPath (Join-Path $dir '.notes') -Force).Attributes = 'Directory, Hidden' }
        (Get-LcLink -Path $dir).File | Should -BeExactly '.notes/a.md'
    }

    It 'stops and names the document when it cannot read one' {
        $dir = New-LcFolder @{ 'locked.md' = '[x](1.md)' }
        $lock = [System.IO.File]::Open((Join-Path $dir 'locked.md'), 'Open', 'ReadWrite', 'None')
        try { { Get-LcLink -Path $dir } | Should -Throw '*locked.md*' }
        finally { $lock.Dispose() }
    }

    It 'gives nothing for a folder with no document' {
        @(Get-LcLink -Path (New-LcFolder @{})).Count | Should -Be 0
    }

    It 'throws for a folder that does not exist' {
        { Get-LcLink -Path (Join-Path $TestDrive 'missing') } | Should -Throw "*does not exist*"
    }
}
