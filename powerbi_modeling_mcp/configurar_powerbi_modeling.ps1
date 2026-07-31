# Script de Configuração - Power BI Modeling MCP
# Este script localiza o executável do MCP de Modelagem do Power BI e o configura no Antigravity, Claude e Cline.

$ErrorActionPreference = "Stop"

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "Configurando Power BI Modeling MCP..." -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# 1. Procurar o executável powerbi-modeling-mcp.exe
$pathsToSearch = @(
    "$env:USERPROFILE\.antigravity-ide\extensions",
    "$env:USERPROFILE\.vscode\extensions"
)

$exePath = $null

foreach ($dir in $pathsToSearch) {
    if (Test-Path $dir) {
        $found = Get-ChildItem -Path $dir -Filter "powerbi-modeling-mcp.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found) {
            $exePath = $found.FullName
            break
        }
    }
}

if ($null -eq $exePath) {
    Write-Host "[AVISO] Executável 'powerbi-modeling-mcp.exe' não encontrado nos diretórios de extensão." -ForegroundColor Yellow
    Write-Host "Por favor, instale o arquivo VSIX no seu IDE (Antigravity ou VS Code) antes de continuar." -ForegroundColor Yellow
    Write-Host "Arquivo VSIX disponível no diretório raiz do projeto." -ForegroundColor Yellow
    Exit 1
}

Write-Host "[INFO] Executável encontrado em: $exePath" -ForegroundColor Gray

# 2. Perguntar se o agente deve escrever sem prompt de confirmação
#    Sem --skip-confirmation, o binário pede confirmação a cada escrita no
#    modelo (medida, tabela, relacionamento) -- mais seguro, mas trava a
#    automação esperando um humano clicar. Com a flag, o agente escreve
#    direto. Padrão é MANTER a confirmação (mais seguro); só pula se o
#    usuário confirmar explicitamente.
Write-Host ""
Write-Host "Sem confirmação, o agente escreve no modelo (medidas, tabelas, relacionamentos) sem pedir aprovação a cada mudança." -ForegroundColor Gray
$skipConfirmReply = Read-Host "Pular confirmação de escrita? (y/N)"
$mcpArgs = @("--start")
if ($skipConfirmReply -match '^(y|s|yes|sim)$') {
    $mcpArgs += "--skip-confirmation"
    Write-Host "[INFO] Confirmação de escrita DESLIGADA (--skip-confirmation)." -ForegroundColor Yellow
} else {
    Write-Host "[INFO] Confirmação de escrita MANTIDA (padrão do binário)." -ForegroundColor Gray
}

# 3. Definir a configuração do MCP
# Nota: Dobrar as barras invertidas para o formato JSON no Windows
$escapedExePath = $exePath.Replace("\", "\\")
$mcpConfig = [ordered]@{
    "command" = $exePath
    "args" = $mcpArgs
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
        # Se a pasta pai não existir, o cliente correspondente não está instalado. Ignorar silenciosamente.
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

    # Converter de volta para JSON comprimido e formatar lindamente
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
    if (-not (Test-Path $parentDir)) {
        return $false
    }

    $content = ""
    if (Test-Path $filePath) {
        $content = [System.IO.File]::ReadAllText($filePath)
    }

    $lines = if ($content) { $content -split "`r?`n" } else { @() }
    $escapedKey = [regex]::Escape($serverKey)
    $sectionHeaderPattern = "^\[mcp_servers\.$escapedKey(\..+)?\]$"
    $newLines = New-Object System.Collections.Generic.List[string]
    $skipping = $false
    foreach ($line in $lines) {
        if ($line -match "^\[") {
            $skipping = ($line -match $sectionHeaderPattern)
        }
        if (-not $skipping) {
            [void]$newLines.Add($line)
        }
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

# 7. Executar o Update para cada arquivo configurado (JSON)
$updatedCount = 0
foreach ($file in $configFiles) {
    if (-not (Test-Path (Split-Path $file))) {
        continue
    }
    Update-McpConfig -filePath $file -serverKey "powerbi-modeling-mcp" -serverConfig $mcpConfig
    $updatedCount++
}

# 8. Codex (VS Code / Desktop) — config.toml separado, formato TOML
$codexConfigFile = "$env:USERPROFILE\.codex\config.toml"
if (Update-CodexTomlConfig -filePath $codexConfigFile -serverKey "powerbi-modeling-mcp" -command $exePath -argsList $mcpArgs) {
    Write-Host "[SUCESSO] Configuração Codex atualizada em: $codexConfigFile" -ForegroundColor Green
    $updatedCount++
}

if ($updatedCount -eq 0) {
    Write-Host "[AVISO] Nenhuma pasta de configuração de IDE (Antigravity, VS Code, Claude, Codex) foi encontrada no sistema." -ForegroundColor Yellow
} else {
    Write-Host "[OK] Setup concluído! $updatedCount arquivos de configuração atualizados." -ForegroundColor Green
}
