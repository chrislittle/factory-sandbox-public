function Find-LcBrokenLink {
    <#
    .SYNOPSIS
        Gives the broken links of a folder of Markdown documents.
    .DESCRIPTION
        Calls Get-LcLink and checks each link of the kind file. It gives one
        object for each link to a file or folder that does not exist:
        File (the path from the folder, with forward slashes), Line, Target
        and Reason (missing-file). The results keep the order of Get-LcLink.
        The part of a target after # is not part of the path. A target that
        starts with / starts at the folder of -Path; each other target starts
        at the folder of its document. A target that starts with \ or with a
        drive (C:) gets the reason outside-folder, and the file system is not
        asked about it. It does not check heading or web links.
        It writes no file and makes no network call.
    .EXAMPLE
        Find-LcBrokenLink -Path ./docs
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string]$Path
    )
    # Get-LcLink throws for a folder that does not exist, so nothing is checked
    # against a folder that is not there.
    $links = @(Get-LcLink -Path $Path)
    $root = (Get-Item -LiteralPath $Path -Force).FullName
    foreach ($link in $links) {
        if ($link.Kind -ne 'file') { continue }
        $hash = $link.Target.IndexOf([char]'#')
        $filePart = if ($hash -ge 0) { $link.Target.Substring(0, $hash) } else { $link.Target }
        $rest = $filePart.TrimStart('/')
        # Path.Combine returns a rooted second path as it is. On Windows a UNC
        # target (\\host\share) then makes an SMB call, and C:/x.md or \x.md
        # is read from outside the folder. Such a target is never given to the
        # file system: on every system it gets the reason outside-folder.
        if ($rest.StartsWith('\') -or $rest -match '^[A-Za-z]:') {
            [pscustomobject]@{ File = $link.File; Line = $link.Line; Target = $link.Target; Reason = 'outside-folder' }
            continue
        }
        $base = if ($filePart.StartsWith('/')) { $root }
        else { Split-Path -Path (Join-Path $root $link.File) -Parent }
        $full = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($base, $rest))
        if (-not (Test-Path -LiteralPath $full)) {
            [pscustomobject]@{ File = $link.File; Line = $link.Line; Target = $link.Target; Reason = 'missing-file' }
        }
    }
}
