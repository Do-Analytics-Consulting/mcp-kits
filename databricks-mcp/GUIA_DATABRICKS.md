---
name: databricks-setup-guide
description: Guia de automação e instruções para o agente CLI configurar o MCP Databricks no sistema ou no escopo de um projeto local.
---

# Guia de Instalação - Databricks MCP

Este guia é um **resumo prático** do documento oficial (**Guia_Passo_a_Passo_BR_v202605_DATABRICKS.pdf** e [Vídeo Tutorial](https://www.youtube.com/watch?v=aXQSR-sgNXs)). Para facilitar o uso em novas máquinas, o fluxo foi dividido em dois cenários claros: 

- **Cenário A (Mais Comum)**: Configurar uma máquina para trabalhar em um **projeto que já existe** (que você acabou de clonar do Git).
- **Cenário B**: Configurar um **novo projeto do zero** na máquina.

---

## 📋 Pré-requisitos de Máquina (Comum a ambos os cenários)
Abra o PowerShell e instale as ferramentas base da máquina:
1. **Instalar o `uv`** (Gerenciador de pacotes Python):
   ```powershell
   powershell -c "irm https://astral.sh/uv/install.ps1 | iex"
   ```
2. **Instalar o `Databricks CLI`**:
   ```powershell
   winget install Databricks.DatabricksCLI
   ```
   *(Feche o terminal e abra um novo após a instalação para validar os comandos).*

---

## Cenário A: Configurar em um Projeto Existente (Clonado)
Use este passo a passo se o seu time já iniciou o projeto e você está configurando sua máquina para trabalhar nele.

### Passo 1: Clonar o Repositório do seu Projeto
Como o criador do projeto já commitou as regras de IA e a estrutura básica do MCP no Git, comece clonando o repositório do seu projeto:
```bash
git clone <URL_DO_REPOSITORIO_DO_SEU_PROJETO>
cd <nome-do-repositorio>
```

### Passo 2: Autenticar no Databricks (Via Navegador)
Crie seu perfil local de conexão com o workspace do Databricks:
1. Execute o comando no terminal (substitua a URL do workspace e defina o nome do seu perfil):
   ```bash
   databricks auth login --host https://SEU-WORKSPACE.cloud.databricks.com --profile SEU_PERFIL
   ```
2. **O navegador abrirá automaticamente.** Faça o login com suas credenciais.
3. Feche a aba do navegador após a mensagem de **"success"**.
4. Valide rodando `databricks auth profiles` (deve mostrar o seu perfil com `VALID=YES`).

### Passo 3: Rodar o Script de Calibração (Portabilidade)
Como os caminhos de execução do Python e scripts do MCP no arquivo `.mcp.json` contêm o nome do usuário Windows de quem criou o arquivo, você precisa calibrá-los para a sua máquina:

- **Interface Visual (Desenvolvedor):**
  1. Vá até a pasta `databricks-mcp` (que já veio clonada no projeto).
  2. **Dê um duplo clique no arquivo `configurar.bat`.**
  3. Digite o nome do perfil Databricks que você criou no Passo 2 (ex: `SEU_PERFIL`) e aperte **Enter**.
  4. O script ajustará automaticamente o arquivo `.mcp.json` na raiz do projeto com os caminhos corretos do seu usuário do Windows.
  5. Pressione qualquer tecla para fechar a janela ao ver a mensagem de sucesso.
- **Linha de Comando / Agente de IA:**
  Execute o script PowerShell diretamente da raiz do projeto:
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\databricks-mcp\configurar_databricks.ps1
  ```
  *(O script solicitará o perfil do Databricks no terminal)*

### Passo 4: Abrir o IDE ou Agente CLI e Testar
1. Abra o seu IDE (como Antigravity ou VS Code) **a partir da pasta raiz do projeto**, ou inicie o seu agente CLI (como o **Claude Code** rodando o comando `claude` no terminal na raiz do projeto). *Abrir o IDE ou rodar o agente CLI fora da raiz do projeto fará com que o `.mcp.json` local não seja detectado.*
2. No chat da IA, execute o prompt de teste:
   > `Liste todos os catalogs e schemas que eu tenho acesso no meu workspace Databricks.`
3. Se o agente retornar dados reais do seu Databricks, está pronto!

---

## Cenário B: Configurar um Novo Projeto (Do Zero)
Use este passo a passo se você for o responsável por iniciar o projeto e estruturar o MCP para o time pela primeira vez.

### Passo 1: Iniciar um Repositório Git Vazio
Crie a pasta do projeto localmente e inicie o Git:
```bash
mkdir meu-novo-projeto
cd meu-novo-projeto
git init
echo "# Projeto Databricks MCP" > README.md
git add README.md
git commit -m "commit inicial"
```

### Passo 2: Autenticar no Databricks (Via Navegador)
Execute o login conforme descrito no **Passo 2 do Cenário A**.

### Passo 3: Usar o instalador pinado deste kit
Não execute o instalador remoto em `main` por pipe. Copie `databricks-mcp` para a raiz do projeto e execute o PowerShell diretamente. O wrapper usa exclusivamente o AI Dev Kit `v0.2.0` no commit `2d83988712cb87a782e136c0abe3df421156af2c`; se essa ref não puder ser obtida, ele falha e reporta o upstream em vez de usar outra versão.

### Passo 4: Adicionar o Kit de Portabilidade
Copie a pasta `databricks-mcp` deste kit para a **raiz do seu novo projeto** e execute:

- **Interface Visual (Desenvolvedor):**
  1. **Dê um duplo clique no arquivo `configurar.bat`** localizado dentro de `databricks-mcp/`.
  2. Insira o seu perfil do Databricks e aperte **Enter** para ajustar os caminhos locais do `.mcp.json`.
- **Linha de Comando / Agente de IA:**
  Execute o script PowerShell diretamente da raiz do projeto:
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\databricks-mcp\configurar_databricks.ps1
  ```

### Passo 5: Revisar artefatos por projeto
O runtime compartilhado fica em `%USERPROFILE%\.ai-dev-kit\repo` e `%USERPROFILE%\.ai-dev-kit\repo\.venv`; ele é local e **não** deve ser versionado. Após a execução, revise somente os artefatos de projeto do cliente escolhido: `.mcp.json`, `.cursor/mcp.json`, `.vscode/mcp.json`, `.codex/config.toml`, `.gemini/settings.json`, `opencode.json` e `.kiro/settings/mcp.json` (além dos backups `.bak` criados para arquivos existentes). O script solicita esses sete clientes explicitamente; Antigravity, Windsurf, Claude Desktop, Cline e Roo Code não são alterados.

Nunca adicione `%USERPROFILE%\.databrickscfg`, tokens, credenciais ou o runtime compartilhado ao Git. Antes de commitar, confirme que o perfil em cada arquivo não é secreto e que o caminho local é apropriado ao seu time.

Exemplo de commit após revisão:
```bash
git add .mcp.json .cursor/mcp.json .vscode/mcp.json .codex/config.toml .gemini/settings.json opencode.json .kiro/settings/mcp.json
git add databricks-mcp/
git commit -m "feat: setup inicial do databricks mcp"
git push
```

---

## 🤖 Guia de Configuração para o Agente CLI (Machine/CLI Agent Guide)

Se você é o **Agente CLI da máquina** (ex: Claude Code, Antigravity CLI, etc.), siga estas instruções para automatizar a configuração do Databricks MCP:

### 1. Instalação e Autenticação
Antes de rodar as configurações locais do projeto, verifique e execute no terminal os seguintes pré-requisitos:
```powershell
# 1. Instalar uv (gerenciador rápido de pacotes Python)
powershell -c "irm https://astral.sh/uv/install.ps1 | iex"

# 2. Instalar Databricks CLI
winget install Databricks.DatabricksCLI

# 3. Autenticar no Databricks (Abrirá aba de login no navegador)
databricks auth login --host https://SEU-WORKSPACE.cloud.databricks.com --profile SEU_PERFIL
```

### 2. Rodar Script de Calibração (Local ao Projeto)
Para atualizar ou criar automaticamente o arquivo `.mcp.json` na raiz do projeto com o caminho do ambiente virtual python da sua máquina, execute:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\databricks-mcp\configurar_databricks.ps1
```
*(Nota: com console interativo, o script pergunta o perfil; sem console interativo, usa `DEFAULT` automaticamente, sem travar. Se você é o agente e já sabe o perfil, passe direto — sem pergunta nenhuma:)*
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\databricks-mcp\configurar_databricks.ps1 -DatabricksProfile SEU_PERFIL
```

### 3. Configuração Manual do `.mcp.json`
Caso o script falhe ou prefira gerar o arquivo de configuração `.mcp.json` na raiz do projeto manualmente, crie-o com a estrutura abaixo:
```json
{
  "mcpServers": {
    "databricks": {
      "command": "C:\\Users\\<SEU_USUARIO>\\.ai-dev-kit\\.venv\\Scripts\\python.exe",
      "args": [
        "C:\\Users\\<SEU_USUARIO>\\.ai-dev-kit\\repo\\databricks-mcp-server\\run_server.py"
      ],
      "env": {
        "DATABRICKS_CONFIG_PROFILE": "<SEU_PERFIL>"
      }
    }
  }
}
```
*(Substitua `<SEU_USUARIO>` pelo nome do seu usuário do Windows e `<SEU_PERFIL>` pelo nome do perfil Databricks autenticado).*

---

## 🤖 Nota sobre Codex (VS Code / Desktop)

Com `DEVKIT_SCOPE=project`, a ref pinada grava `.codex/config.toml` **dentro do projeto**, não `%USERPROFILE%\.codex\config.toml`. Isso mantém o `DATABRICKS_CONFIG_PROFILE` isolado por projeto. Revise o arquivo gerado antes de commitar; não copie essa seção para a configuração global a menos que você queira deliberadamente um perfil único.

A seção gerada tem este formato:
```toml
[mcp_servers.databricks]
command = 'C:\Users\<SEU_USUARIO>\.ai-dev-kit\repo\.venv\Scripts\python.exe'
args = ['C:\Users\<SEU_USUARIO>\.ai-dev-kit\repo\databricks-mcp-server\run_server.py']

[mcp_servers.databricks.env]
DATABRICKS_CONFIG_PROFILE = "<SEU_PERFIL>"
```
O caminho continua local, portanto cada desenvolvedor deve executar o instalador no seu checkout.

---

## 🛠️ Solução de Problemas Comuns

- **Erro de Portabilidade do Caminho (Username)**: Se o agente ou IDE acusar erro de conexão no servidor MCP, confirme se rodou o script de calibração ou se o arquivo `.mcp.json` está utilizando o nome de usuário Windows (`<SEU_USUARIO>`) correto correspondente ao caminho `$env:USERPROFILE`.
