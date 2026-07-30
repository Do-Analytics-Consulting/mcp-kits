# Script de Configuração - Power BI Paginated MCP (pbirb-mcp)
# Este script valida a instalação do `uv`/`uvx` e configura o MCP pbirb-mcp no
# Antigravity, Claude Desktop, Claude Code, Cline e Roo Code.
# O pbirb-mcp é empacotado via PyPI e executado via `uvx` (sem instalação
# persistente do Python). Pin a `~=0.1` (pre-1.0 hard rules do projeto upstream
# permitem breaking changes em MINOR; o pin trava até você escolher atualizar).

$ErrorActionPreference = "Stop"

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "Configurando Power BI Paginated MCP (pbirb)..." -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# 1. Verificar se o `uv` (e portanto `uvx`) está disponível
$uvFound = $false
try {
    $uvVersion = & uv --version 2>&1
    if ($LASTEXITCODE -eq 0 -and $uvVersion) {
        Write-Host "[INFO] uv detectado: $uvVersion" -ForegroundColor Gray
        $uvFound = $true
    }
} catch {
    # Tentar `uvx` diretamente (em alguns instaladores só `uvx` está no PATH)
    try {
        $uvxVersion = & uvx --version 2>&1
        if ($LASTEXITCODE -eq 0 -and $uvxVersion) {
            Write-Host "[INFO] uvx detectado: $uvxVersion" -ForegroundColor Gray
            $uvFound = $true
        }
    } catch {
        $uvFound = $false
    }
}

if (-not $uvFound) {
    Write-Host "[ERRO] `uv`/`uvx` não encontrado no PATH." -ForegroundColor Red
    Write-Host "Instale o `uv` com um dos comandos abaixo e reexecute este script:" -ForegroundColor Yellow
    Write-Host "  PowerShell:  powershell -ExecutionPolicy ByPass -c `"irm https://astral.sh/uv/install.ps1 | iex`"" -ForegroundColor Yellow
    Write-Host "  ou via pip:   pip install uv" -ForegroundColor Yellow
    Write-Host "Após a instalação, feche e reabra o terminal para o PATH ser recarregado." -ForegroundColor Yellow
    Exit 1
}

# 2. Verificar pré-aquecimento do pbirb-mcp (warm-up do cache do uvx)
#    O primeiro `uvx pbirb-mcp` baixa e builda o ambiente; fazê-lo aqui
#    evita timeout na primeira chamada do cliente MCP.
Write-Host "[INFO] Pré-aquecendo o cache do pbirb-mcp (uvx pbirb-mcp@~0.1 --version)..." -ForegroundColor Cyan
try {
    & uvx "pbirb-mcp@~0.1" --version 2>&1 | Out-Null
    Write-Host "[OK] pbirb-mcp acessível via uvx." -ForegroundColor Green
} catch {
    Write-Host "[AVISO] Pré-aquecimento falhou — o uvx pode baixar o pacote na primeira invocação do cliente MCP." -ForegroundColor Yellow
    Write-Host "       Detalhe: $($_.Exception.Message)" -ForegroundColor Gray
}

# 3. Definir a configuração do MCP
#    command: uvx (Python package runner — não instala nada globalmente)
#    args:    pbirb-mcp@~0.1 (pin pre-1.0 contra breaking MINOR do upstream)
$mcpConfig = [ordered]@{
    "command" = "uvx"
    "args"     = @("pbirb-mcp@~0.1")
}

# 4. Lista de arquivos de configuração para atualizar
$configFiles = @()

# Antigravity IDE
$configFiles += "$env:USERPROFILE\.gemini\config\mcp_config.json"
$configFiles += "$env:USERPROFILE\.gemini\antigravity-ide\mcp_config.json"
$configFiles += "$env:USERPROFILE\.gemini\antigravity\mcp_config.json"

# Claude Desktop (Instalador Padrão)
$configFiles += "$env:APPDATA\Claude\claude_desktop_config.json"

# Claude Desktop (Microsoft Store / MSIX Sandbox)
if (Test-Path "$env:LOCALAPPDATA\Packages") {
    $packages = Get-ChildItem -Path "$env:LOCALAPPDATA\Packages" -Filter "Claude_*" -ErrorAction SilentlyContinue
    foreach ($pkg in $packages) {
        $configFiles += "$($pkg.FullName)\LocalCache\Roaming\Claude\claude_desktop_config.json"
        $configFiles += "$($pkg.FullName)\LocalCache\Roaming\Claude-3p\claude_desktop_config.json"
    }
}

# Claude Code (config na raiz do perfil do usuário)
$configFiles += "$env:USERPROFILE\.claude.json"

# Cline & Roo Code no VS Code
$configFiles += "$env:APPDATA\Code\User\globalStorage\saoudrizwan.claude-dev\settings\cline_mcp_settings.json"
$configFiles += "$env:APPDATA\Code\User\globalStorage\roodev.saoudrizwan.claude-dev\settings\cline_mcp_settings.json"

# 5. Funções auxiliares para conversão de JSON (compatível com PowerShell 5.1 e Core)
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
    $indent = 0
    $inString = $false
    $escaped = $false
    $result = New-Object System.Text.StringBuilder
    $len = $json.Length
    $lastWasColon = $false

    for ($i = 0; $i -lt $len; $i++) {
        $char = $json[$i]

        if ($escaped) {
            [void]$result.Append($char)
            $escaped = $false
            continue
        }

        if ($char -eq '\') {
            [void]$result.Append($char)
            if ($inString) { $escaped = $true }
            continue
        }

        if ($char -eq '"') {
            if ($lastWasColon) {
                [void]$result.Append(' ')
                $lastWasColon = $false
            }
            [void]$result.Append($char)
            $inString = -not $inString
            continue
        }

        if ($inString) {
            [void]$result.Append($char)
            continue
        }

        if ($char -eq ' ' -or $char -eq "`t" -or $char -eq "`r" -or $char -eq "`n") {
            continue
        }

        if ($char -eq '{' -or $char -eq '[') {
            if ($lastWasColon) {
                [void]$result.Append(' ')
                $lastWasColon = $false
            }
            [void]$result.Append($char)
            $indent += 4
            [void]$result.Append("`r`n")
            [void]$result.Append(' ' * $indent)
        }
        elseif ($char -eq '}' -or $char -eq ']') {
            $indent -= 4
            [void]$result.Append("`r`n")
            [void]$result.Append(' ' * $indent)
            [void]$result.Append($char)
            $lastWasColon = $false
        }
        elseif ($char -eq ',') {
            [void]$result.Append($char)
            [void]$result.Append("`r`n")
            [void]$result.Append(' ' * $indent)
            $lastWasColon = $false
        }
        elseif ($char -eq ':') {
            [void]$result.Append($char)
            $lastWasColon = $true
        }
        else {
            if ($lastWasColon) {
                [void]$result.Append(' ')
                $lastWasColon = $false
            }
            [void]$result.Append($char)
        }
    }

    return $result.ToString()
}

function Update-McpConfig {
    param (
        [string]$filePath,
        [string]$serverKey,
        [PSCustomObject]$serverConfig
    )

    $parentDir = Split-Path $filePath
    if (-not (Test-Path $parentDir)) {
        # Se a pasta pai não existir, ignorar silenciosamente.
        return
    }

    $config = @{ "mcpServers" = @{} }
    if (Test-Path $filePath) {
        try {
            $content = [System.IO.File]::ReadAllText($filePath)
            if ($content -and $content.Trim()) {
                $parsed = ConvertFrom-Json $content
                $config = Convert-PSCustomObjectToHashtable -InputObject $parsed
                if ($null -eq $config) {
                    $config = @{ "mcpServers" = @{} }
                } elseif (-not $config.ContainsKey("mcpServers")) {
                    $config["mcpServers"] = @{}
                }
            }
        } catch {
            Write-Host "[AVISO] Erro ao ler JSON existente em $filePath. Criando novo." -ForegroundColor Yellow
            $config = @{ "mcpServers" = @{} }
        }
    }

    # Garantir que mcpServers é um hashtable
    if ($null -eq $config["mcpServers"] -or -not ($config["mcpServers"] -is [System.Collections.IDictionary])) {
        $config["mcpServers"] = @{}
    }

    # Atualizar apenas a nossa chave
    $config["mcpServers"][$serverKey] = $serverConfig

    # Converter de volta para JSON comprimido e formatar
    $compressedJson = ConvertTo-Json $config -Depth 10 -Compress
    $jsonContent = Format-JsonString $compressedJson

    # Salvar o arquivo em UTF-8 SEM BOM para evitar problemas com parsers
    $utf8NoBOM = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($filePath, $jsonContent, $utf8NoBOM)
    Write-Host "[SUCESSO] Configuração do MCP atualizada em: $filePath" -ForegroundColor Green
}

# 6. Função auxiliar para atualizar o config.toml do Codex (TOML, não JSON)
function Update-CodexTomlConfig {
    param (
        [string]$filePath,
        [string]$serverKey,
        [string]$command,
        [string[]]$argsList
    )
    $parentDir = Split-Path $filePath
    if (-not (Test-Path $parentDir)) { return $false }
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

# 7. Executar o Update para cada arquivo configurado
$updatedCount = 0
foreach ($file in $configFiles) {
    if (-not (Test-Path (Split-Path $file))) {
        continue
    }
    Update-McpConfig -filePath $file -serverKey "pbirb" -serverConfig $mcpConfig
    $updatedCount++
}

$codexConfigFile = "$env:USERPROFILE\.codex\config.toml"
if (Update-CodexTomlConfig -filePath $codexConfigFile -serverKey "pbirb" -command "uvx" -argsList @("pbirb-mcp@~0.1")) {
    Write-Host "[SUCESSO] Configuração Codex atualizada em: $codexConfigFile" -ForegroundColor Green
    $updatedCount++
}

if ($updatedCount -eq 0) {
    Write-Host "[AVISO] Nenhuma pasta de configuração de IDE (Antigravity, VS Code, Claude) foi encontrada no sistema." -ForegroundColor Yellow
} else {
    Write-Host "[OK] Setup concluído! $updatedCount arquivos de configuração atualizados." -ForegroundColor Green
}

Write-Host ""
Write-Host "Próximos passos:" -ForegroundColor Cyan
Write-Host "  1. Instale o Power BI Report Builder: https://www.microsoft.com/download/details.aspx?id=105942" -ForegroundColor Gray
Write-Host "  2. Reinicie seu IDE/Agente CLI." -ForegroundColor Gray
Write-Host "  3. Teste: abra um .rdl no Report Builder, feche, peça ao agente para descrevê-lo." -ForegroundColor Gray
Write-Host "  4. Reabra o .rdl no Report Builder — deve carregar sem prompt de upgrade." -ForegroundColor Gray