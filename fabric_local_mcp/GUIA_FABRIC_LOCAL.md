# Configuração do Fabric MCP Local

## Pré-requisitos

- Node.js 20 LTS ou superior;
- uma conta Microsoft Entra com acesso ao tenant e aos workspaces Fabric necessários;
- um cliente compatível com MCP por `stdio`.

## Configuração automática

No Windows:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\configurar_fabric_local.ps1
```

O script preserva outros servidores já registrados e cria `.bak` antes de modificar configurações existentes.

O script exige Azure CLI. Se não houver uma sessão Microsoft Entra válida para `https://api.fabric.microsoft.com`, ele inicia `az login`; conclua o login no navegador. Não copie tokens para os arquivos de configuração.

## Configuração manual

```json
{
  "mcpServers": {
    "fabric-local": {
      "command": "npx",
      "args": ["-y", "@microsoft/fabric-mcp@latest", "server", "start", "--mode", "all"]
    }
  }
}
```

Para Codex, use a seção `[mcp_servers.fabric-local]` em `~/.codex/config.toml` com o mesmo comando e argumentos.

## Segurança

O servidor pode acessar arquivos locais e operações do OneLake. Revise aprovações de ferramentas no seu cliente e use uma conta com o menor privilégio necessário.
