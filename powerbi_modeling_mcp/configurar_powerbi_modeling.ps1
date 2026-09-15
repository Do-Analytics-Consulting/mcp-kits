# Script de Configuração - Power BI Modeling MCP
# Este script localiza o executável do MCP de Modelagem do Power BI e o configura no Antigravity, Claude e Cline.

param(
    [ValidateSet("codex", "all")]
    [string]$Client = "codex"
)

$ErrorActionPreference = "Stop"

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "Configurando Power BI Modeling MCP..." -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# 1. Procurar o executável powerbi-modeling-mcp.exe
#    Extensão publicada no VS Code Marketplace (publisher "analysis-services",
#    id "powerbi-modeling-mcp") -- atualiza com frequência, por isso não
#    vendorizamos .vsix no kit: instalamos direto do Marketplace por ID.
$extensionId = "analysis-services.powerbi-modeling-mcp"
$pathsToSearch = @(
    "$env:USERPROFILE\.antigravity-ide\extensions",
    "$env:USERPROFILE\.vscode\extensions"
)

function Find-ModelingMcpExe {
    $matches = @()
    foreach ($dir in $pathsToSearch) {
        if (Test-Path $dir) {
            $matches += Get-ChildItem -Path $dir -Filter "powerbi-modeling-mcp.exe" -Recurse -ErrorAction SilentlyContinue
        }
    }
    if ($matches.Count -eq 0) { return $null }
    # Várias versões podem coexistir lado a lado (ex: 0.1.9 e 0.4.0 juntas).
    # LastWriteTime NÃO é confiável pra saber qual é a mais nova (timestamp de
    # extração, não de versão) -- extrai o número de versão do nome da pasta
    # da extensão e ordena por [version] de verdade.
    $withVersion = $matches | ForEach-Object {
        $version = [version]"0.0.0"
        if ($_.FullName -match 'powerbi-modeling-mcp-(\d+\.\d+\.\d+)') {
            $version = [version]$Matches[1]
        }
        [PSCustomObject]@{ Path = $_.FullName; Version = $version }
    }
    return ($withVersion | Sort-Object Version -Descending | Select-Object -First 1).Path
}

function Get-ModelingExtensionClients {
    $clients = @()
    foreach ($name in @("code", "antigravity")) {
        $command = Get-Command $name -ErrorAction SilentlyContinue
        if ($command) { $clients += $command.Source }
    }
    return $clients
}

function Install-ModelingExtension {
    $clients = Get-ModelingExtensionClients
    foreach ($client in $clients) {
        Write-Host "[INFO] Instalando via $client..." -ForegroundColor Cyan
        & $client --install-extension $extensionId --force
        if ($LASTEXITCODE -eq 0) {
            $exe = Find-ModelingMcpExe
            if ($exe -and (Get-Item -LiteralPath $exe).Length -gt 0) { return $exe }
        }
    }

    if ($clients.Count -eq 0) { return $null }
    $vsixPath = Join-Path ([IO.Path]::GetTempPath()) "powerbi-modeling-mcp-$([guid]::NewGuid()).vsix"
    try {
        Write-Host "[INFO] Tentando o pacote VSIX oficial da Marketplace..." -ForegroundColor Cyan
        Invoke-WebRequest -Uri "https://marketplace.visualstudio.com/_apis/public/gallery/publishers/analysis-services/vsextensions/powerbi-modeling-mcp/latest/vspackage" -OutFile $vsixPath
        if (-not (Test-Path -LiteralPath $vsixPath) -or (Get-Item -LiteralPath $vsixPath).Length -eq 0) {
            throw "A Marketplace não retornou um VSIX válido."
        }
        foreach ($client in $clients) {
            & $client --install-extension $vsixPath --force
            if ($LASTEXITCODE -eq 0) {
                $exe = Find-ModelingMcpExe
                if ($exe -and (Get-Item -LiteralPath $exe).Length -gt 0) { return $exe }
            }
        }
    } finally {
        Remove-Item -LiteralPath $vsixPath -Force -ErrorAction SilentlyContinue
    }
    return $null
}

$exePath = Find-ModelingMcpExe

if ($null -eq $exePath) {
    Write-Host "[AVISO] Executável não encontrado. Tentando instalar '$extensionId' do Marketplace..." -ForegroundColor Yellow
    $exePath = Install-ModelingExtension
}

if ($null -eq $exePath) {
    Write-Host "[ERRO] Executável 'powerbi-modeling-mcp.exe' não encontrado, e a instalação automática falhou (nem 'code' nem 'antigravity' disponíveis no PATH, ou instalação sem sucesso)." -ForegroundColor Red
    Write-Host "Instale manualmente: abra o Antigravity IDE ou VS Code, Ctrl+Shift+X, busque '$extensionId' e instale." -ForegroundColor Yellow
    Write-Host "Marketplace: https://marketplace.visualstudio.com/items?itemName=$extensionId" -ForegroundColor Yellow
    Exit 1
}

Write-Host "[INFO] Executável encontrado em: $exePath" -ForegroundColor Gray

# 2. Definir os args do MCP
#    --skip-confirmation desliga o prompt de confirmação nativo do binário a
#    cada escrita. Sempre incluído: quem já controla aprovação de ação é o
#    agente/harness que chama este MCP (Claude Code, Antigravity, etc. têm
#    seu próprio modo manual/auto-accept) -- um segundo gate dentro do
#    binário é redundante, e é um prompt que nenhum agente automatizado
#    consegue enxergar/responder de qualquer forma.
$mcpArgs = @("--start", "--skip-confirmation")

# 3. Definir a configuração do MCP
# Nota: Dobrar as barras invertidas para o formato JSON no Windows
$escapedExePath = $exePath.Replace("\", "\\")
$mcpConfig = [ordered]@{
    "command" = $exePath
    "args" = $mcpArgs
}

# 4. Lista de arquivos de configuração para atualizar
$configFiles = @()
if ($Client -eq "all") {

# Antigravity IDE
$configFiles += "$env:USERPROFILE\.gemini\config\mcp_config.json"
$configFiles += "$env:USERPROFILE\.gemini\antigravity-ide\mcp_config.json"
$configFiles += "$env:USERPROFILE\.gemini\antigravity\mcp_config.json"

# Claude Code (config na raiz do perfil do usuário)
$configFiles += "$env:USERPROFILE\.claude.json"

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
}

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

function ConvertFrom-JsonSafe {
    # ConvertFrom-Json do PowerShell 5.1 falha em arquivos JSON 100% válidos que
    # tenham duas chaves de objeto iguais exceto por maiúscula/minúscula (ex:
    # dois projetos do Claude Code em "c:/foo" e "C:/foo") -- ele as trata como
    # duplicadas e lança exceção, mesmo sendo chaves distintas por spec JSON
    # (case-sensitive). Fallback pro JavaScriptSerializer (.NET), que já
    # devolve Dictionary/ArrayList -- compatível com o resto do código sem
    # conversão extra.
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

    # Backup incondicional ANTES de qualquer tentativa de escrita -- garante
    # que dá pra recuperar mesmo se algo abaixo der errado de um jeito que a
    # gente não previu.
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
            if ($null -eq $config) {
                $config = @{ "mcpServers" = @{} }
            } elseif (-not $config.ContainsKey("mcpServers")) {
                $config["mcpServers"] = @{}
            }
        }
    }

    # Garantir que mcpServers é um hashtable
    if ($null -eq $config["mcpServers"] -or -not ($config["mcpServers"] -is [System.Collections.IDictionary])) {
        $config["mcpServers"] = @{}
    }

    # Atualizar apenas a nossa chave
    $config["mcpServers"][$serverKey] = $serverConfig

    # Converter de volta para JSON comprimido e formatar lindamente
    $compressedJson = ConvertTo-Json $config -Depth 100 -Compress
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

    if (Test-Path $filePath) {
        Copy-Item -Path $filePath -Destination "$filePath.bak" -Force
    }

    $content = ""
    if (Test-Path $filePath) {
        $content = [System.IO.File]::ReadAllText($filePath)
    }

    $lines = if ($content) { $content -split "`r?`n" } else { @() }
    $escapedKey = [regex]::Escape($serverKey)
    $mainSectionHeaderPattern = "^\[mcp_servers\.$escapedKey\]$"
    $subsectionHeaderPattern = "^\[mcp_servers\.$escapedKey\..+\]$"
    $newLines = New-Object System.Collections.Generic.List[string]
    $skippingMainSectionBody = $false
    $mainSectionWritten = $false
    $argsToml = ($argsList | ForEach-Object { "'$_'" }) -join ", "
    foreach ($line in $lines) {
        if ($line -match "^\[") {
            if ($line -match $mainSectionHeaderPattern) {
                if (-not $mainSectionWritten) {
                    [void]$newLines.Add("[mcp_servers.$serverKey]")
                    [void]$newLines.Add("command = '$command'")
                    [void]$newLines.Add("args = [$argsToml]")
                    $mainSectionWritten = $true
                }
                $skippingMainSectionBody = $true
                continue
            }

            if ($skippingMainSectionBody) {
                $skippingMainSectionBody = $false
            }

            # A TOML parent table must appear before a child table. If an old
            # config only has a child section, insert the server section here
            # rather than appending it after the child.
            if (-not $mainSectionWritten -and $line -match $subsectionHeaderPattern) {
                [void]$newLines.Add("[mcp_servers.$serverKey]")
                [void]$newLines.Add("command = '$command'")
                [void]$newLines.Add("args = [$argsToml]")
                [void]$newLines.Add("")
                $mainSectionWritten = $true
            }
        }
        if (-not $skippingMainSectionBody) {
            [void]$newLines.Add($line)
        }
    }

    if (-not $mainSectionWritten) {
        while ($newLines.Count -gt 0 -and $newLines[$newLines.Count - 1].Trim() -eq "") {
            $newLines.RemoveAt($newLines.Count - 1)
        }
        if ($newLines.Count -gt 0) { [void]$newLines.Add("") }
        [void]$newLines.Add("[mcp_servers.$serverKey]")
        [void]$newLines.Add("command = '$command'")
        [void]$newLines.Add("args = [$argsToml]")
    }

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
