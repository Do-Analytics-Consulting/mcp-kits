# mcp-kits

Kits de instalação para MCPs (Model Context Protocol) do ecossistema **Power BI** e **Databricks**. Cada kit é self-contained: roda o `configurar.bat` (ou o `.ps1` equivalente) e o MCP fica registrado nos clientes MCP compatíveis instalados na máquina (Antigravity IDE, Claude Desktop, Claude Code, Cline, Roo Code, **Codex** — VS Code ou Desktop).

> [!NOTE]
> Suporte a **Codex** (`~/.codex/config.toml`, formato TOML) vale para os 2 kits **globais** (`powerbi_modeling_mcp`, `powerbi_report_mcp`). `databricks-mcp` é por-projeto (perfil Databricks varia por projeto) e a config do Codex é global única — por isso não é escrita automaticamente lá, ver nota no `GUIA_DATABRICKS.md`.

> [!NOTE]
> **Modos de invocação**: `configurar.bat` é conveniência de duplo-clique para humanos — só chama `powershell -File configurar_*.ps1`. **Agentes de IA devem invocar o `.ps1` diretamente**, sem precisar do `.bat`.

## Kits disponíveis

| Pasta | O que configura | Escopo | Pré-requisitos |
|---|---|---|---|
| [`databricks-mcp/`](./databricks-mcp/) | MCP do Databricks (Python venv, via AI Dev Kit) | **Por projeto** — grava `.mcp.json` na raiz do repo | `uv`, Databricks CLI, [AI Dev Kit](https://github.com/databricks-solutions/ai-dev-kit) instalado (`~/.ai-dev-kit`), perfil autenticado |
| [`powerbi_modeling_mcp/`](./powerbi_modeling_mcp/) | MCP de modelagem (DAX, tabelas, relacionamentos) | **Global** — config do IDE | Power BI Desktop, IDE (Antigravity/VS Code) — extensão instala sozinha do Marketplace se faltar |
| [`powerbi_report_mcp/`](./powerbi_report_mcp/) | MCP de relatórios PBIR (`visual.json`, páginas, temas) | **Global** | Node.js ≥18, npm, Git, Power BI Desktop com preview PBIR ativo |
| [`fabric_local_mcp/`](./fabric_local_mcp/) | MCP local do Fabric (documentação, OneLake e criação de itens) | **Global** | Node.js ≥20, conta Entra com acesso ao Fabric |
| [`fabric_core_mcp/`](./fabric_core_mcp/) | MCP remoto Core do Fabric (workspaces, itens, permissões e pastas) | **Global** | Conta Entra com acesso ao Fabric; cliente com HTTP/OAuth |

## Como usar cada kit

Cada pasta contém:
- **`GUIA_*.md`** — passo a passo para humano e instruções para agente CLI.
- **`configurar.bat`** — wrapper duplo-clique.
- **`configurar_*.ps1`** — script de automação, idempotente (preserva `mcpServers` já existentes nos arquivos de config).

Leia o `GUIA_*.md` do kit antes de rodar — cada um tem pré-requisitos e prompt de teste pós-setup específicos.

## Onde ficam os arquivos de configuração no Windows

| Cliente MCP / IDE | Caminho |
| :--- | :--- |
| Antigravity IDE | `%USERPROFILE%\.gemini\antigravity-ide\mcp_config.json` |
| Antigravity legacy | `%USERPROFILE%\.gemini\config\mcp_config.json` |
| Claude Desktop (instalador padrão) | `%APPDATA%\Claude\claude_desktop_config.json` |
| Claude Desktop (Microsoft Store) | `%LOCALAPPDATA%\Packages\Claude_*\LocalCache\Roaming\Claude\claude_desktop_config.json` |
| Claude Code | `%USERPROFILE%\.claude.json` |
| Cline (VS Code) | `%APPDATA%\Code\User\globalStorage\saoudrizwan.claude-dev\settings\cline_mcp_settings.json` |
| Roo Code (VS Code) | `%APPDATA%\Code\User\globalStorage\roodev.saoudrizwan.claude-dev\settings\cline_mcp_settings.json` |
| Codex (VS Code / Desktop) | `%USERPROFILE%\.codex\config.toml` (TOML, seção `[mcp_servers.<nome>]`) |

## Licença

Uso interno. Cada MCP tem sua própria licença upstream:
- `powerbi-modeling-mcp` — Microsoft (MIT).
- `powerbi-report-mcp` — ver repo oficial (`jonathan-pap/powerbi-report-mcp`).
- `databricks-mcp-server` — ver [databricks-solutions/ai-dev-kit](https://github.com/databricks-solutions/ai-dev-kit).
- `fabric-mcp` e `Fabric Core MCP Server` — Microsoft.
