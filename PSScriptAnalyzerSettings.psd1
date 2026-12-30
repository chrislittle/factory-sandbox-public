@{
    Severity     = @('Error', 'Warning')
    ExcludeRules = @(
        # The tools write progress for the person who runs them.
        'PSAvoidUsingWriteHost'
    )
    Rules        = @{
        PSUseCompatibleSyntax = @{
            Enable         = $true
            TargetVersions = @('7.2')
        }
    }
}
