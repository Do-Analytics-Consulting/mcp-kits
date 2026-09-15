---
name: powerbi-modeling-setup-guide
description: Guia de automação e instruções para o agente CLI configurar o MCP powerbi-modeling-mcp no sistema.
---

# Guia de Instalação - Power BI Modeling MCP

Este kit configura o **Power BI Modeling MCP** (27 tools de modelagem, dax e tabelas) de forma automatizada no seu IDE preferido (Antigravity IDE, Claude Desktop ou VS Code).

> [!NOTE]
> **Suporte a Agentes CLI**: Por ser uma configuração global, o setup funcionará tanto nas IDEs gráficas quanto em agentes que rodam via linha de comando (CLI) — como o **Claude Code** (iniciado com o comando `claude`) —, já que estes agentes também leem o arquivo de configurações de MCP globais.

---

## 📋 Pré-requisitos
Antes de começar, certifique-se de ter:
1. **Power BI Desktop** instalado.
2. **Antigravity IDE** ou **VS Code** instalado.

---

## 🚀 Passo a Passo (Humano)

### Passo 1: Instalar a Extensão no seu IDE
O MCP de modelagem usa um binário nativo compilado, distribuído como extensão no **VS Code Marketplace** (publisher `analysis-services`, id `powerbi-modeling-mcp`). O instalador tenta primeiro a Marketplace por ID; se a CLI não materializar a extensão, usa o VSIX oficial da mesma Marketplace. Não use executável avulso.

#### No Antigravity IDE ou VS Code:
1. Abra o IDE.
2. Pressione `Ctrl + Shift + X` para abrir o painel de Extensões.
3. Busque **"Power BI Modeling MCP Server"** (ou `analysis-services.powerbi-modeling-mcp`).
4. Clique em **Install**.

---

### Passo 2: Executar o Script de Automação
1. Vá até a pasta deste kit (`powerbi_modeling_mcp`).
2. **Dê um duplo clique no arquivo `configurar.bat`.**
3. O script PowerShell procura a extensão já instalada; se não achar, instala sozinho via Marketplace (com fallback VSIX oficial), valida o `powerbi-modeling-mcp.exe` e só então adiciona a configuração `"powerbi-modeling-mcp"` nos seus arquivos de configuração globais.
4. Pressione qualquer tecla para fechar a janela ao ver a mensagem de sucesso.

---

### Passo 3: Reiniciar e Testar a Conexão
1. **Abra o Power BI Desktop** e carregue um modelo de dados (arquivo `.pbix` ou `.pbip`). *O MCP só consegue se conectar se houver uma instância do Power BI aberta com dados carregados.*
2. Feche o seu IDE (Antigravity / VS Code / Claude Desktop) completamente e abra novamente para recarregar as configurações de MCP.
3. Envie a mensagem de teste abaixo no chat do Agente de IA:
   > **Prompt de teste:**
   > `Connect to the Power BI model that is currently open and list all available tables and columns`
4. Se o Agente responder listando as tabelas do seu modelo sem gerar códigos de Python/Node.js adicionais, o setup foi concluído com **100% de sucesso!**

---

## 🤖 Guia de Configuração para o Agente CLI (Machine/CLI Agent Guide)

Se você é o **Agente CLI da máquina** (ex: Claude Code, Antigravity CLI, etc.), siga estas instruções para automatizar a configuração do Power BI Modeling MCP:

### 1. Instalação da Extensão via Linha de Comando (Caso não esteja instalada)
Instala direto do Marketplace, por ID. O script usa automaticamente o VSIX oficial como fallback se a extensão não aparecer no disco:
* **No VS Code**:
  ```bash
  code --install-extension analysis-services.powerbi-modeling-mcp
  ```
* **No Antigravity IDE** (se disponível no PATH):
  ```bash
  antigravity --install-extension analysis-services.powerbi-modeling-mcp
  ```
O `configurar_powerbi_modeling.ps1` já faz isso sozinho se não achar a extensão — normalmente não precisa rodar esse passo à parte.

### 2. Instalação Automática via PowerShell
```powershell
powershell -ExecutionPolicy Bypass -File .\configurar_powerbi_modeling.ps1
```
*(Certifique-se de executar o comando dentro da pasta `powerbi_modeling_mcp`. Procura a extensão instalada, instala sozinho se faltar, e escolhe a versão mais nova se houver mais de uma lado a lado.)*

### 3. Configuração Manual
Caso prefira configurar manualmente ou precise corrigir os caminhos no arquivo JSON de configurações MCP:

1. **Localizar o Executável**:
   O binário `powerbi-modeling-mcp.exe` geralmente é instalado nos seguintes locais dependendo do seu IDE (o `<versão>` varia — a extensão atualiza com frequência, e mais de uma versão pode coexistir lado a lado):
   - **Antigravity IDE**: `%USERPROFILE%\.antigravity-ide\extensions\analysis-services.powerbi-modeling-mcp-<versão>\server\powerbi-modeling-mcp.exe`
   - **VS Code**: `%USERPROFILE%\.vscode\extensions\analysis-services.powerbi-modeling-mcp-<versão>\server\powerbi-modeling-mcp.exe`

2. **Atualizar Arquivos de Configuração MCP**:
   Adicione o seguinte objeto no bloco `"mcpServers"` de suas configurações globais (certifique-se de substituir `<CAMINHO_ATÉ_O_EXE>` pelo caminho completo e absoluto com barras normais `/` ou barras duplas `\\` no Windows):
   ```json
   "powerbi-modeling-mcp": {
     "command": "<CAMINHO_ATÉ_O_EXE>",
     "args": [
       "--start",
       "--skip-confirmation"
     ]
   }
   ```

### 4. Caminhos de Arquivos de Configuração do MCP no Windows
* **Antigravity IDE**: `%USERPROFILE%\.gemini\antigravity-ide\mcp_config.json`
* **Claude Desktop**: `%APPDATA%\Claude\claude_desktop_config.json`
* **VS Code (Cline / Roo Code)**: `%APPDATA%\Code\User\globalStorage\saoudrizwan.claude-dev\settings\cline_mcp_settings.json`
* **Codex (VS Code / Desktop)**: `%USERPROFILE%\.codex\config.toml` — formato **TOML**, não JSON. Seção `[mcp_servers.powerbi-modeling-mcp]` com `command`/`args`. O script já grava lá automaticamente se a pasta `.codex` existir.

---

## 🛠️ Solução de Problemas Comuns

- **Erro: 0/100 tools no Manage MCPs**
  - Certifique-se de que o Power BI Desktop está aberto e rodando em segundo plano com um arquivo carregado.
  - Verifique se você fechou e abriu o IDE completamente (apenas dar "Reload Window" não recarrega o arquivo de configuração de MCP global).
- **Escrita cancelada sem confirmação**
  - Verifique se o JSON/TOML de configuração contém o argumento `--skip-confirmation`. O `configurar_powerbi_modeling.ps1` inclui automaticamente.
