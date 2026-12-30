function Get-LcLink {
    <#
    .SYNOPSIS
        Lists the links in each Markdown document of a folder. It does not check them.
    .DESCRIPTION
        Reads every .md file in the folder and its subfolders, in name order,
        also in a hidden folder.
        Returns one object for each link: File (the path from the folder, with
        forward slashes), Line, Target and Kind (file, heading or web).
        It writes no file and makes no network call.
    .EXAMPLE
        Get-LcLink -Path ./docs
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string]$Path
    )
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        throw "The folder '$Path' does not exist."
    }
    $root = (Get-Item -LiteralPath $Path -Force).FullName
    $documents = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force | Where-Object Extension -EQ '.md' |
            Sort-Object { [System.IO.Path]::GetRelativePath($root, $_.FullName) })
    foreach ($document in $documents) {
        $relative = [System.IO.Path]::GetRelativePath($root, $document.FullName).Replace([System.IO.Path]::DirectorySeparatorChar, [char]'/')
        foreach ($link in @(ConvertFrom-LcMarkdown -Text ([System.IO.File]::ReadAllText($document.FullName)))) {
            [pscustomobject]@{ File = $relative; Line = $link.Line; Target = $link.Target; Kind = $link.Kind }
        }
    }
}
