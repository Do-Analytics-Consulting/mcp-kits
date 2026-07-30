# Power BI Paginated MCP - Guia de Uso

Este kit instala o **pbirb-mcp** — servidor MCP para editar **relatórios paginados** do Power BI (`github.com/mafaq229/pbirb-mcp`) no formato `.rdl` (Report Definition Language 2016) usado pelo **Power BI Report Builder** e legacy **SSRS**.

Para instruções de instalação, consulte: [GUIA_POWERBI_PAGINATED.md](./GUIA_POWERBI_PAGINATED.md)

---

## 📑 Resumo do fluxo de trabalho

1. **Agente de IA edita o `.rdl`** no disco via tools do pbirb-mcp (datasets, tablix, charts, parameters, headers, layout, etc.).
2. **Você abre o mesmo `.rdl` no Power BI Report Builder** — designer carrega as mudanças e Preview renderiza contra o dataset bound.

> [!IMPORTANT]
> Critério de aceite real (definido pelo upstream): o `.rdl` editado deve abrir no Report Builder **sem prompt de upgrade**. Se aparecer prompt "needs to be upgraded", é bug report upstream.

---

## 🚀 Como Usar com a IA (Fluxo de Trabalho)

Depois de ter o MCP configurado (veja [GUIA_POWERBI_PAGINATED.md](./GUIA_POWERBI_PAGINATED.md)), interaja com o agente:

### 1. Inspecionar relatório existente
> *"Descreva a estrutura do relatório em `C:\Projetos\Financeiro\Sales.rdl` — liste datasets, parâmetros e tablixes."*

### 2. Editar conexão / query
> *"Aponte o data source `PBIDataset` para o workspace `Finance` e o dataset `FY26 Sales`. Depois troque o DAX do dataset `MainDataset` para filtrar Orders por faixa de data usando os parâmetros `@DateFrom` e `@DateTo`."*

### 3. Adicionar elementos
> *"Adicione um header de 0.75in com uma imagem de logo (embedded, chamada `Logo`, do arquivo `~/brand/logo.png`) e um textbox `DateLine` mostrando o range de datas."*

### 4. Validar e abrir no Report Builder
> *"Rode `validate_report` e `lint_report` no relatório. Após passar, abre no Report Builder e confirma que carrega sem prompt de upgrade."*

O agente pode encadear `set_datasource_connection` → `update_dataset_query` → `add_query_parameter` (×2) → `add_embedded_image` → `set_page_header` → `add_header_image` → `add_header_textbox` em uma única sequência com `start_editing_transaction` / `commit` para atomicidade.

---

## 🛠️ Principais Ferramentas (highlights)

* **`describe_report`** — inventário completo (data sources, datasets, parameters, tablixes, page setup)
* **`get_datasets` / `get_dataset`** — DAX body, fields, query parameters, dataset filters
* **`get_tablixes`** — layout: columns, row/column groups, sorts, filters, visibility
* **`set_datasource_connection`** — reponta `<DataSource>` para Power BI XMLA endpoint
* **`update_dataset_query`** — substitui `<CommandText>` com expressão DAX
* **`add_row_group` / `add_column_group`** / `convert_to_matrix` — promove table para matrix
* **`set_page_setup` / `set_page_orientation`** — page dimensions, margins, columns
* **`set_page_header` / `set_page_footer`** — sections + PrintOnFirstPage / PrintOnLastPage
* **`add_header_textbox` / `add_header_image`** / equivalentes no body/footer
* **`add_chart_series` / `set_chart_axis` / `set_chart_legend`** — autor de charts
* **`set_textbox_style_bulk`** — aplica um estilo a muitas textboxes de uma vez
* **`set_alternating_row_color`** — zebra-stripe de tablix
* **`start_editing_transaction` / `commit_editing_transaction`** — batch atômico
* **`validate_report` / `lint_report`** — validação structural + XSD RDL 2016 + warnings
* **`raw_xml_view` / `raw_xml_replace`** — escape hatch para casos sem tool dedicada

Catálogo completo: https://github.com/mafaq229/pbirb-mcp#tool-reference

---

## 📚 Documentos Relacionados

* Para o guia completo de instalação: [GUIA_POWERBI_PAGINATED.md](./GUIA_POWERBI_PAGINATED.md)
* Para detalhes da arquitetura interna, hard rules de round-trip XML e rationale do projeto: https://github.com/mafaq229/pbirb-mcp
* Para relatórios **interativos** (Power BI Desktop + PBIR), use o kit separado `powerbi_report_mcp/` — **não substitui** este.