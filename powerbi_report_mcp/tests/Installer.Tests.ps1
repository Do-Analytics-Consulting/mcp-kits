Describe 'Power BI Report installer hardening' {
    It 'uses the committed lockfile with npm ci' {
        $source = Get-Content (Join-Path $PSScriptRoot '..\configurar_powerbi_report_mcp.ps1') -Raw
        $source | Should Match 'npm ci --ignore-scripts'
        $source | Should Not Match '(?m)^\s*&?\s*npm install\s*$'
        Test-Path (Join-Path $PSScriptRoot '..\powerbi-report-mcp\package-lock.json') | Should Be $true
    }

    It 'declares the remediated MCP SDK range' {
        $manifest = Get-Content (Join-Path $PSScriptRoot '..\powerbi-report-mcp\package.json') -Raw | ConvertFrom-Json
        $manifest.dependencies.'@modelcontextprotocol/sdk' | Should Be '^1.30.0'
    }
}
