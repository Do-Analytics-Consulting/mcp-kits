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
2. **Node.js 18+** (o kit usa o pacote oficial NPM quando não encontra um executável Windows válido).

---

## 🚀 Passo a Passo (Humano)

### Passo 1: Verificar Node.js
O caminho governado e independente de IDE usa o pacote oficial
`@microsoft/powerbi-modeling-mcp` por `npx`. A extensão do VS Code é opcional:
o instalador a reutiliza apenas se já encontrar um executável Windows válido.

---

### Passo 2: Executar o Script de Automação
1. Vá até a pasta deste kit (`powerbi_modeling_mcp`).
2. **Dê um duplo clique no arquivo `configurar.bat`.**
3. O script PowerShell reutiliza um executável Windows já existente; caso contrário, prepara o pacote oficial NPM via `npx` e só então adiciona a configuração `"powerbi-modeling-mcp"` nos seus arquivos de configuração globais.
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

### 1. Preparação do pacote oficial
O `configurar_powerbi_modeling.ps1` usa `npx -y @microsoft/powerbi-modeling-mcp@0.5.0-beta.13 --start` quando não encontra um executável Windows existente. Não instale o VSIX manualmente: a versão `latest` da Marketplace pode não disponibilizar artefato Windows.

### 2. Instalação Automática via PowerShell
```powershell
powershell -ExecutionPolicy Bypass -File .\configurar_powerbi_modeling.ps1
```
*(Certifique-se de executar o comando dentro da pasta `powerbi_modeling_mcp`. O script valida o pacote NPM antes de registrar o MCP.)*

### 3. Configuração Manual
Caso prefira configurar manualmente ou precise corrigir os caminhos no arquivo JSON de configurações MCP:

1. **Atualizar Arquivos de Configuração MCP**:
   Adicione o seguinte objeto no bloco `"mcpServers"` de suas configurações globais:
   ```json
   "powerbi-modeling-mcp": {
     "command": "npx",
     "args": [
       "-y",
       "@microsoft/powerbi-modeling-mcp@0.5.0-beta.13",
       "--start",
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
- **Política de confirmação de escrita**
  - O kit não adiciona `--skipconfirmation`. A confirmação efetiva segue o comportamento da versão oficial fixada do MCP; mantenha a aprovação de escrita no agente/harness governado.
