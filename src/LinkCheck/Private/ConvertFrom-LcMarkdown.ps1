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
    # A fence can be indented, in a quote, or on the line of a list item.
    $fencePattern = '^[\s>]*(?:(?:[-*+]|\d+[.)])\s+)?(?<mark>`{3,}|~{3,})(?<rest>.*)$'
    $fence = $null
    $number = 0
    foreach ($line in ($Text -split '\r?\n')) {
        $number++
        $mark = [regex]::Match($line, $fencePattern)
        if ($fence) {
            # A fence closes with the same character, at least as many times,
            # and nothing after it.
            if ($mark.Success -and $mark.Groups['mark'].Value.StartsWith($fence) -and -not $mark.Groups['rest'].Value.Trim()) { $fence = $null }
            continue
        }
        # Three backticks with another backtick later in the line are inline code.
        if ($mark.Success -and -not ($mark.Groups['mark'].Value.StartsWith('`') -and $mark.Groups['rest'].Value.Contains('`'))) {
            $fence = $mark.Groups['mark'].Value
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
