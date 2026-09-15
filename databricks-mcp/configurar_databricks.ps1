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
    [string]$DatabricksProfile = "",
    [ValidateSet("codex", "all")]
    [string]$Client = "codex"
)

$ErrorActionPreference = "Stop"
$AiDevKitUrl = "https://github.com/databricks-solutions/ai-dev-kit.git"
$AiDevKitTag = "v0.2.0"
$AiDevKitCommit = "2d83988712cb87a782e136c0abe3df421156af2c"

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

# 2. Obter a revisão revisada do AI Dev Kit oficial. Nunca usar main/pull:
#    uma mudança upstream deve entrar por PR com novo tag e SHA revisados.
$repoRoot = "$env:USERPROFILE\.ai-dev-kit\repo"
$mcpInstallScript = Join-Path $repoRoot "databricks-mcp-server\mcp_install.ps1"
$setupScript = Join-Path $repoRoot "databricks-mcp-server\setup.ps1"

if (-not (Test-Path $repoRoot)) {
    Write-Host "[INFO] Clonando AI Dev Kit em $repoRoot..." -ForegroundColor Cyan
    git clone --depth 1 --branch $AiDevKitTag --single-branch $AiDevKitUrl $repoRoot
    if ($LASTEXITCODE -ne 0) { throw "Falha ao obter o AI Dev Kit em $AiDevKitTag. Verifique o upstream; nenhuma ref alternativa será usada." }
} elseif (-not (Test-Path (Join-Path $repoRoot ".git"))) {
    throw "O caminho $repoRoot existe mas não é um clone Git do AI Dev Kit. Resolva-o manualmente antes de executar este instalador."
} else {
    Push-Location $repoRoot
    try {
        $dirty = git status --porcelain
        if ($dirty) { throw "O clone do AI Dev Kit em $repoRoot tem alterações locais. Preserve-as e atualize manualmente antes de executar este instalador." }
        git fetch --depth 1 origin "refs/tags/$AiDevKitTag"
        if ($LASTEXITCODE -ne 0) { throw "Não foi possível buscar a ref fixa $AiDevKitTag no upstream." }
        git checkout --detach $AiDevKitCommit
        if ($LASTEXITCODE -ne 0) { throw "Não foi possível selecionar o commit fixo $AiDevKitCommit." }
    } finally {
        Pop-Location
    }
}

Push-Location $repoRoot
try {
    $resolvedCommit = (git rev-parse HEAD).Trim()
} finally {
    Pop-Location
}
if ($resolvedCommit -ne $AiDevKitCommit) {
    throw "O AI Dev Kit não está no commit esperado $AiDevKitCommit (encontrado: $resolvedCommit). Abortando sem usar main."
}
if (-not (Test-Path $mcpInstallScript) -or -not (Test-Path $setupScript)) {
    throw "A ref fixa $AiDevKitTag não contém os scripts MCP esperados. Reporte o bloqueio upstream; não será usada outra ref."
}

# 3. Rodar o instalador oficial em escopo por-projeto, 100% não-interativo.
#    DEVKIT_SCOPE=project marca o escopo como explícito (pula o prompt de
#    seleção); -Tools evita o seletor de ferramentas; -Silent evita a
#    confirmação final. Erros (Write-Die) sempre aparecem, mesmo com -Silent.
$projectRoot = Split-Path (Split-Path $MyInvocation.MyCommand.Path -Parent) -Parent
Write-Host "[INFO] Registrando MCP no projeto: $projectRoot" -ForegroundColor Gray

$env:DEVKIT_SCOPE = "project"
Push-Location $projectRoot
try {
    $tools = if ($Client -eq "all") { "claude,codex,cursor,copilot,gemini,opencode,kiro" } else { "codex" }
    & $mcpInstallScript -Profile_ $profileName -Tools $tools -Silent
    $exitCode = $LASTEXITCODE
} finally {
    Pop-Location
}

if ($exitCode -ne 0) {
    Write-Host "[ERRO] mcp_install.ps1 terminou com código $exitCode." -ForegroundColor Red
    Exit 1
}

Write-Host "[OK] Databricks MCP registrado (perfil '$profileName') para: $tools." -ForegroundColor Green
Write-Host "[INFO] Antigravity, Windsurf, Claude Desktop, Cline e Roo Code não têm escopo por-projeto — não foram tocados. Configure manualmente se precisar (perfil vai valer globalmente para todos os projetos nesses clientes)." -ForegroundColor Gray
Write-Host "[INFO] Lembre-se de commitar o(s) arquivo(s) de config gerado(s) (.mcp.json, .cursor/mcp.json, .vscode/mcp.json, .codex/config.toml, .gemini/settings.json, opencode.json, .kiro/settings/mcp.json)." -ForegroundColor Gray
