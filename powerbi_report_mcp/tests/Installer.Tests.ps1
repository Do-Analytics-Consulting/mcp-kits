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

    It 'includes every script referenced by the test command' {
        $root = Join-Path $PSScriptRoot '..\powerbi-report-mcp'
        $manifest = Get-Content (Join-Path $root 'package.json') -Raw | ConvertFrom-Json
        foreach ($script in [regex]::Matches($manifest.scripts.'test:all', 'scripts/([^\s]+\.js)')) {
            Test-Path (Join-Path $root $script.Groups[1].Value) | Should Be $true
        }
    }

    It 'includes the versioned report fixture used by the set-report test' {
        $fixture = Join-Path $PSScriptRoot '..\powerbi-report-mcp\evals\fixtures\sample.Report\definition\report.json'
        Test-Path $fixture | Should Be $true
    }

    It 'defaults registration to Codex only' {
        $source = Get-Content (Join-Path $PSScriptRoot '..\configurar_powerbi_report_mcp.ps1') -Raw
        $source | Should Match '\[string\]\$Client = "codex"'
        $source | Should Match 'if \(\$Client -eq "all"\)'
    }
}
