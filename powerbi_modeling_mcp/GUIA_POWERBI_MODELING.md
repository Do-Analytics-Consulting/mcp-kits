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

### Passo 1: Instalar o VSIX da Extensão no seu IDE
Como o MCP de modelagem utiliza um binário nativo compilado, é necessário instalar a extensão correspondente no seu IDE para obter o executável:

#### No Antigravity IDE:
1. Abra o Antigravity IDE.
2. Pressione `Ctrl + Shift + X` para abrir o painel de Extensões.
3. Clique nos três pontos (`...`) no canto superior direito do painel de Extensões.
4. Escolha **"Install from VSIX..."** (Instalar a partir de VSIX).
5. Selecione o arquivo `analysis-services.powerbi-modeling-mcp-0.1.9@win32-x64.vsix` que está na raiz desta pasta de download.
6. Aguarde a confirmação de instalação.

#### No VS Code:
1. Abra o VS Code.
2. Pressione `Ctrl + Shift + X`.
3. Clique nos três pontos (`...`) no topo do painel.
4. Clique em **"Install from VSIX..."**.
5. Selecione o arquivo VSIX.

---

### Passo 2: Executar o Script de Automação
1. Vá até a pasta deste kit (`powerbi_modeling_mcp`).
2. **Dê um duplo clique no arquivo `configurar.bat`.**
3. O script PowerShell será iniciado automaticamente em segundo plano para localizar onde a extensão foi instalada e adicionar a configuração `"powerbi-modeling-mcp"` nos seus arquivos de configuração globais de forma 100% segura (sem apagar outras configurações existentes).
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

### 1. Instalação do VSIX via Linha de Comando (Caso não esteja instalado)
Se o VSIX ainda não estiver instalado no editor, você pode instalá-lo diretamente pelo terminal executando:
* **No VS Code**:
  ```bash
  code --install-extension analysis-services.powerbi-modeling-mcp-0.1.9@win32-x64.vsix
  ```
* **No Antigravity IDE** (se disponível no PATH):
  ```bash
  antigravity --install-extension analysis-services.powerbi-modeling-mcp-0.1.9@win32-x64.vsix
  ```
*(Certifique-se de estar na pasta `powerbi_modeling_mcp` ao executar os comandos)*

### 2. Instalação Automática via PowerShell
Caso a extensão VSIX já tenha sido instalada em algum dos IDEs suportados (Antigravity IDE ou VS Code), você pode rodar a configuração automática executando:
```powershell
powershell -ExecutionPolicy Bypass -File .\configurar_powerbi_modeling.ps1
```
*(Certifique-se de executar o comando dentro da pasta `powerbi_modeling_mcp`)*

### 3. Configuração Manual
Caso prefira configurar manualmente ou precise corrigir os caminhos no arquivo JSON de configurações MCP:

1. **Localizar o Executável**:
   O binário `powerbi-modeling-mcp.exe` geralmente é instalado nos seguintes locais dependendo do seu IDE:
   - **Antigravity IDE**: `%USERPROFILE%\.antigravity-ide\extensions\analysis-services.powerbi-modeling-mcp-0.1.9\server\powerbi-modeling-mcp.exe`
   - **VS Code**: `%USERPROFILE%\.vscode\extensions\analysis-services.powerbi-modeling-mcp-0.1.9\server\powerbi-modeling-mcp.exe`

2. **Atualizar Arquivos de Configuração MCP**:
   Adicione o seguinte objeto no bloco `"mcpServers"` de suas configurações globais (certifique-se de substituir `<CAMINHO_ATÉ_O_EXE>` pelo caminho completo e absoluto com barras normais `/` ou barras duplas `\\` no Windows):
   ```json
   "powerbi-modeling-mcp": {
     "command": "<CAMINHO_ATÉ_O_EXE>",
     "args": [
       "--start"
     ]
   }
   ```
   > [!NOTE]
   > Adicione `"--skip-confirmation"` no `args` só se quiser que o agente escreva no modelo sem prompt de confirmação a cada mudança. O `configurar_powerbi_modeling.ps1` pergunta isso interativamente (padrão: mantém a confirmação).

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
  - Se você respondeu "sim" à pergunta "Pular confirmação de escrita?" durante o `configurar.bat`, o script adiciona `--skip-confirmation` no `args`. Se respondeu "não" (ou pressionou Enter), o binário vai pedir aprovação pop-up a cada comando — comportamento esperado. Re-rode o `configurar.bat` pra trocar de escolha a qualquer momento.
