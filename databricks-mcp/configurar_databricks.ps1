# Script de Configuração - Databricks MCP (Local por Projeto)
# Este script configura o servidor MCP do Databricks localmente no projeto (criando o arquivo .mcp.json na raiz).

$ErrorActionPreference = "Stop"

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "Configurando Databricks MCP (Local)..." -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# 1. Definir caminhos no perfil do usuário
$venvPath = "$env:USERPROFILE\.ai-dev-kit\.venv\Scripts\python.exe"
$serverScriptPath = "$env:USERPROFILE\.ai-dev-kit\repo\databricks-mcp-server\run_server.py"

# Verificar se os caminhos existem
if (-not (Test-Path $venvPath)) {
    Write-Host "[AVISO] Ambiente Virtual Python não encontrado em: $venvPath" -ForegroundColor Yellow
    Write-Host "Certifique-se de que o AI Dev Kit do Databricks foi instalado nesta máquina." -ForegroundColor Yellow
}

if (-not (Test-Path $serverScriptPath)) {
    Write-Host "[AVISO] Script do servidor mcp ('run_server.py') não encontrado em: $serverScriptPath" -ForegroundColor Yellow
}

# 2. Obter o perfil do Databricks do usuário
$defaultProfile = "default"
Write-Host "Para configurar o Databricks MCP, precisamos saber qual perfil do Databricks CLI usar." -ForegroundColor Gray
$profileName = Read-Host "Digite o perfil do Databricks (Pressione Enter para usar '$defaultProfile')"
if ([string]::IsNullOrWhiteSpace($profileName)) {
    $profileName = $defaultProfile
}

# 3. Definir a configuração do MCP
$escapedVenvPath = $venvPath.Replace("\", "\\")
$escapedScriptPath = $serverScriptPath.Replace("\", "\\")

$mcpConfig = [ordered]@{
    "command" = $venvPath
    "args" = @($serverScriptPath)
    "env" = @{
        "DATABRICKS_CONFIG_PROFILE" = $profileName
    }
}

# 4. Definir o caminho do arquivo .mcp.json na raiz do projeto (uma pasta acima da pasta do script)
$projectRoot = Split-Path (Split-Path $MyInvocation.MyCommand.Path -Parent) -Parent
$localMcpFile = Join-Path $projectRoot ".mcp.json"

Write-Host "[INFO] Configurando localmente no projeto em: $localMcpFile" -ForegroundColor Gray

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

function Update-LocalMcpConfig {
    param (
        [string]$filePath,
        [string]$serverKey,
        [PSCustomObject]$serverConfig
    )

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
    
    # Salvar o arquivo em UTF-8 SEM BOM
    $utf8NoBOM = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($filePath, $jsonContent, $utf8NoBOM)
    Write-Host "[SUCESSO] Arquivo de configuração local .mcp.json atualizado com sucesso!" -ForegroundColor Green
}

# 6. Executar o Update local
Update-LocalMcpConfig -filePath $localMcpFile -serverKey "databricks" -serverConfig $mcpConfig

Write-Host "[OK] Setup do Databricks concluído localmente no projeto. Lembre-se de commitar o arquivo .mcp.json." -ForegroundColor Green
