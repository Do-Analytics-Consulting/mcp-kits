Describe 'Databricks installer hardening' {
    It 'pins the AI Dev Kit tag and full commit without a floating pull' {
        $source = Get-Content (Join-Path $PSScriptRoot '..\configurar_databricks.ps1') -Raw
        $source | Should Match '\$AiDevKitTag = "v0\.2\.0"'
        $source | Should Match '2d83988712cb87a782e136c0abe3df421156af2c'
        $source | Should Match 'git checkout --detach \$AiDevKitCommit'
        $source | Should Match 'git rev-parse HEAD'
        $source | Should Not Match 'git pull origin main'
        $source | Should Not Match 'Add-Utf8BomIfMissing'
    }

    It 'uses the pinned upstream installer interface' {
        $source = Get-Content (Join-Path $PSScriptRoot '..\configurar_databricks.ps1') -Raw
        $source | Should Match '& \$mcpInstallScript -Profile_ \$profileName -Tools \$tools'
        $source | Should Match 'DEVKIT_SCOPE = "project"'
    }

    It 'requires an explicit named Databricks profile' {
        $source = Get-Content (Join-Path $PSScriptRoot '..\configurar_databricks.ps1') -Raw
        $source | Should Match 'DatabricksProfile é obrigatório'
        $source | Should Not Match '\$defaultProfile = "DEFAULT"'
        $source | Should Not Match 'using profile ''\$defaultProfile'''
    }

    It 'defaults the project registration to Codex only' {
        $source = Get-Content (Join-Path $PSScriptRoot '..\configurar_databricks.ps1') -Raw
        $source | Should Match '\[string\]\$Client = "codex"'
        $source | Should Match '\$tools = if \(\$Client -eq "all"\)'
    }

    It 'documents project artifacts and excludes the shared runtime' {
        $guide = Get-Content (Join-Path $PSScriptRoot '..\GUIA_DATABRICKS.md') -Raw
        foreach ($artifact in @('.mcp.json', '.cursor/mcp.json', '.vscode/mcp.json', '.codex/config.toml', '.gemini/settings.json', 'opencode.json', '.kiro/settings/mcp.json')) {
            $guide | Should Match ([regex]::Escape($artifact))
        }
        $guide | Should Match 'não.*deve ser versionado'
    }
}
