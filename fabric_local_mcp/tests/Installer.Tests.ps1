Describe 'Fabric installer hardening' {
    It 'uses a pinned package and exposes explicit identity modes' {
        $source = Get-Content (Join-Path $PSScriptRoot '..\configurar_fabric_local.ps1') -Raw
        $source | Should Not Match '@microsoft/fabric-mcp@latest'
        $source | Should Match '@microsoft/fabric-mcp@1\.4\.0'
        $source | Should Match '\[switch\]\$Preflight'
        $source | Should Match '\[switch\]\$Login'
        $source | Should Match 'function Test-FabricAuthentication'
        $source | Should Match 'function Start-FabricLogin'
    }

    It 'does not perform login in the registration path' {
        $source = Get-Content (Join-Path $PSScriptRoot '..\configurar_fabric_local.ps1') -Raw
        $registration = $source.Substring($source.IndexOf('$files = @('))
        $registration | Should Not Match 'az login'
        $registration | Should Not Match 'Test-FabricAuthentication'
    }

    It 'defaults registration to Codex only' {
        $source = Get-Content (Join-Path $PSScriptRoot '..\configurar_fabric_local.ps1') -Raw
        $source | Should Match '\[string\]\$Client = "codex"'
        $source | Should Match 'if \(\$Client -eq "all"\)'
    }
}
