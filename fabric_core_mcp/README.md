# Fabric Core MCP - Guia de Uso

Este kit registra o **Fabric Core MCP Server**, endpoint remoto da Microsoft para operações de workspace, itens, permissões e pastas pelo Fabric REST API.

Ele não é um MCP dedicado de monitoramento. Pode consultar recursos para apoiar uma rotina operacional, mas sua função principal é gestão remota do Fabric.

## Autenticação

O endpoint usa OAuth 2.0 com Microsoft Entra ID e o escopo `https://api.fabric.microsoft.com/.default`. Não use token permanente nem registre segredo em arquivo. No Codex, após o setup, execute `codex mcp login fabric-core`; o navegador conclui o login e as credenciais ficam no armazenamento seguro do cliente.

Cada chamada respeita os papéis Fabric do usuário e é registrada na auditoria do Fabric.

## Instalação

Execute `configurar_fabric_core.ps1`. O script registra somente o Codex, cujo suporte a MCP HTTP/OAuth é conhecido. Para VS Code/Copilot e outros clientes, siga o fluxo OAuth nativo do host usando a URL e o escopo informados em `GUIA_FABRIC_CORE.md`.

Documentação oficial: https://learn.microsoft.com/rest/api/fabric/articles/mcp-servers/core-remote/get-started-core
