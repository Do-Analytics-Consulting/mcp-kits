# Registers Fabric Core MCP in Codex. OAuth is handled by the client.
$ErrorActionPreference = 'Stop'
$path = "$env:USERPROFILE\.codex\config.toml"
$parent = Split-Path $path
if (-not (Test-Path $parent)) { throw "Codex directory not found: $parent" }
if (Test-Path $path) { Copy-Item $path "$path.bak" -Force }
$content = if (Test-Path $path) { [IO.File]::ReadAllText($path) } else { '' }
$lines = $content -split "`r?`n"
$result = [Collections.Generic.List[string]]::new(); $skip = $false
foreach ($line in $lines) {
    if ($line -match '^\[') { $skip = $line -match '^\[mcp_servers\.fabric-core(\..+)?\]$' }
    if (-not $skip) { $result.Add($line) }
}
while ($result.Count -and -not $result[$result.Count - 1].Trim()) { $result.RemoveAt($result.Count - 1) }
$result.Add('')
$result.Add('[mcp_servers.fabric-core]')
$result.Add("url = 'https://api.fabric.microsoft.com/v1/mcp/core'")
$result.Add("scopes = ['https://api.fabric.microsoft.com/.default']")
[IO.File]::WriteAllText($path, (($result -join "`r`n") + "`r`n"), [Text.UTF8Encoding]::new($false))
Write-Host "[OK] Fabric Core MCP registered in: $path" -ForegroundColor Green
Write-Host 'NEXT STEP: codex mcp login fabric-core' -ForegroundColor Cyan
