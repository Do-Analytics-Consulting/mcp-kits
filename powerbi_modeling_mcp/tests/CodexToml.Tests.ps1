$scriptPath = Join-Path $PSScriptRoot '..\configurar_powerbi_modeling.ps1'
$tokens = $null
$parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile(
    (Resolve-Path $scriptPath), [ref]$tokens, [ref]$parseErrors
)
$updateFunction = $ast.Find({
    param($node)
    $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and
    $node.Name -eq 'Update-CodexTomlConfig'
}, $true)

Describe 'Update-CodexTomlConfig' {
    It 'defaults registration to Codex only' {
        $source = Get-Content $scriptPath -Raw
        $source | Should Match '\[string\]\$Client = "codex"'
        $source | Should Match 'if \(\$Client -eq "all"\)'
    }

    It 'can be parsed and located in the installer' {
        @($parseErrors).Count | Should Be 0
        $updateFunction | Should Not BeNullOrEmpty
    }

    . ([scriptblock]::Create($updateFunction.Extent.Text))

    It 'preserves a Modeling MCP subsection and unrelated sections' {
        $configPath = Join-Path $TestDrive 'config.toml'
        @'
[mcp_servers.other]
command = 'other-command'

[mcp_servers.powerbi-modeling-mcp]
command = 'old-command'
args = ['old-arg']

[mcp_servers.powerbi-modeling-mcp.env]
PBI_MODELING_LOG = 'verbose'

[features]
enabled = true
'@ | Set-Content -LiteralPath $configPath -NoNewline

        Update-CodexTomlConfig -filePath $configPath -serverKey 'powerbi-modeling-mcp' -command 'new-command' -argsList @('new-arg') | Should Be $true

        $content = Get-Content -LiteralPath $configPath -Raw
        $content | Should Match "command = 'new-command'"
        $content | Should Match "args = \['new-arg'\]"
        $content | Should Match "\[mcp_servers\.powerbi-modeling-mcp\.env\]"
        $content | Should Match "PBI_MODELING_LOG = 'verbose'"
        $content | Should Match "\[mcp_servers\.other\]"
        $content | Should Match "\[features\]"
    }

    It 'inserts a main section before an existing Modeling MCP subsection' {
        $configPath = Join-Path $TestDrive 'subsection-only.toml'
        @'
[mcp_servers.powerbi-modeling-mcp.env]
PBI_MODELING_LOG = 'verbose'
'@ | Set-Content -LiteralPath $configPath -NoNewline

        Update-CodexTomlConfig -filePath $configPath -serverKey 'powerbi-modeling-mcp' -command 'new-command' -argsList @('new-arg') | Should Be $true

        $content = Get-Content -LiteralPath $configPath -Raw
        $content.IndexOf('[mcp_servers.powerbi-modeling-mcp]') | Should BeLessThan $content.IndexOf('[mcp_servers.powerbi-modeling-mcp.env]')
        $content | Should Match "PBI_MODELING_LOG = 'verbose'"
    }
}

Describe 'Modeling MCP installation' {
    It 'uses an existing Windows executable or the official pinned NPM package' {
        $source = Get-Content $scriptPath -Raw
        $source | Should Match 'Find-ModelingMcpExe'
        $source | Should Match '@microsoft/powerbi-modeling-mcp@0\.5\.0-beta\.13'
        $source | Should Match 'Get-Command npx'
        $source | Should Match '& \$npx\.Source -y \$modelingMcpPackage --help'
        $source | Should Match '\$mcpCommand = "npx"'
        $source | Should Match 'Update-CodexTomlConfig -filePath \$codexConfigFile -serverKey "powerbi-modeling-mcp" -command \$mcpCommand'
        $source | Should Not Match '--install-extension'
        $source | Should Not Match 'marketplace\.visualstudio\.com/_apis/public/gallery'
    }
}
