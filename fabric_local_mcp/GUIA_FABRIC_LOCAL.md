# Configuração do Fabric MCP Local

## Pré-requisitos

- Node.js 20 LTS ou superior;
- Azure CLI instalado e autenticado com `az login --allow-no-subscriptions`;
- uma conta Microsoft Entra com acesso ao tenant e aos workspaces Fabric necessários;
- um cliente compatível com MCP por `stdio`.

## Configuração automática

No Windows:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\configurar_fabric_local.ps1
```

O script preserva outros servidores já registrados e cria `.bak` antes de modificar configurações existentes.

O registro não exige Azure CLI nem inicia login: ele apenas escreve a configuração do servidor. Porém, **o `fabric-local` só usa operações autenticadas depois que o Azure CLI estiver conectado**. Faça `az login --allow-no-subscriptions`, ou execute `-Login` para abrir esse fluxo explicitamente. Para verificar uma sessão Microsoft Entra já existente para `https://api.fabric.microsoft.com`, execute `-Preflight`; essa opção não abre navegador. Não copie tokens para os arquivos de configuração.

Se `az` não estiver instalado, obtenha aprovação explícita e execute:

```powershell
.\configurar_fabric_local.ps1 -Preflight -InstallAzureCli
```

O script instala Azure CLI via `winget` e conclui somente o preflight. Agentes devem usar essa opção apenas depois de receber a aprovação para instalar software no computador. Para login, use `-Login -InstallAzureCli` explicitamente; para registro, rode o comando padrão.

Fluxo explícito:

```powershell
.\configurar_fabric_local.ps1 -Preflight
.\configurar_fabric_local.ps1 -Login
.\configurar_fabric_local.ps1
```

O login fornece a identidade Microsoft Entra usada pelo MCP e pelas APIs do Fabric, sempre limitada às permissões da conta no workspace. Isso não adiciona ferramentas REST genéricas ao MCP: o cliente só pode chamar as operações que o servidor expõe.

## Configuração manual

```json
{
  "mcpServers": {
    "fabric-local": {
      "command": "npx",
      "args": ["-y", "@microsoft/fabric-mcp@1.4.0", "server", "start", "--mode", "all"]
    }
  }
}
```

Para Codex, use a seção `[mcp_servers.fabric-local]` em `~/.codex/config.toml` com o mesmo comando e argumentos.

## Segurança

O servidor pode acessar arquivos locais e operações do OneLake. Revise aprovações de ferramentas no seu cliente e use uma conta com o menor privilégio necessário.
