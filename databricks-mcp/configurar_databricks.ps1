# Script de Configuração - Databricks MCP (delega pro instalador oficial)
# Este script clona/atualiza o AI Dev Kit oficial (databricks-solutions/ai-dev-kit),
# corrige um bug de encoding do instalador no Windows PowerShell 5.1, e roda o
# mcp_install.ps1 oficial em escopo por-projeto — ele builda o venv e registra o
# servidor 'databricks' em Claude Code, Cursor, Copilot, Codex, Gemini CLI,
# OpenCode e Kiro de uma vez.
#
# Antigravity e Windsurf ficam de fora do -Tools: só suportam config GLOBAL
# (não por-projeto), o que quebraria o isolamento de perfil entre projetos
# diferentes. O mesmo vale pra Claude Desktop / Cline / Roo Code, que não têm
# noção de ".mcp.json do projeto atual" — por isso não são tocados aqui.
#
# Quem roda isso é o agente de IA na maioria das vezes (chamando o .ps1
# direto, sem humano no teclado) -- por isso -DatabricksProfile existe como
# atalho sem pergunta, e a pergunta interativa só dispara se detectar console
# de verdade.

param(
    [string]$DatabricksProfile = ""
)

$ErrorActionPreference = "Stop"

function Test-Interactive {
    try {
        $host.UI.RawUI.KeyAvailable | Out-Null
        return $true
    } catch {
        return $false
    }
}

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "Configurando Databricks MCP (via instalador oficial)..." -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# 1. Obter o perfil do Databricks do usuário
$defaultProfile = "DEFAULT"
if ($DatabricksProfile) {
    $profileName = $DatabricksProfile
} elseif (Test-Interactive) {
    Write-Host "Para configurar o Databricks MCP, precisamos saber qual perfil do Databricks CLI usar." -ForegroundColor Gray
    $profileName = Read-Host "Digite o perfil do Databricks (Pressione Enter para usar '$defaultProfile')"
    if ([string]::IsNullOrWhiteSpace($profileName)) {
        $profileName = $defaultProfile
    }
} else {
    $profileName = $defaultProfile
    Write-Host "[INFO] Rodando sem console interativo: usando perfil '$defaultProfile'. Passe -DatabricksProfile <nome> pra especificar outro." -ForegroundColor Gray
}

# 2. Clonar (ou atualizar, se estiver incompleto) o AI Dev Kit oficial
$repoRoot = "$env:USERPROFILE\.ai-dev-kit\repo"
$mcpInstallScript = Join-Path $repoRoot "databricks-mcp-server\mcp_install.ps1"
$setupScript = Join-Path $repoRoot "databricks-mcp-server\setup.ps1"

if (-not (Test-Path $repoRoot)) {
    Write-Host "[INFO] Clonando AI Dev Kit em $repoRoot..." -ForegroundColor Cyan
    git clone https://github.com/databricks-solutions/ai-dev-kit.git $repoRoot
} elseif (-not (Test-Path $mcpInstallScript)) {
    Write-Host "[AVISO] Clone existente em $repoRoot está desatualizado (falta mcp_install.ps1). Atualizando..." -ForegroundColor Yellow
    Push-Location $repoRoot
    git pull origin main
    Pop-Location
} else {
    Write-Host "[INFO] AI Dev Kit já clonado em $repoRoot." -ForegroundColor Gray
}

if (-not (Test-Path $mcpInstallScript)) {
    Write-Host "[ERRO] mcp_install.ps1 não encontrado em $mcpInstallScript mesmo após clone/update." -ForegroundColor Red
    Exit 1
}

# 3. Corrigir bug de encoding: o instalador oficial é UTF-8 sem BOM e usa
#    caracteres não-ASCII (emdash, checkmark). O parser do Windows PowerShell 5.1
#    (-File) lê arquivos sem BOM usando o codepage ANSI do sistema, corrompendo
#    esses bytes e quebrando o parser em cascata (erro "'<' reservado para uso
#    futuro" em torno da linha 915). Adicionar BOM UTF-8 resolve, sem alterar o
#    conteúdo do script.
function Add-Utf8BomIfMissing {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return }
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        return  # BOM já presente
    }
    $bom = [byte[]](0xEF, 0xBB, 0xBF)
    [System.IO.File]::WriteAllBytes($Path, $bom + $bytes)
}

Add-Utf8BomIfMissing -Path $mcpInstallScript
Add-Utf8BomIfMissing -Path $setupScript

# 4. Rodar o instalador oficial em escopo por-projeto, 100% não-interativo.
#    DEVKIT_SCOPE=project marca o escopo como explícito (pula o prompt de
#    seleção); -Tools evita o seletor de ferramentas; -Silent evita a
#    confirmação final. Erros (Write-Die) sempre aparecem, mesmo com -Silent.
$projectRoot = Split-Path (Split-Path $MyInvocation.MyCommand.Path -Parent) -Parent
Write-Host "[INFO] Registrando MCP no projeto: $projectRoot" -ForegroundColor Gray

$env:DEVKIT_SCOPE = "project"
Push-Location $projectRoot
try {
    & $mcpInstallScript -Profile $profileName -Tools "claude,codex,cursor,copilot,gemini,opencode,kiro" -Silent
    $exitCode = $LASTEXITCODE
} finally {
    Pop-Location
}

if ($exitCode -ne 0) {
    Write-Host "[ERRO] mcp_install.ps1 terminou com código $exitCode." -ForegroundColor Red
    Exit 1
}

Write-Host "[OK] Databricks MCP registrado (perfil '$profileName') para: Claude Code, Cursor, Copilot, Codex, Gemini CLI, OpenCode, Kiro." -ForegroundColor Green
Write-Host "[INFO] Antigravity, Windsurf, Claude Desktop, Cline e Roo Code não têm escopo por-projeto — não foram tocados. Configure manualmente se precisar (perfil vai valer globalmente para todos os projetos nesses clientes)." -ForegroundColor Gray
Write-Host "[INFO] Lembre-se de commitar o(s) arquivo(s) de config gerado(s) (.mcp.json, .cursor/mcp.json, .vscode/mcp.json, .codex/config.toml, .gemini/settings.json, opencode.json, .kiro/settings/mcp.json)." -ForegroundColor Gray
