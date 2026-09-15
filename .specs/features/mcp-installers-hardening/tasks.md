# MCP Installer Hardening Tasks

**Design**: `.specs/features/mcp-installers-hardening/design.md`
**Status**: Partial — upstream Report test scripts missing

## Execution Plan

```
T1 [P] Modeling TOML merge + regression test
T2 [P] Fabric explicit modes + pin + static regression test
T3 [P] Report npm ci + dependency remediation + existing suite
T4      Databricks immutable ref + artifact documentation + static regression test
```

T4 follows T1–T3 only for the shared final validation; code changes do not
depend on them. Parallel execution is not used because all tasks share one
working tree.

## Task Breakdown

### T1: Preserve Modeling TOML subsections

**What**: Update only the direct Modeling server section and add an isolated Pester regression test.
**Where**: `powerbi_modeling_mcp/configurar_powerbi_modeling.ps1`, `powerbi_modeling_mcp/tests/CodexToml.Tests.ps1`
**Depends on**: None
**Reuses**: Existing backup and UTF-8 write behavior
**Requirement**: MCPH-01
**Tests**: unit
**Gate**: `Invoke-Pester .\powerbi_modeling_mcp\tests\CodexToml.Tests.ps1`
**Commit**: `fix(modeling): preserve Codex TOML subsections`

### T2: Separate Fabric identity modes and pin package

**What**: Make registration credential-free by default; add explicit preflight/login modes and pin Fabric MCP in scripts and docs.
**Where**: `fabric_local_mcp/configurar_fabric_local.ps1`, `fabric_local_mcp/README.md`, `fabric_local_mcp/GUIA_FABRIC_LOCAL.md`, `fabric_local_mcp/tests/Installer.Tests.ps1`
**Depends on**: None
**Reuses**: Current Azure CLI checks and JSON/TOML config writers
**Requirement**: MCPH-02
**Tests**: unit
**Gate**: `Invoke-Pester .\fabric_local_mcp\tests\Installer.Tests.ps1`
**Commit**: `fix(fabric): require explicit authentication`

### T3: Reproduce Report installation and remediate npm advisories

**What**: Use `npm ci`, update the committed dependency graph, and validate the existing test suite and audit.
**Where**: `powerbi_report_mcp/configurar_powerbi_report_mcp.ps1`, `powerbi_report_mcp/GUIA_POWERBI_REPORT_MCP.md`, `powerbi_report_mcp/powerbi-report-mcp/package-lock.json`
**Depends on**: None
**Reuses**: Existing lockfile and `test:all` command
**Requirement**: MCPH-03
**Tests**: integration
**Gate**: `npm ci; npm run test:all; npm audit --package-lock-only`
**Commit**: `build(report): make dependency installation reproducible`

### T4: Pin Databricks upstream and document project artifacts

**What**: Resolve the known AI Dev Kit checkout to the reviewed full commit and document the exact per-project output set.
**Where**: `databricks-mcp/configurar_databricks.ps1`, `databricks-mcp/GUIA_DATABRICKS.md`, `databricks-mcp/tests/Installer.Tests.ps1`
**Depends on**: None
**Reuses**: Existing project root and upstream installer invocation
**Requirement**: MCPH-04
**Tests**: unit
**Gate**: `Invoke-Pester .\databricks-mcp\tests\Installer.Tests.ps1`
**Commit**: `fix(databricks): pin upstream installer revision`

## Results

| Task | Status | Evidence |
| --- | --- | --- |
| T1 | Done | Pester: 3 passed; TOML subsections preserved in temporary configs. |
| T2 | Done | Pester: 2 passed; default registration has no `az login` path. |
| T3 | Partial | Pester: 2 passed; `npm ci`, build, and npm audit passed with 0 vulnerabilities. `npm run test:all` is blocked because the checkout lacks `scripts/audit-skill-coverage.js` and other scripts declared by `package.json`. |
| T4 | Done | Pester: 3 passed; pinned v0.2.0 SHA and project-artifact declaration validated. |

## Validation Checks

| Task | Scope | Test co-location | Status |
| --- | --- | --- | --- |
| T1 | One merge behavior and its test | Pester regression in same commit | ✅ |
| T2 | One installer mode/pin behavior and its test | Pester regression in same commit | ✅ |
| T3 | One reproducible install behavior and existing integration suite | Lockfile and full suite in same commit | ✅ |
| T4 | One upstream-resolution behavior and its test | Pester regression in same commit | ✅ |

| Task | Depends on body | Execution plan | Status |
| --- | --- | --- | --- |
| T1 | None | Independent | ✅ |
| T2 | None | Independent | ✅ |
| T3 | None | Independent | ✅ |
| T4 | None | Independent; joins final validation | ✅ |
