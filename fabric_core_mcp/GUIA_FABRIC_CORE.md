# Configuração do Fabric Core MCP

## Endpoint e autenticação

- URL: `https://api.fabric.microsoft.com/v1/mcp/core`
- Transporte: Streamable HTTP
- Identidade: Microsoft Entra ID via OAuth 2.0
- Escopo: `https://api.fabric.microsoft.com/.default`

## Codex

```powershell
.\configurar_fabric_core.ps1
codex mcp login fabric-core
```

O login abre o navegador. Não defina `FABRIC_CORE_TOKEN` nem cole tokens no `config.toml`.

## Configuração manual para hosts HTTP/OAuth

Registre a URL acima no cliente MCP e inicie o fluxo OAuth do próprio cliente com o escopo informado. A sintaxe varia por host; valide que o host suporta Streamable HTTP e OAuth antes de adicionar a configuração.

## Segurança

Use conta com privilégios mínimos. Este servidor pode alterar itens, permissões e pastas no Fabric; mantenha aprovações de ferramentas habilitadas no cliente.
