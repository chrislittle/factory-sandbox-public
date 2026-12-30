@{
    RootModule        = 'LinkCheck.psm1'
    ModuleVersion     = '0.1.0'
    GUID              = '24797c2e-bccd-4e21-ac0e-b98ff227144d'
    Author            = 'contoso'
    CompanyName       = 'contoso'
    Copyright         = '(c) contoso. All rights reserved.'
    Description       = 'Finds the links in a folder of Markdown documents.'
    PowerShellVersion = '7.2'
    FunctionsToExport = @(
        'Find-LcBrokenLink'
        'Get-LcLink'
    )
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
}
