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
    $linkPattern = '\[[^\[\]]*\]\(\s*(?:<(?<target>[^<>]+)>|(?<target>[^\s()<>]+))(?:\s+(?:"[^"]*"|''[^'']*''))?\s*\)'
    # An image inside a link, [![alt](a.png)](b.md): the outer link has no
    # plain text of its own, so its target is read from what follows the image.
    $outerPattern = '\)\]\(\s*(?<target>[^\s()<>]+)\s*\)'
    $fence = $null
    $number = 0
    foreach ($line in ($Text -split '\r?\n')) {
        $number++
        $mark = [regex]::Match($line, '^ {0,3}(?<mark>`{3,}|~{3,})(?<rest>.*)$')
        if ($fence) {
            # A fence closes with the same character, at least as many times,
            # and nothing after it.
            if ($mark.Success -and $mark.Groups['mark'].Value.StartsWith($fence) -and -not $mark.Groups['rest'].Value.Trim()) { $fence = $null }
            continue
        }
        if ($mark.Success -and -not ($mark.Value.TrimStart().StartsWith('`') -and $mark.Groups['rest'].Value.Contains('`'))) {
            $fence = $mark.Groups['mark'].Value
            continue
        }
        # Inline code becomes spaces, so each later character keeps its place.
        $plain = [regex]::Replace($line, '(?<!`)(?<tick>`+)(?!`).+?(?<!`)\k<tick>(?!`)', { param($m) ' ' * $m.Length })
        $found = @([regex]::Matches($plain, $linkPattern)) + @([regex]::Matches($plain, $outerPattern))
        foreach ($match in @($found | Sort-Object { $_.Groups['target'].Index })) {
            $target = $match.Groups['target'].Value
            $kind = if ($target.StartsWith('#')) { 'heading' }
            elseif ($target -match '^([A-Za-z][A-Za-z0-9+.-]+:|//)') { 'web' }
            else { 'file' }
            [pscustomobject]@{ Line = $number; Target = $target; Kind = $kind }
        }
    }
}
