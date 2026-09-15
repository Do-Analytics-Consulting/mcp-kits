# Script de Configuração - Power BI Report MCP
# Este script constrói o servidor Node.js e o configura no Antigravity, Claude e Cline.

param(
    [ValidateSet("codex", "all")]
    [string]$Client = "codex"
)

$ErrorActionPreference = "Stop"

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "Configurando Power BI Report MCP (PBIR)..." -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# 1. Verificar Node.js
try {
    $nodeVersion = & node --version 2>&1
    Write-Host "[INFO] Node.js detectado: $nodeVersion" -ForegroundColor Gray
} catch {
    Write-Host "[ERRO] Node.js não encontrado. Instale de https://nodejs.org/ (LTS >= 18)." -ForegroundColor Red
    Exit 1
}

# 2. Verificar npm
try {
    $npmVersion = & npm --version 2>&1
    Write-Host "[INFO] npm detectado: $npmVersion" -ForegroundColor Gray
} catch {
    Write-Host "[ERRO] npm não encontrado." -ForegroundColor Red
    Exit 1
}

# 3. Caminho do MCP clonado
$mcpPathLocal = Join-Path $PSScriptRoot "powerbi-report-mcp"
$mcpPathParent = Join-Path $PSScriptRoot "..\powerbi-report-mcp"
$mcpPath = $null

if (Test-Path $mcpPathLocal) {
    $mcpPath = $mcpPathLocal
    Write-Host "[INFO] Repositório do MCP detectado localmente em: $mcpPath" -ForegroundColor Gray
} elseif (Test-Path $mcpPathParent) {
    $mcpPath = $mcpPathParent
    Write-Host "[INFO] Repositório do MCP detectado na pasta vizinha em: $mcpPath" -ForegroundColor Gray
} else {
    $mcpPath = $mcpPathLocal
    Write-Host "[INFO] Pasta do powerbi-report-mcp não encontrada." -ForegroundColor Yellow
    Write-Host "[INFO] Clonando repositório oficial de: https://github.com/jonathan-pap/powerbi-report-mcp.git ..." -ForegroundColor Cyan
    try {
        & git clone https://github.com/jonathan-pap/powerbi-report-mcp.git $mcpPath
        if (-not (Test-Path $mcpPath)) { throw "Falha na criação da pasta após git clone." }
        Write-Host "[OK] Repositório clonado com sucesso em: $mcpPath" -ForegroundColor Green
    } catch {
        Write-Host "[ERRO] Falha ao clonar o repositório. Certifique-se de que o Git está instalado no PATH ou faça o clone manual:" -ForegroundColor Red
        Write-Host "git clone https://github.com/jonathan-pap/powerbi-report-mcp.git $mcpPath" -ForegroundColor Yellow
        Exit 1
    }
}


# 4. Instalar dependências e compilar
Write-Host "[INFO] Instalando dependências npm em $mcpPath..." -ForegroundColor Cyan
Set-Location $mcpPath

Write-Host "[INFO] Executando 'npm ci --ignore-scripts' a partir do package-lock.json..." -ForegroundColor Gray
try {
    & npm ci --ignore-scripts
    if ($LASTEXITCODE -ne 0) { throw "npm ci terminou com código $LASTEXITCODE." }
    Write-Host "[OK] npm ci concluído." -ForegroundColor Green
} catch {
    Write-Host "[ERRO] Falha ao executar 'npm ci --ignore-scripts'." -ForegroundColor Red
    Exit 1
}

Write-Host "[INFO] Executando 'npm run build' (TypeScript -> dist)..." -ForegroundColor Gray
try {
    & npm run build
    Write-Host "[OK] Build concluído." -ForegroundColor Green
} catch {
    Write-Host "[ERRO] Falha ao executar 'npm run build'." -ForegroundColor Red
    Exit 1
}

# Verificar se o dist/index.js foi gerado
$distPath = Join-Path $mcpPath "dist\index.js"
if (-not (Test-Path $distPath)) {
    Write-Host "[ERRO] dist/index.js não foi gerado pelo build." -ForegroundColor Red
    Exit 1
}
Write-Host "[OK] dist/index.js gerado com sucesso." -ForegroundColor Green

# 5. Definir a configuração do MCP
$mcpConfig = [ordered]@{
    "command" = "node"
    "args" = @($distPath)
}

# 6. Lista de arquivos de configuração
$configFiles = @()
if ($Client -eq "all") {
$configFiles += "$env:USERPROFILE\.gemini\config\mcp_config.json"
$configFiles += "$env:USERPROFILE\.gemini\antigravity-ide\mcp_config.json"
$configFiles += "$env:USERPROFILE\.gemini\antigravity\mcp_config.json"
$configFiles += "$env:APPDATA\Claude\claude_desktop_config.json"
if (Test-Path "$env:LOCALAPPDATA\Packages") {
    $packages = Get-ChildItem -Path "$env:LOCALAPPDATA\Packages" -Filter "Claude_*" -ErrorAction SilentlyContinue
    foreach ($pkg in $packages) {
        $configFiles += "$($pkg.FullName)\LocalCache\Roaming\Claude\claude_desktop_config.json"
        $configFiles += "$($pkg.FullName)\LocalCache\Roaming\Claude-3p\claude_desktop_config.json"
    }
}
$configFiles += "$env:APPDATA\Code\User\globalStorage\saoudrizwan.claude-dev\settings\cline_mcp_settings.json"
$configFiles += "$env:APPDATA\Code\User\globalStorage\roodev.saoudrizwan.claude-dev\settings\cline_mcp_settings.json"
$configFiles += "$env:USERPROFILE\.claude.json"
}


# 7. Função de atualização de JSON (mesma lógica do setup pbix-editor)
function Convert-PSCustomObjectToHashtable {
    param($InputObject)
    if ($InputObject -is [System.Management.Automation.PSCustomObject]) {
        $hash = @{}
        foreach ($property in $InputObject.PSObject.Properties) {
            $hash[$property.Name] = Convert-PSCustomObjectToHashtable $property.Value
        }
        return $hash
    } elseif ($InputObject -is [System.Collections.IEnumerable] -and $InputObject -isnot [System.String]) {
        $array = @()
        foreach ($item in $InputObject) {
            $array += Convert-PSCustomObjectToHashtable $item
        }
        return $array
    } else {
        return $InputObject
    }
}

function Format-JsonString {
    param([string]$json)
    $indent = 0; $inString = $false; $escaped = $false
    $result = New-Object System.Text.StringBuilder; $len = $json.Length
    $lastWasColon = $false
    for ($i = 0; $i -lt $len; $i++) {
        $char = $json[$i]
        if ($escaped) { [void]$result.Append($char); $escaped = $false; continue }
        if ($char -eq '\') { [void]$result.Append($char); if ($inString) { $escaped = $true }; continue }
        if ($char -eq '"') {
            if ($lastWasColon) { [void]$result.Append(' '); $lastWasColon = $false }
            [void]$result.Append($char); $inString = -not $inString; continue
        }
        if ($inString) { [void]$result.Append($char); continue }
        if ($char -eq ' ' -or $char -eq "`t" -or $char -eq "`r" -or $char -eq "`n") { continue }
        if ($char -eq '{' -or $char -eq '[') {
            if ($lastWasColon) { [void]$result.Append(' '); $lastWasColon = $false }
            [void]$result.Append($char); $indent += 4
            [void]$result.Append("`r`n"); [void]$result.Append(' ' * $indent)
        } elseif ($char -eq '}' -or $char -eq ']') {
            $indent -= 4; [void]$result.Append("`r`n")
            [void]$result.Append(' ' * $indent); [void]$result.Append($char); $lastWasColon = $false
        } elseif ($char -eq ',') {
            [void]$result.Append($char); [void]$result.Append("`r`n")
            [void]$result.Append(' ' * $indent); $lastWasColon = $false
        } elseif ($char -eq ':') {
            [void]$result.Append($char); $lastWasColon = $true
        } else {
            if ($lastWasColon) { [void]$result.Append(' '); $lastWasColon = $false }
            [void]$result.Append($char)
        }
    }
    return $result.ToString()
}

function ConvertFrom-JsonSafe {
    # ConvertFrom-Json do PowerShell 5.1 falha em JSON 100% valido que tenha
    # duas chaves de objeto iguais exceto por maiuscula/minuscula (ex: dois
    # projetos do Claude Code em "c:/foo" e "C:/foo") -- trata como duplicada
    # e lanca excecao, mesmo sendo chaves distintas por spec JSON (case-
    # sensitive). Fallback pro JavaScriptSerializer (.NET), que ja devolve
    # Dictionary/ArrayList -- compativel com o resto do codigo sem conversao.
    param([string]$content)
    try {
        $parsed = ConvertFrom-Json $content -ErrorAction Stop
        return Convert-PSCustomObjectToHashtable -InputObject $parsed
    } catch {
        Add-Type -AssemblyName System.Web.Extensions
        $serializer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
        $serializer.MaxJsonLength = [int]::MaxValue
        $serializer.RecursionLimit = 1000
        return $serializer.DeserializeObject($content)
    }
}

function Update-McpConfig {
    param ([string]$filePath, [string]$serverKey, [PSCustomObject]$serverConfig)
    $parentDir = Split-Path $filePath
    if (-not (Test-Path $parentDir)) { return }

    # Backup incondicional ANTES de qualquer tentativa de escrita.
    if (Test-Path $filePath) {
        Copy-Item -Path $filePath -Destination "$filePath.bak" -Force
    }

    $config = @{ "mcpServers" = @{} }
    if (Test-Path $filePath) {
        $content = [System.IO.File]::ReadAllText($filePath)
        if ($content -and $content.Trim()) {
            try {
                $config = ConvertFrom-JsonSafe -content $content
            } catch {
                Write-Host "[ERRO] Não consegui interpretar o JSON existente em $filePath (nenhum parser funcionou). Backup em $filePath.bak. Corrija o arquivo manualmente e rode de novo -- NÃO vou sobrescrever com um arquivo vazio." -ForegroundColor Red
                Exit 1
            }
            if ($null -eq $config) { $config = @{ "mcpServers" = @{} } }
            elseif (-not $config.ContainsKey("mcpServers")) { $config["mcpServers"] = @{} }
        }
    }
    if ($null -eq $config["mcpServers"] -or -not ($config["mcpServers"] -is [System.Collections.IDictionary])) {
        $config["mcpServers"] = @{}
    }
    $config["mcpServers"][$serverKey] = $serverConfig
    $compressedJson = ConvertTo-Json $config -Depth 100 -Compress
    $jsonContent = Format-JsonString $compressedJson
    $utf8NoBOM = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($filePath, $jsonContent, $utf8NoBOM)
    Write-Host "[SUCESSO] Configuração atualizada em: $filePath" -ForegroundColor Green
}

function Update-CodexTomlConfig {
    param (
        [string]$filePath,
        [string]$serverKey,
        [string]$command,
        [string[]]$argsList
    )
    $parentDir = Split-Path $filePath
    if (-not (Test-Path $parentDir)) { return $false }
    if (Test-Path $filePath) { Copy-Item -Path $filePath -Destination "$filePath.bak" -Force }
    $content = ""
    if (Test-Path $filePath) { $content = [System.IO.File]::ReadAllText($filePath) }
    $lines = if ($content) { $content -split "`r?`n" } else { @() }
    $escapedKey = [regex]::Escape($serverKey)
    $sectionHeaderPattern = "^\[mcp_servers\.$escapedKey(\..+)?\]$"
    $newLines = New-Object System.Collections.Generic.List[string]
    $skipping = $false
    foreach ($line in $lines) {
        if ($line -match "^\[") { $skipping = ($line -match $sectionHeaderPattern) }
        if (-not $skipping) { [void]$newLines.Add($line) }
    }
    while ($newLines.Count -gt 0 -and $newLines[$newLines.Count - 1].Trim() -eq "") {
        $newLines.RemoveAt($newLines.Count - 1)
    }
    $argsToml = ($argsList | ForEach-Object { "'$_'" }) -join ", "
    [void]$newLines.Add("")
    [void]$newLines.Add("[mcp_servers.$serverKey]")
    [void]$newLines.Add("command = '$command'")
    [void]$newLines.Add("args = [$argsToml]")
    $finalContent = ($newLines -join "`r`n") + "`r`n"
    $utf8NoBOM = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($filePath, $finalContent, $utf8NoBOM)
    return $true
}

$updatedCount = 0
foreach ($file in $configFiles) {
    if (-not (Test-Path (Split-Path $file))) { continue }
    Update-McpConfig -filePath $file -serverKey "powerbi-report" -serverConfig $mcpConfig
    $updatedCount++
}

$codexConfigFile = "$env:USERPROFILE\.codex\config.toml"
if (Update-CodexTomlConfig -filePath $codexConfigFile -serverKey "powerbi-report" -command "node" -argsList @($distPath)) {
    Write-Host "[SUCESSO] Configuração Codex atualizada em: $codexConfigFile" -ForegroundColor Green
    $updatedCount++
}

if ($updatedCount -eq 0) {
    Write-Host "[AVISO] Nenhuma pasta de configuração de IDE encontrada." -ForegroundColor Yellow
} else {
    Write-Host "[OK] Setup concluído! $updatedCount arquivos atualizados." -ForegroundColor Green
    Write-Host ""
    Write-Host "PROXIMO PASSO: Abra seu projeto como PBIP no Power BI Desktop" -ForegroundColor Cyan
    Write-Host "  (Arquivo -> Salvar como -> Power BI Project (.pbip))" -ForegroundColor Cyan
}
