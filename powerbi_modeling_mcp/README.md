# Power BI Modeling MCP - Guia de Uso

Este kit configura o **Power BI Modeling MCP** (Microsoft, `analysis-services.powerbi-modeling-mcp`) — servidor MCP que conecta direto na instância aberta do Power BI Desktop (via Analysis Services local) e permite que o agente crie/edite tabelas, relacionamentos, medidas DAX e outras estruturas do modelo semântico usando linguagem natural.

Para instruções de instalação, consulte: [GUIA_POWERBI_MODELING.md](./GUIA_POWERBI_MODELING.md)

---

## 💬 Exemplos de Prompts

Depois de ter o MCP configurado (veja [GUIA_POWERBI_MODELING.md](./GUIA_POWERBI_MODELING.md)) e o Power BI Desktop aberto com um modelo carregado, alguns exemplos do que pedir pro agente — não é sequência obrigatória, cada um é independente:

* **Explorar o modelo**: *"Conecte ao modelo aberto no Power BI e liste todas as tabelas, colunas e medidas existentes."*
* **Criar medida DAX**: *"Crie uma medida chamada 'Margem %' que calcule (Faturamento - Custo) / Faturamento, formatada como percentual com 1 casa decimal."*
* **Relacionamentos**: *"Crie um relacionamento entre 'Vendas'[ClienteID] e 'Dim_Cliente'[ClienteID], cardinalidade muitos-para-um, filtro de único sentido."*
* **Calculation Groups**: *"Crie um calculation group 'Comparativo Temporal' com itens para MTD, YTD e Ano Anterior aplicados sobre qualquer medida de base."*
* **Validar com DAX Query**: *"Rode uma DAX query pra conferir se a medida 'Margem %' retorna valores plausíveis pra Categoria = 'Eletrônicos'."*

---

## 🛠️ Principais Ferramentas (destaques)

O servidor registra **27 ferramentas**, agrupadas por área do modelo (a maioria *action-dispatch*, um tool por domínio):

* **Tabelas & Colunas**: `table_operations`, `column_operations`, `partition_operations`
* **DAX**: `measure_operations`, `calculation_group_operations`, `named_expression_operations`, `dax_query_operations`
* **Relacionamentos & Hierarquias**: `relationship_operations`, `user_hierarchy_operations`
* **Datas**: `calendar_operations`
* **Segurança**: `security_role_operations` (RLS)
* **Governança**: `perspective_operations`, `object_translation_operations`, `culture_operations`
* **Conexão & Modelo**: `connection_operations`, `database_operations`, `model_operations`, `query_group_operations`
* **Diagnóstico**: `trace_operations`, `transaction_operations`, `function_operations`

---

## 📚 Documentos Relacionados

* Para o guia completo de instalação: [GUIA_POWERBI_MODELING.md](./GUIA_POWERBI_MODELING.md)
* Kit complementar de relatórios (PBIR): [`powerbi_report_mcp/`](../powerbi_report_mcp/)
