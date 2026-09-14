# MCP Installer Hardening Design

**Spec**: `.specs/features/mcp-installers-hardening/spec.md`
**Status**: In Progress

## Architecture Overview

Each kit retains its current PowerShell entry point. Hardening remains local to
that entry point: configuration merge logic becomes non-destructive, network
package/upstream inputs gain immutable pins, and identity-changing actions move
behind explicit modes. No credential, tenant, workspace, or production API is
called by this work.

## Code Reuse Analysis

| Existing component | Location | Use |
| --- | --- | --- |
| Codex TOML updater | `powerbi_modeling_mcp/configurar_powerbi_modeling.ps1` | Narrow its replacement boundary to the exact main section. |
| Fabric config writers | `fabric_local_mcp/configurar_fabric_local.ps1` | Reuse both writers with a shared package constant. |
| Vendored Report lockfile | `powerbi_report_mcp/powerbi-report-mcp/package-lock.json` | Make it the sole dependency source through `npm ci`. |
| Databricks upstream wrapper | `databricks-mcp/configurar_databricks.ps1` | Replace clone/pull behavior with a fixed commit checkout. |

## Components

### Modeling TOML section merge

- **Location**: `powerbi_modeling_mcp/configurar_powerbi_modeling.ps1`
- **Approach**: Replace an exact main section in place; retain subsections and
  insert a main section before an orphaned subsection when necessary.
- **Error handling**: Preserve the existing backup and UTF-8 behavior.

### Fabric modes and package constant

- **Location**: `fabric_local_mcp/configurar_fabric_local.ps1`
- **Approach**: Default mode writes registration only. `-Preflight` checks CLI
  and an existing token; `-Login` alone performs login then checks the token.
  `$FabricMcpPackage` supplies the same pinned package to both writers.

### Report deterministic dependency install

- **Location**: `powerbi_report_mcp/configurar_powerbi_report_mcp.ps1`, vendored package manifest and lockfile
- **Approach**: Replace `npm install` with `npm ci`; update lockfile using npm's
  non-breaking audit remediation, then verify build and all existing tests.

### Databricks immutable upstream wrapper

- **Location**: `databricks-mcp/configurar_databricks.ps1`, `databricks-mcp/GUIA_DATABRICKS.md`
- **Approach**: Define the v0.2.0 commit once, clone that commit when absent,
  and fetch/check out exactly that commit when the known cache exists. State all
  artifacts generated at project scope; global-only clients remain untouched.

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Fabric package pin | `@microsoft/fabric-mcp@1.4.0` | Current reviewed npm release; changes require a PR. |
| Databricks pin | v0.2.0 full commit | Tag name plus SHA protects against a moved tag/ref. |
| TOML library | None | A minimal textual merge preserves comments and avoids a new runtime dependency. |
| Login behavior | Explicit `-Login` only | Registration must not open an identity flow. |

