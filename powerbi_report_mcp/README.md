# 📊 Power BI Report MCP - Guia de Uso

Este repositório contém o **Power BI Report MCP**, um servidor MCP (Model Context Protocol) que permite que agentes de IA (como Claude, Copilot ou o próprio assistente do Antigravity) criem, modifiquem e gerenciem páginas e elementos visuais de relatórios do Power BI diretamente por meio de linguagem natural.

Para que a IA consiga interagir e editar o seu relatório, é obrigatório utilizar o novo formato estruturado de arquivos da Microsoft: o **PBIP (Power BI Project)** contendo relatórios no formato **PBIR (Power BI Report)**.

---

## 🔑 O Segredo: Como salvar o relatório (PBIP / PBIR)

O Power BI Desktop por padrão salva os relatórios no formato binário fechado `.pbix`. A IA **não consegue** editar arquivos `.pbix` diretamente de forma confiável. 

Para usar este MCP, você deve converter e salvar seu relatório como um **Power BI Project (`.pbip`)** com a visualização do formato **PBIR** ativada.

### Passo a Passo para Configuração:

1. **Ative o Recurso de Pré-visualização:**
   * Abra o **Power BI Desktop**.
   * Vá em **Arquivo** ➔ **Opções e configurações** ➔ **Opções**.
   * Na seção **Global**, clique em **Recursos de visualização** (Preview features).
   * Marque a opção **"Formato de relatório aprimorado (PBIR)"** (ou *Store reports using Enhanced Report Format (PBIR)*).
   * Clique em **OK** e **reinicie** o Power BI Desktop.

   > [!IMPORTANT]
   > Sem ativar essa opção de pré-visualização, o Power BI salvará o projeto `.pbip` mas continuará usando o formato legado para a pasta do relatório, impedindo a edição automática dos elementos visuais.

2. **Salve o Relatório como Projeto:**
   * Com o seu relatório aberto, vá em **Arquivo** ➔ **Salvar como**.
   * No menu de tipo de arquivo, selecione **Power BI Project (*.pbip)**.
   * Escolha uma pasta dedicada e salve.

### O que acontece por trás dos panos?
Ao salvar como `.pbip`, o Power BI cria uma estrutura de pastas como esta:
```text
MeuRelatorio.Dataset/    <-- Modelo semântico (tabelas, colunas, DAX)
MeuRelatorio.Report/     <-- Definição visual (páginas, gráficos, filtros)
  ├── definition/
  │   ├── report.json
  │   └── pages/
  │       ├── pages.json
  │       └── {pageId}/
  │           ├── page.json
  │           └── visuals/
  │               └── {visualId}/
  │                   └── visual.json   <-- Cada gráfico é um JSON legível!
  └── definition.pbir
MeuRelatorio.pbip        <-- Arquivo de atalho para abrir no Power BI Desktop
```
O MCP atua diretamente lendo e escrevendo nos arquivos `visual.json` dentro da pasta **`MeuRelatorio.Report`**.

---

## 🚀 Como Usar com a IA (Fluxo de Trabalho)

Depois de ter o MCP configurado no seu cliente (veja o [GUIA_POWERBI_REPORT_MCP.md](./GUIA_POWERBI_REPORT_MCP.md) para instruções de instalação), você pode interagir com o agente usando os seguintes comandos de exemplo:

### 1. Conectar ao Relatório
Primeiro, informe à IA onde o seu relatório está salvo. Aponte sempre para a pasta `.Report`:
> *"Conecte ao relatório no caminho `C:\Users\<SEU_USUARIO>\Documents\PowerBI\MeuRelatorio.Report`"*

### 2. Entender os Dados Disponíveis
Se você também estiver usando o `powerbi-modeling-mcp` (incluso no setup padrão), a IA pode mapear o seu modelo semântico para evitar erros de nomes:
> *"Quais tabelas, colunas e medidas estão disponíveis no modelo semântico?"*

### 3. Solicitar Criações ou Edições
Agora você pode pedir páginas inteiras ou visuais específicos usando linguagem natural:
> *"Crie uma nova página chamada 'Painel Executivo' com um banner azul no topo, 4 cartões de KPI para as medidas de Faturamento, Margem %, Clientes Ativos e Ticket Médio, além de um gráfico de colunas agrupadas mostrando Faturamento por Categoria."*

### 4. Visualizar no Power BI Desktop
Sempre que a IA terminar de fazer alterações:
1. Volte para a janela do **Power BI Desktop**.
2. Pressione o atalho **`Ctrl + Shift + F5`** (ou clique no botão de atualizar/recarregar no aviso que aparece no topo).
3. As novas páginas, gráficos e formatações aparecerão instantaneamente!

---

## 🛠️ Principais Comandos do MCP

Aqui estão as principais ferramentas que a IA usará nos bastidores para ajudar você:

* **`pbir_set_report`**: Conecta à pasta `.Report` do projeto.
* **`pbir_list_pages`**: Lista todas as páginas existentes no relatório.
* **`pbir_create_page`**: Cria uma nova aba de página.
* **`pbir_add_visual`**: Adiciona um ou mais visuais (gráficos, tabelas, cartões) configurados de uma só vez (modo batch).
* **`pbir_format_visual`**: Ajusta títulos, cores, eixos, fontes, sombras e bordas de qualquer gráfico.
* **`pbir_set_report_theme`**: Aplica um tema visual personalizado em formato JSON para todo o relatório.
* **`pbir_model_usage`**: Analisa quais campos e medidas estão de fato sendo usados no relatório (evita deletar medidas usadas indiretamente ou em formatações condicionais).

---

## 📚 Documentos Relacionados
* Para o guia completo de instalação e configuração do servidor no seu IDE: [GUIA_POWERBI_REPORT_MCP.md](./GUIA_POWERBI_REPORT_MCP.md)
* Para detalhes da arquitetura interna: [powerbi-report-mcp/README.md](./powerbi-report-mcp/README.md)
