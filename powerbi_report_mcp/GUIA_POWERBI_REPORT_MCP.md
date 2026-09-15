---
name: powerbi-report-mcp-setup-guide
description: Guia de instalação e configuração do Power BI Report MCP (formato PBIR) para humanos e agentes de IA.
---

# Power BI Report MCP - Guia de Configuração

Este guia orienta na instalação e configuração do **Power BI Report MCP Server** em seu ambiente de desenvolvimento. Este MCP fornece ferramentas robustas para manipulação direta de relatórios Power BI no formato moderno **PBIR** (Enhanced Report Format).

---

## 💡 Por que usar o Power BI Report MCP?

Diferente do `pbix-editor` tradicional (que edita arquivos binários `.pbix` compactados e armazena os metadados como strings JSON escapadas), o **powerbi-report-mcp** aproveita o novo formato nativo de relatórios da Microsoft (**PBIR**):

> [!NOTE]
> No formato PBIR, cada página e cada elemento visual do relatório é salvo individualmente como um arquivo `visual.json` estruturado. Isso elimina erros de corrupção de layout e facilita a criação de relatórios dinâmicos do zero por agentes de IA.

---

## 📋 Pré-requisitos do Sistema

Antes de iniciar o setup, certifique-se de que a máquina atende aos seguintes requisitos:

| Recurso | Requisito | Propósito |
| :--- | :--- | :--- |
| **Node.js** | Versão `>= 18` | Execução do servidor MCP |
| **npm** | Instalado com o Node | Instalação de dependências |
| **Git** | Instalado no `PATH` | Clonagem do repositório oficial |
| **Power BI Desktop** | Feature Preview Ativa | Suporte ao formato de relatório avançado (PBIR) |
| **Tipo de Arquivo** | Salvo como `.pbip` | O projeto precisa estar no formato de pasta estruturada |

> [!WARNING]
> **Configuração obrigatória no Power BI Desktop:**
> Vá em `Arquivo` ➔ `Opções e Configurações` ➔ `Opções` ➔ `Recursos de Pré-visualização` ➔ Marque **"Enhanced Report Format (PBIR)"**. Ao salvar o relatório, escolha o tipo **Power BI Project (.pbip)**.

---

## 🚀 Como Instalar

Escolha a modalidade de instalação abaixo conforme o executor (Humano ou Agente de IA):

### 👤 Opção 1: Setup para Humanos

1. Abra a pasta deste kit (`powerbi_report_mcp`).
2. Dê um duplo clique no arquivo `configurar.bat` (na raiz do kit `powerbi_report_mcp/`).
3. O script do PowerShell será disparado e executará as seguintes tarefas automaticamente:
   * Detectar a pasta do MCP (preferindo a pasta local `powerbi-report-mcp` já inclusa no kit para funcionamento offline/self-contained, ou na pasta vizinha `..\powerbi-report-mcp`).
   * Caso não encontre nenhuma das pastas, tentará clonar automaticamente via Git.
   * Instalar exatamente o lockfile (`npm ci --ignore-scripts`) e realizar a compilação (`npm run build`).
   * Configurar o servidor MCP nos arquivos de configuração de todos os seus clientes/IDEs instalados.
4. Reinicie seu IDE após a conclusão.


---

### 🤖 Opção 2: Setup Automatizado por Agente de IA

Se você for um agente de IA configurando um novo ambiente de desenvolvimento, siga estes passos sequenciais no PowerShell:

#### Passo 2.1: Instalar Pré-requisitos (via `winget`)
Caso detecte a ausência de Node.js ou Git na máquina:
```powershell
# Instalar o Node.js LTS
winget install --id OpenJS.NodeJS --source winget --exact --accept-package-agreements --accept-source-agreements

# Instalar o Git
winget install --id Git.Git --source winget --exact --accept-package-agreements --accept-source-agreements

# Dica: Pode ser necessário reabrir o terminal ou recarregar as variáveis de ambiente após as instalações
```

#### Passo 2.2: Executar o Script de Automação
```powershell
powershell -ExecutionPolicy Bypass -File .\configurar_powerbi_report_mcp.ps1
```

---

## ⚙️ Detalhes e Configuração Manual

Se preferir realizar a compilação e o registro do MCP de forma manual:

1. **Compilar o projeto**:
   ```bash
   cd <repo>/powerbi_report_mcp/powerbi-report-mcp
   npm ci --ignore-scripts
   npm run build
   ```

2. **Inserir a configuração do MCP**:
   Adicione o seguinte bloco JSON nas configurações do seu IDE/Cliente MCP de escolha (substitua `<repo>` pelo caminho absoluto onde você clonou este repositório de setups):
   ```json
   "powerbi-report": {
     "command": "node",
     "args": [
       "<repo>\\powerbi_report_mcp\\powerbi-report-mcp\\dist\\index.js"
     ]
   }
   ```

### 📂 Onde ficam os arquivos de configuração no Windows?

| Cliente MCP / IDE | Caminho do Arquivo |
| :--- | :--- |
| **Antigravity IDE** | `%USERPROFILE%\.gemini\antigravity-ide\mcp_config.json` |
| **Claude Desktop** | `%APPDATA%\Claude\claude_desktop_config.json` |
| **Claude Code / Extensão Oficial (VSC)** | `%USERPROFILE%\.claude.json` |
| **Cline (VS Code)** | `%APPDATA%\Code\User\globalStorage\saoudrizwan.claude-dev\settings\cline_mcp_settings.json` |
| **Roo Code (VS Code)** | `%APPDATA%\Code\User\globalStorage\roodev.saoudrizwan.claude-dev\settings\cline_mcp_settings.json` |
| **Codex (VS Code / Desktop)** | `%USERPROFILE%\.codex\config.toml` — TOML, seção `[mcp_servers.powerbi-report]` |

---

## 🛠️ Solução de Problemas

* **Erro: Node.js não reconhecido**
  * Certifique-se de reinstalar o Node.js usando o instalador oficial ou reinicie o terminal para atualizar o `PATH`.
* **Erro: Falha no `npm run build`**
  * Verifique se as dependências foram instaladas corretamente executando `npm ci --ignore-scripts`. Caso o erro persista, certifique-se de que o compilador do TypeScript está acessível (`npx tsc --version`).
* **Ferramentas não aparecem no IDE**
  * Verifique se o arquivo `<repo>\powerbi_report_mcp\powerbi-report-mcp\dist\index.js` foi criado pelo build (substitua `<repo>` pelo caminho absoluto do clone deste repositório).
  * Certifique-se de que o caminho configurado no campo `args` da configuração do MCP é um caminho absoluto válido.
