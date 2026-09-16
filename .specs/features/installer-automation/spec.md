# Automação de instaladores MCP

## Objetivo

Completar a instalação local sem configuração manual de IDE e impedir o uso
acidental do perfil Databricks global `DEFAULT`.

## Aceite

- Modeling reutiliza um `powerbi-modeling-mcp.exe` Windows já existente ou,
  quando ele não está disponível, prepara e registra o pacote oficial NPM
  fixado via `npx`; não depende da extensão ou do VSIX da IDE.
- O instalador valida o pacote NPM antes do registro e não acrescenta
  `--skipconfirmation`; a política de confirmação do MCP segue a versão
  oficial fixada.
- Databricks exige `-DatabricksProfile` não vazio em modo não interativo.
- Testes e guias descrevem o fluxo e o isolamento por projeto.

## Fora do escopo

- Login OAuth automático.
- Instalação silenciosa de VS Code, Azure CLI ou Databricks CLI.
