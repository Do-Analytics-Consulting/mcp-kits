# Automação de instaladores MCP

## Objetivo

Completar a instalação local sem configuração manual de IDE e impedir o uso
acidental do perfil Databricks global `DEFAULT`.

## Aceite

- Modeling instala primeiro pela Marketplace oficial e só registra o MCP após
  encontrar um `powerbi-modeling-mcp.exe` não vazio.
- Se a CLI não materializar o executável, o instalador tenta o VSIX da mesma
  origem oficial; não aceita binário avulso.
- Databricks exige `-DatabricksProfile` não vazio em modo não interativo.
- Testes e guias descrevem o fluxo e o isolamento por projeto.

## Fora do escopo

- Login OAuth automático.
- Instalação silenciosa de VS Code, Azure CLI ou Databricks CLI.
