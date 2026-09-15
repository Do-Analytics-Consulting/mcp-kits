# Databricks MCP - Guia de Uso

Este kit configura o **Databricks MCP Server** ([databricks-solutions/ai-dev-kit](https://github.com/databricks-solutions/ai-dev-kit)) — servidor MCP oficial que expõe operações do Databricks (SQL, jobs, pipelines, Unity Catalog, Vector Search, Lakebase, Apps) como ferramentas pro agente de IA usar via linguagem natural.

Para instruções de instalação, consulte: [GUIA_DATABRICKS.md](./GUIA_DATABRICKS.md)

---

## ⚠️ Escopo de permissão — leia antes de usar

O agente age com **exatamente** o que o token/perfil Databricks autenticado permitir. Não é o MCP que decide o que pode ou não — é a permissão do perfil configurado (`databricks auth login --profile X`). Se o perfil tiver acesso de escrita amplo (criar/deletar cluster, job, catalog), o agente consegue fazer isso via prompt. Use perfil com o menor escopo necessário pro que você for pedir.

---

## 💬 Exemplos de Prompts

Depois de ter o MCP configurado (veja [GUIA_DATABRICKS.md](./GUIA_DATABRICKS.md)), alguns exemplos do que pedir pro agente — não é sequência obrigatória, cada um é independente:

* **Explorar o workspace**: *"Liste todos os catalogs e schemas que eu tenho acesso no meu workspace Databricks."*
* **Rodar SQL**: *"Rode uma query no warehouse pra contar quantos registros tem a tabela `vendas.transacoes_2026`."*
* **Gerenciar jobs e pipelines**: *"Crie um job diário às 6h que rode o notebook `/Workspace/etl/carga_diaria` e me avise se falhar."*
* **Unity Catalog**: *"Liste as permissões (grants) do catalog `vendas` e diga quem tem acesso de escrita."*
* **Vector Search / RAG**: *"Crie um índice de Vector Search sobre a tabela `docs.contratos_embeddings` e faça uma busca de similaridade pro termo 'rescisão contratual'."*

---

## 🛠️ Principais Ferramentas (destaques)

O servidor registra **44 ferramentas** (a maioria *action-dispatch*: você passa uma `action` pra escolher a operação). Destaques por área:

* **SQL & Warehouses**: `execute_sql`, `execute_sql_multi`, `manage_warehouse`, `get_table_stats_and_schema`
* **Compute**: `execute_code`, `manage_cluster`, `manage_sql_warehouse`, `list_compute`
* **Jobs**: `manage_jobs`, `manage_job_runs` (`run_now`, `repair`, `cancel`, `wait`...)
* **Spark Declarative Pipelines**: `manage_pipeline`, `manage_pipeline_run`
* **Unity Catalog**: `manage_uc_objects`, `manage_uc_grants`, `manage_uc_storage`, `manage_uc_connections`, `manage_uc_tags`, `manage_uc_security_policies` (row filter / column mask), `manage_uc_monitors`, `manage_uc_sharing`
* **Metric Views**: `manage_metric_views`
* **Vector Search**: `manage_vs_endpoint`, `manage_vs_index`, `manage_vs_data`, `query_vs_index`
* **Lakebase**: `manage_lakebase_database`, `manage_lakebase_branch`, `manage_lakebase_sync`, `generate_lakebase_credential`
* **Apps**: `manage_app`

Catálogo completo da ref usada pelo instalador: [databricks-mcp-server/README.md](https://github.com/databricks-solutions/ai-dev-kit/tree/v0.2.0/databricks-mcp-server#available-tools)

---

## 📚 Documentos Relacionados

* Para o guia completo de instalação: [GUIA_DATABRICKS.md](./GUIA_DATABRICKS.md)
* Repositório oficial (código, issues, docs de arquitetura): [databricks-solutions/ai-dev-kit](https://github.com/databricks-solutions/ai-dev-kit)
