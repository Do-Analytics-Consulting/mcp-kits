# Registers Fabric MCP Local without storing credentials.
# Registration is separate from identity actions: default writes config only,
# -Preflight checks existing auth, and -Login explicitly runs az login.
param(
    [switch]$Preflight,
    [switch]$Login,
    [ValidateSet("codex", "all")]
    [string]$Client = "codex",
    [switch]$InstallAzureCli
)

$ErrorActionPreference = 'Stop'
$FabricMcpPackage = '@microsoft/fabric-mcp@1.4.0'

if ($Preflight -and $Login) { throw 'Choose only one of -Preflight or -Login.' }
if ($InstallAzureCli -and -not ($Preflight -or $Login)) {
    throw '-InstallAzureCli is only valid with explicit -Preflight or -Login.'
}

function Assert-Node20 {
    try { $version = (& node --version).Trim().TrimStart('v') } catch { throw 'Node.js 20+ is required.' }
    if ([version]$version -lt [version]'20.0.0') { throw "Node.js 20+ is required; found $version." }
    Write-Host "[INFO] Node.js detected: v$version" -ForegroundColor Gray
}

function Refresh-ProcessPath {
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machinePath;$userPath;$env:Path"
}

function Ensure-AzureCli {
    if (Get-Command az -ErrorAction SilentlyContinue) { return }
    if (-not $InstallAzureCli) {
        throw 'Azure CLI is required. After explicit approval, rerun this installer with -InstallAzureCli to install it via winget.'
    }
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'winget is unavailable. Install Azure CLI manually, run az login, then run this installer again.'
    }

    Write-Host '[INFO] Installing Azure CLI with winget...' -ForegroundColor Cyan
    & winget install --id Microsoft.AzureCLI --exact --source winget --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -ne 0) { throw 'Azure CLI installation failed. Fabric MCP was not registered.' }
    Refresh-ProcessPath
    if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
        throw 'Azure CLI was installed but is not available in this process. Open a new terminal and run this installer again.'
    }
}

function Test-FabricAuthentication {
    Ensure-AzureCli
    $resource = 'https://api.fabric.microsoft.com'
    $expiresOn = & az account get-access-token --resource $resource --query expiresOn --output tsv --only-show-errors 2>$null
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($expiresOn)) {
        throw 'No Fabric credential is available. Run this installer with -Login explicitly, then run registration again.'
    }
    Write-Host '[OK] Microsoft Entra credential for Fabric is available.' -ForegroundColor Green
}

function Start-FabricLogin {
    Ensure-AzureCli
    Write-Host '[INFO] Starting explicit az login for Fabric...' -ForegroundColor Cyan
    # Fabric users can have tenant/workspace access without an Azure
    # subscription, so keep tenant-level credentials after sign-in.
    & az login --allow-no-subscriptions --output none --only-show-errors
    if ($LASTEXITCODE -ne 0) { throw 'Azure login was not completed.' }
    Test-FabricAuthentication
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
    $config.mcpServers['fabric-local'] = @{ command = 'npx'; args = @('-y', $FabricMcpPackage, 'server', 'start', '--mode', 'all') }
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
    $result.Add("args = ['-y', '$FabricMcpPackage', 'server', 'start', '--mode', 'all']")
    [IO.File]::WriteAllText($path, (($result -join "`r`n") + "`r`n"), [Text.UTF8Encoding]::new($false))
    Write-Host "[OK] Updated: $path" -ForegroundColor Green
    return $true
}

Assert-Node20
if ($Preflight) {
    Test-FabricAuthentication
    Write-Host '[OK] Fabric preflight completed. No configuration was changed.' -ForegroundColor Green
    exit 0
}
if ($Login) {
    Start-FabricLogin
    Write-Host '[OK] Fabric login completed. No configuration was changed.' -ForegroundColor Green
    exit 0
}
$files = @()
if ($Client -eq "all") {
$files = @(
    "$env:USERPROFILE\.gemini\config\mcp_config.json",
    "$env:USERPROFILE\.gemini\antigravity-ide\mcp_config.json",
    "$env:APPDATA\Claude\claude_desktop_config.json",
    "$env:USERPROFILE\.claude.json",
    "$env:APPDATA\Code\User\globalStorage\saoudrizwan.claude-dev\settings\cline_mcp_settings.json",
    "$env:APPDATA\Code\User\globalStorage\roodev.saoudrizwan.claude-dev\settings\cline_mcp_settings.json"
)
}
$count = @($files | ForEach-Object { if (Update-JsonConfig $_) { $_ } }).Count
if (Update-CodexConfig "$env:USERPROFILE\.codex\config.toml") { $count++ }
Write-Host "[OK] Fabric MCP Local registered in $count configuration(s)." -ForegroundColor Green
