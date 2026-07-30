---
name: powerbi-paginated-setup-guide
description: Guia de instalação do MCP pbirb-mcp para edição de relatórios paginados (.rdl) do Power BI Report Builder / SSRS via agentes de IA.
---

# Guia de Instalação - Power BI Paginated MCP (pbirb-mcp)

Este kit configura o **pbirb-mcp** (`github.com/mafaq229/pbirb-mcp`) — um servidor MCP que edita **relatórios paginados** no formato `.rdl` (Report Definition Language 2016), o mesmo schema usado pelo **Power BI Report Builder** e legacy **SQL Server Reporting Services (SSRS)**.

> [!NOTE]
> **Não é o mesmo escopo do `powerbi_report_mcp`** — aquele atende relatórios **interativos** no formato **PBIR** (`.pbip` com pastas `visual.json`). Este kit aqui atende **relatórios paginados** (`.rdl`, XML texto, orientados à impressão/PDF). Os dois kits são **complementares, não concorrentes** — podem coexistir no mesmo ambiente sem conflito.

👉 **Repositório Oficial**: [github.com/mafaq229/pbirb-mcp](https://github.com/mafaq229/pbirb-mcp)

> [!WARNING]
> **MCP em estágio pre-1.0** (3★ no GitHub, população jovem). O projeto upstream sinaliza em seu README que, enquanto estiver em 0.x, **releases MINOR podem incluir breaking changes** com nota de migração em CHANGELOG. Por isso, este kit usa **pin `pbirb-mcp@~0.1`** no `args` para travar breaking MINOR. Para atualizar deliberadamente, edite o `configurar_pbirb_mcp.ps1` e suba o pin (ex: `pbirb-mcp@~0.2`).

---

## 📋 O que o pbirb-mcp cobre

143 ferramentas espalhadas por estas áreas (ver [catálogo completo no repo upstream](https://github.com/mafaq229/pbirb-mcp#tool-reference)):

| Área | O que faz |
|---|---|
| **Report lifecycle** | `describe_report`, `create_report`, `duplicate_report`, `backup_report`, `restore_from_backup` |
| **Datasource / Dataset** | Conexões **Power BI XMLA** + queries **DAX** (e stored procs legado SSRS) |
| **Tablix** | Row/column groups, matrix, filters, sorts, visibility, subtotals, cells, layout |
| **Page** | `set_page_setup`, `set_page_orientation` (Portrait/Landscape, idempotente) |
| **Header / Footer** | Textboxes, images, namespaces nomeados (endereçamento estável por Name, nunca por índice) |
| **Body composition** | Textboxes, images, linhas, retângulos, listas — append/remove por nome |
| **Charts** | Series, axes, legend, data labels, palette, per-series color |
| **Styling** | Textbox styles (bulk), row styling, alternating/conditional row color |
| **Interactivity** | Actions (hyperlink/drill-through/bookmark), tooltips, document map |
| **Pagination** | Page breaks por grupo, repeat-on-new-page, keep-together |
| **Parameters (advanced)** | Lifecycle, valores estáticos/dataset, default values, flags, cascading |
| **Embedded images** | Base64 embedding a partir de arquivo do disco |
| **Transactions** | `start_editing_transaction` / `commit` / `cancel` — batch atômico |
| **Validation** | `validate_report`, `verify_report` (XSD RDL 2016 embutido), `lint_report` (recria avisos do Report Builder) |
| **Raw XML escape hatch** | `raw_xml_view` / `raw_xml_replace` para casos sem tool dedicada |

**Hard rules do projeto upstream** (garantidas por 1188 testes):
- `lxml` sempre (nunca stdlib `xml.etree`) — round-trip byte-idêntico é feature, não polish.
- **Stable IDs, never indices** — tools recebem `tablix_name + group_name`, nunca `column_index: 2` (índices quebram em edições multi-passo).
- **Atomic save** — `RDLDocument.save_as` escreve em `<path>.tmp` e renomeia. Falha mid-write nunca deixa relatório meio-escrito.

---

## ⚙️ Pré-requisitos

1. **`uv`** instalado (fornece `uvx` que baixa e executa o `pbirb-mcp` sem instalação persistente):
   ```powershell
   powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
   ```
2. **Power BI Report Builder** instalado (cliente visual, free, Microsoft):
   > https://www.microsoft.com/download/details.aspx?id=105942
3. **Antigravity IDE**, **VS Code**, **Claude Desktop** ou **Claude Code** (qualquer cliente MCP compatível).

---

## 🚀 Passo a Passo (Humano)

### Passo 1: Executar o Script de Automação
1. Vá até a pasta deste kit (`powerbi_paginated/`).
2. **Dê um duplo clique no arquivo `configurar.bat`.**
3. O script PowerShell será iniciado e:
   - Verifica se `uv`/`uvx` está no PATH.
   - Faz **pré-aquecimento** do cache do `uvx pbirb-mcp@~0.1` (baixa e empacota antes do primeiro uso — evita timeout na primeira invocação pelo cliente MCP).
   - Adiciona a entrada `"pbirb"` nos seus arquivos de configuração globais dos IDEs detectados, de forma **100% segura** (preserva outras configurações pré-existentes).
4. Pressione qualquer tecla para fechar a janela ao ver a mensagem de sucesso.

### Passo 2: Reiniciar e Testar a Conexão
1. **Instale o Power BI Report Builder** (caso ainda não tenha): https://www.microsoft.com/download/details.aspx?id=105942
2. Feche seu IDE/agente CLI completamente e abra novamente para recarregar as configurações de MCP.
3. Teste de fumaça — você precisa de um `.rdl` existente. Se não tiver um, baixe o **fixture mínimo** do próprio repositório upstream:
   ```powershell
   Invoke-WebRequest -Uri "https://raw.githubusercontent.com/mafaq229/pbirb-mcp/main/tests/fixtures/pbi_paginated_minimal.rdl" -OutFile "$env:USERPROFILE\Desktop\spike.rdl"
   ```
4. No chat do agente de IA, envie:
   > **Prompt de teste:**
   > `Describe the structure of the .rdl file at 'C:\Users\<SEU_USUARIO>\Desktop\spike.rdl'`
5. O agente deve responder com inventário (data sources, datasets, parameters, tablixes, page setup). Se responder com JSON estruturado (em vez de gerar código Python para parsear o XML), o setup está **100% funcional**.

### Passo 3: Validação real (Crucial!)
Após editar o `.rdl` via agente, **abra o arquivo no Power BI Report Builder**. Critério de aceite:
- ✅ Carrega **sem prompt de upgrade** ("needs to be upgraded").
- ✅ Mudanças aparecem no designer.
- ✅ Preview funciona contra o dataset bound.

Se **qualquer um** destes falhar, reporte no [issues do upstream](https://github.com/mafaq229/pbirb-mcp/issues) — esse é o critério de aceite real deles, então o time upstream trata com prioridade.

---

## 🤖 Guia de Configuração para o Agente CLI (Machine/CLI Agent Guide)

Se você é o **Agente CLI da máquina** (ex: Claude Code, Antigravity CLI), siga estes passos:

### 1. Verificar pré-requisitos
```powershell
# Verificar uv
$uvVersion = & uv --version 2>&1
if ($LASTEXITCODE -ne 0) {
    # Instalar uv
    powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
}
```

### 2. Rodar Script de Automação
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\powerbi_paginated\configurar_pbirb_mcp.ps1
```

### 3. Configuração Manual (caso o script falhe)
Crie/edite o arquivo de configuração do seu cliente MCP (`claude_desktop_config.json`, `mcp_config.json`, ou `.claude.json`) e adicione:

```json
{
  "mcpServers": {
    "pbirb": {
      "command": "uvx",
      "args": ["pbirb-mcp@~0.1"]
    }
  }
}
```

> [!IMPORTANT]
> O pin `@~0.1` é **deliberado** — o projeto está em pre-1.0 e breaking changes em MINOR são permitidos pelo autor upstream. Atualizar o pin deve ser decisão consciente do engenheiro de IA responsável, com nota em CHANGELOG do time.

### 4. Onde ficam os arquivos de configuração no Windows

| Cliente MCP / IDE | Caminho do Arquivo |
| :--- | :--- |
| **Antigravity IDE** | `%USERPROFILE%\.gemini\antigravity-ide\mcp_config.json` |
| **Antigravity legacy** | `%USERPROFILE%\.gemini\config\mcp_config.json` |
| **Claude Desktop (instalador padrão)** | `%APPDATA%\Claude\claude_desktop_config.json` |
| **Claude Desktop (MS Store)** | `%LOCALAPPDATA%\Packages\Claude_*\LocalCache\Roaming\Claude\claude_desktop_config.json` |
| **Claude Code** | `%USERPROFILE%\.claude.json` |
| **Cline (VS Code)** | `%APPDATA%\Code\User\globalStorage\saoudrizwan.claude-dev\settings\cline_mcp_settings.json` |
| **Roo Code (VS Code)** | `%APPDATA%\Code\User\globalStorage\roodev.saoudrizwan.claude-dev\settings\cline_mcp_settings.json` |
| **Codex (VS Code / Desktop)** | `%USERPROFILE%\.codex\config.toml` — TOML, seção `[mcp_servers.pbirb]` |

---

## 🛠️ Solução de Problemas Comuns

- **`uvx` não reconhecido no PATH**
  - Reabra o terminal. No Windows, o PATH é lido na abertura da sessão — instalações recentes só aparecem em terminais novos.
  - Confirme com `Get-Command uvx` no PowerShell.
- **Primeira invocação do agente demora (>10s) sem resposta**
  - Normal no primeiro uso. O `uvx` baixa e prepara o ambiente isolado na primeira chamada. O `configurar_pbirb_mcp.ps1` já faz esse pré-aquecimento, mas se você pulou o script, pode ocorrer.
- **Agente gera código Python/Node para parsear XML em vez de usar `describe_report`**
  - O cliente MCP não carregou o servidor. Verifique se a configuração `"pbirb": { "command": "uvx", "args": ["pbirb-mcp@~0.1"] }` está presente no arquivo de config do seu cliente e reinicie o cliente.
- **Prompt "needs to be upgraded" ao abrir no Report Builder**
  - Bug report upstream. Significa que o round-trip XML não está perfeito para essa combinação de elementos RDL. Submeta issue em https://github.com/mafaq229/pbirb-mcp/issues com o `.rdl` reprodutível.
- **DAX queries não rodam no Preview**
  - O pbirb-mcp não valida DAX (só estrutura XML). Verifique o `<CommandText>` no dataset e valide o DAX no DAX Studio antes.

---

## 📚 Comparação rápida com outros kits Power BI

| | `powerbi_modeling_mcp` | `powerbi_report_mcp` | `powerbi_paginated` (este) |
|---|---|---|---|
| Formato | TMDL do modelo semântico | `.pbip` → `.Report/visual.json` | `.rdl` (RDL 2016 XML) |
| Cliente visual | Power BI Desktop | Power BI Desktop (PBIR preview) | **Power BI Report Builder** |
| Tipo de relatório | N/A (modelagem) | **Interativo** | **Paginado** (impressão/PDF) |
| Tools | 27 | 56 (`pbir_*`) | 143 |
| Stack | Node (VSIX) | Node (npm build) | Python (`uvx`) |
| Sobreposição | Zero (camada diferente) | Zero (escopos distintos) | Coexistem sem conflito |

---

## 📄 Licença

`pbirb-mcp` upstream é **MIT**. Mantenedor: `mafaq229`. Ver [LICENSE no upstream](https://github.com/mafaq229/pbirb-mcp/blob/main/LICENSE).