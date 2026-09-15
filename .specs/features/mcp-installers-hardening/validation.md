# MCP Installer Hardening Validation

## Completed requirements

| Requirement | Result | Evidence |
| --- | --- | --- |
| MCPH-01 | Pass | `Invoke-Pester .\powerbi_modeling_mcp\tests\CodexToml.Tests.ps1`: 3 passed. |
| MCPH-02 | Pass | `Invoke-Pester .\fabric_local_mcp\tests\Installer.Tests.ps1`: 2 passed. |
| MCPH-03 | Pass | Pester: 4 passed; `npm ci --ignore-scripts`, `npm run test:all`, and `npm audit --package-lock-only --audit-level=high` passed with 0 vulnerabilities. |
| MCPH-04 | Pass | `Invoke-Pester .\databricks-mcp\tests\Installer.Tests.ps1`: 3 passed. |

## Restored upstream test assets

The vendored Report package omitted files required by its own v0.9.6 test
command. The missing `scripts/` tree and `evals/fixtures/sample.Report` fixture
were restored byte-for-byte from the official `v0.9.6` tag
(`fe335ff6b56a5534144b7ceeac97023cf01e65d3`). This restores the declared test
surface without inventing local implementations or weakening assertions.

## Scope and safety

- No credentials were read or written.
- No Fabric or Databricks login was performed.
- No production system was accessed or changed.
- `git diff --check origin/main...HEAD` passed after the final whitespace cleanup.
