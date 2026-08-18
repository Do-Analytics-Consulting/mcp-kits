# Fabric MCP Local - Guia de Uso

Este kit registra o **Fabric MCP Server (local)** da Microsoft. Ele executa na máquina do desenvolvedor e oferece documentação de APIs, práticas recomendadas, operações OneLake e criação de itens Fabric.

O servidor é diferente do `powerbi_modeling_mcp`: este último edita o modelo aberto no Power BI Desktop; o Fabric MCP Local atende ao desenvolvimento de artefatos e dados no Fabric.

## Autenticação

Não grave tokens, client secrets ou senhas no repositório nem em `mcp.json`. As operações que acessam o Fabric usam a identidade Microsoft Entra autenticada localmente. No VS Code, faça `Fabric: Sign in`; em outros hosts, conclua o login solicitado pelo servidor/cliente. As permissões efetivas continuam sendo as do usuário no workspace Fabric.

O instalador executa um preflight com Azure CLI: verifica uma credencial para a API Fabric e abre `az login --allow-no-subscriptions` se ela não existir. Ele só registra o MCP depois de confirmar a credencial. A opção preserva acesso em nível de tenant para usuários Fabric que não têm assinatura Azure. Quando um agente for usar `fabric-local`, deve repetir essa checagem antes de executar operações que acessam o Fabric.

Se Azure CLI estiver ausente, um agente deve pedir aprovação explícita e executar o instalador com `-InstallAzureCli`. Essa opção instala `Microsoft.AzureCLI` via `winget`; não há instalação silenciosa de dependência de sistema.

## Instalação

Execute `configurar_fabric_local.ps1` diretamente (agentes não devem chamar o `.bat`). O script exige Node.js 20 ou superior e registra o comando `npx -y @microsoft/fabric-mcp@latest server start --mode all` nos clientes instalados.

Depois, reinicie o cliente MCP e experimente: `Liste meus workspaces Fabric disponíveis.`

Documentação oficial: https://learn.microsoft.com/rest/api/fabric/articles/mcp-servers/pro-dev-local/get-started-local
