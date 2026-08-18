# Registers Fabric MCP Local without storing credentials.
$ErrorActionPreference = 'Stop'

function Assert-Node20 {
    try { $version = (& node --version).Trim().TrimStart('v') } catch { throw 'Node.js 20+ is required.' }
    if ([version]$version -lt [version]'20.0.0') { throw "Node.js 20+ is required; found $version." }
    Write-Host "[INFO] Node.js detected: v$version" -ForegroundColor Gray
}

function Convert-PSCustomObjectToHashtable($InputObject) {
    if ($InputObject -is [Management.Automation.PSCustomObject]) {
        $result = @{}
        foreach ($property in $InputObject.PSObject.Properties) { $result[$property.Name] = Convert-PSCustomObjectToHashtable $property.Value }
        return $result
    }
    if ($InputObject -is [Collections.IEnumerable] -and $InputObject -isnot [string]) {
        return @($InputObject | ForEach-Object { Convert-PSCustomObjectToHashtable $_ })
    }
    return $InputObject
}

function ConvertFrom-JsonSafe([string]$content) {
    try {
        return Convert-PSCustomObjectToHashtable (ConvertFrom-Json $content -ErrorAction Stop)
    } catch {
        # Windows PowerShell rejects valid JSON with keys that differ only by
        # case. This fallback preserves those configurations.
        Add-Type -AssemblyName System.Web.Extensions
        $serializer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
        $serializer.MaxJsonLength = [int]::MaxValue
        $serializer.RecursionLimit = 1000
        return $serializer.DeserializeObject($content)
    }
}

function Read-Config([string]$path) {
    if (-not (Test-Path $path)) { return @{ mcpServers = @{} } }
    $text = [IO.File]::ReadAllText($path)
    if (-not $text.Trim()) { return @{ mcpServers = @{} } }
    try { $value = ConvertFrom-JsonSafe $text } catch { throw "Invalid JSON in $path. The file was not overwritten." }
    if (-not $value.ContainsKey('mcpServers') -or $value.mcpServers -isnot [Collections.IDictionary]) { $value.mcpServers = @{} }
    return $value
}

function Update-JsonConfig([string]$path) {
    $parent = Split-Path $path
    if (-not (Test-Path $parent)) { return $false }
    if (Test-Path $path) { Copy-Item $path "$path.bak" -Force }
    $config = Read-Config $path
    $config.mcpServers['fabric-local'] = @{ command = 'npx'; args = @('-y', '@microsoft/fabric-mcp@latest', 'server', 'start', '--mode', 'all') }
    [IO.File]::WriteAllText($path, ($config | ConvertTo-Json -Depth 100), [Text.UTF8Encoding]::new($false))
    Write-Host "[OK] Updated: $path" -ForegroundColor Green
    return $true
}

function Update-CodexConfig([string]$path) {
    $parent = Split-Path $path
    if (-not (Test-Path $parent)) { return $false }
    if (Test-Path $path) { Copy-Item $path "$path.bak" -Force }
    $content = if (Test-Path $path) { [IO.File]::ReadAllText($path) } else { '' }
    $lines = $content -split "`r?`n"
    $result = [Collections.Generic.List[string]]::new(); $skip = $false
    foreach ($line in $lines) {
        if ($line -match '^\[') { $skip = $line -match '^\[mcp_servers\.fabric-local(\..+)?\]$' }
        if (-not $skip) { $result.Add($line) }
    }
    while ($result.Count -and -not $result[$result.Count - 1].Trim()) { $result.RemoveAt($result.Count - 1) }
    $result.Add('')
    $result.Add('[mcp_servers.fabric-local]')
    $result.Add("command = 'npx'")
    $result.Add("args = ['-y', '@microsoft/fabric-mcp@latest', 'server', 'start', '--mode', 'all']")
    [IO.File]::WriteAllText($path, (($result -join "`r`n") + "`r`n"), [Text.UTF8Encoding]::new($false))
    Write-Host "[OK] Updated: $path" -ForegroundColor Green
    return $true
}

Assert-Node20
$files = @(
    "$env:USERPROFILE\.gemini\config\mcp_config.json",
    "$env:USERPROFILE\.gemini\antigravity-ide\mcp_config.json",
    "$env:APPDATA\Claude\claude_desktop_config.json",
    "$env:USERPROFILE\.claude.json",
    "$env:APPDATA\Code\User\globalStorage\saoudrizwan.claude-dev\settings\cline_mcp_settings.json",
    "$env:APPDATA\Code\User\globalStorage\roodev.saoudrizwan.claude-dev\settings\cline_mcp_settings.json"
)
$count = @($files | ForEach-Object { if (Update-JsonConfig $_) { $_ } }).Count
if (Update-CodexConfig "$env:USERPROFILE\.codex\config.toml") { $count++ }
Write-Host "[OK] Fabric MCP Local registered in $count configuration(s)." -ForegroundColor Green
