function ConvertFrom-LcMarkdown {
    <#
    .SYNOPSIS
        Reads the inline links and images in a Markdown text. Pure: it opens no file.
    .DESCRIPTION
        Returns one object for each link, in the order of the text:
          Line    the line number, from 1
          Target  the text between the parentheses, with no title and no < >
          Kind    file, heading (starts with #) or web (starts with a scheme or //)
        It reads no link inside a fenced code block or inside inline code.
        docs/design.md lists the link forms that it does not read.
    .EXAMPLE
        ConvertFrom-LcMarkdown -Text 'See [the guide](guide.md).'
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string]$Text
    )
    # The text of a link can hold one more pair of brackets: [see [1]](a.md).
    $words = '\[(?:[^\[\]]|\[[^\[\]]*\])*\]'
    $target = '\(\s*(?:<(?<target>[^<>]+)>|(?<target>[^\s()<>]+))(?:\s+(?:"[^"]*"|''[^'']*''|\([^()]*\)))?\s*\)'
    $imagePattern = '(?<!\\)!' + $words + $target
    $linkPattern = '(?<!\\)' + $words + $target
    # An opening fence can be indented or on the line of a list item. A closing
    # fence can only be indented. Both are read after the > marks of a quote.
    $openPattern = '^(?<lead>\s*(?:(?:[-*+]|\d+[.)])\s+)?)(?<mark>`{3,}|~{3,})(?<rest>.*)$'
    $closePattern = '^(?<lead>\s*)(?<mark>`{3,}|~{3,})\s*$'
    $fence = $null
    $inList = $false
    $number = 0
    foreach ($line in ($Text -split '\r?\n')) {
        $number++
        $quote = [regex]::Match($line, '^(?:\s*> ?)*').Value
        $depth = $quote.Split('>').Count - 1
        if ($fence -and $depth -ge $fence.Depth) {
            # A > past the depth of the opening fence is text of the block.
            $inside = [regex]::Replace($line, "^(?:\s*> ?){$($fence.Depth)}", '')
            $close = [regex]::Match($inside, $closePattern)
            # A fence closes with the same character, at least as many times,
            # with nothing after it, and at most 3 spaces deeper.
            if ($close.Success -and $close.Groups['mark'].Value.StartsWith($fence.Mark) -and $close.Groups['lead'].Length -le $fence.Indent + 3) { $fence = $null }
            continue
        }
        # A block in a quote ends at the first line outside that quote.
        $fence = $null
        $inside = $line.Substring($quote.Length)
        $open = [regex]::Match($inside, $openPattern)
        if ($inside -match '^\s*(?:[-*+]|\d+[.)])\s') { $inList = $true }
        elseif ($inside -match '^\S') { $inList = $false }
        # Three backticks with another backtick later in the line are inline
        # code. Outside a list, a line indented by 4 spaces starts no block.
        $isCode = $open.Groups['mark'].Value.StartsWith('`') -and $open.Groups['rest'].Value.Contains('`')
        if ($open.Success -and -not $isCode -and ($inList -or $open.Groups['lead'].Length -le 3)) {
            $fence = @{ Mark = $open.Groups['mark'].Value; Indent = $open.Groups['lead'].Length; Depth = $depth }
            continue
        }
        # Inline code becomes spaces, so each later character keeps its place.
        $plain = [regex]::Replace($line, '(?<!`)(?<tick>`+)(?!`).+?(?<!`)\k<tick>(?!`)', { param($m) ' ' * $m.Length })
        # The images are read first and become spaces. So an image inside a
        # link is one image and one link, and no text is read twice.
        $images = @([regex]::Matches($plain, $imagePattern))
        $plain = [regex]::Replace($plain, $imagePattern, { param($m) ' ' * $m.Length })
        $links = @([regex]::Matches($plain, $linkPattern))
        foreach ($match in @($images + $links | Sort-Object { $_.Groups['target'].Index })) {
            $value = $match.Groups['target'].Value
            $kind = if ($value.StartsWith('#')) { 'heading' }
            elseif ($value -match '^([A-Za-z][A-Za-z0-9+.-]+:|//)') { 'web' }
            else { 'file' }
            [pscustomobject]@{ Line = $number; Target = $value; Kind = $kind }
        }
    }
}
