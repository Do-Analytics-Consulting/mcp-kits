# MCP Installer Hardening Specification

## Problem Statement

The MCP kit installers currently make installation outcomes dependent on mutable
upstream state and can alter more user configuration or identity state than a
user explicitly requested. This hardening keeps each installer focused on its
declared scope while making its inputs reproducible and verifiable.

## Goals

- [ ] Preserve unrelated and nested Codex TOML configuration when updating the Power BI Modeling server.
- [ ] Require an explicit command for Fabric authentication and use one reviewed Fabric MCP version.
- [ ] Install the vendored Power BI Report server exactly from its lockfile and remove reported npm vulnerabilities.
- [ ] Run the Databricks installer from a reviewed, immutable AI Dev Kit ref and document project-scoped artifacts.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Authentication against Fabric or Databricks | This change must not use credentials or login. |
| Production changes | Installers are changed and tested locally only. |
| Rewriting every kit's TOML writer | Only the requested Modeling behavior is changed. |
| Automated upstream updates | Pin bumps require a reviewed pull request. |

---

## User Stories

### P1: Preserve Codex server subsections

**User Story**: As a Codex user, I want the Modeling installer to update only
its server fields so that my existing server subsections and other settings
survive a re-run.

**Acceptance Criteria**:

1. WHEN `config.toml` contains `[mcp_servers.powerbi-modeling-mcp.<subsection>]` THEN the installer SHALL preserve that subsection and its contents.
2. WHEN the main Modeling server section exists THEN the installer SHALL replace only its direct `command` and `args` fields.
3. WHEN only a Modeling server subsection exists THEN the installer SHALL place a valid main server section before it.

**Independent Test**: Run the isolated TOML regression test on a temporary config containing another server and a Modeling subsection.

### P1: Make Fabric registration explicit and pinned

**User Story**: As a Fabric user, I want registration to avoid implicit identity actions and mutable package resolution so that I control login and receive repeatable wiring.

**Acceptance Criteria**:

1. WHEN the installer runs without a mode switch THEN it SHALL register the Fabric MCP without invoking `az login` or acquiring a token.
2. WHEN run with `-Preflight` THEN it SHALL validate prerequisites and existing Fabric authentication without starting login.
3. WHEN run with `-Login` THEN it SHALL perform the explicit interactive login and validate the resulting Fabric token without changing MCP configuration.
4. WHEN configuration is written THEN it SHALL reference `@microsoft/fabric-mcp@1.4.0`, never `@latest`.

**Independent Test**: Parse the installer and assert the explicit mode guards and pinned package appear in both JSON and Codex writers.

### P1: Reproduce and secure Report dependencies

**User Story**: As a kit operator, I want Power BI Report installation to use its committed dependency graph and a clean audit so that builds are reproducible and do not install known vulnerable packages.

**Acceptance Criteria**:

1. WHEN the Report installer installs dependencies THEN it SHALL run `npm ci` from the repository containing `package-lock.json`.
2. WHEN the committed lockfile is audited THEN npm SHALL report zero vulnerabilities.
3. WHEN dependencies are installed from scratch THEN the build and existing test suite SHALL complete.

**Independent Test**: Run `npm ci`, `npm run test:all`, and `npm audit --package-lock-only`.

### P1: Pin Databricks upstream and declare artifacts

**User Story**: As a Databricks project maintainer, I want the kit to use a fixed upstream revision and enumerate every project artifact it may create so that setup is reviewable and project isolation remains clear.

**Acceptance Criteria**:

1. WHEN the AI Dev Kit is acquired or refreshed THEN the installer SHALL check out the fixed `v0.2.0` commit `2d83988712cb87a782e136c0abe3df421156af2c`.
2. WHEN the installer runs THEN it SHALL not use `git pull` or a floating branch to obtain its upstream source.
3. WHEN users read the kit guidance THEN it SHALL list the per-project artifacts and state which tool configurations are intentionally not written.

**Independent Test**: Parse the installer and documentation for the pinned commit, absent floating update, and complete artifact declaration.

## Edge Cases

- WHEN the Codex parent directory does not exist THEN the Modeling installer SHALL continue to leave Codex configuration untouched.
- WHEN Fabric CLI is missing during registration THEN registration SHALL not install CLI or start login; it SHALL direct the user to `-Preflight -InstallAzureCli`.
- WHEN a locally cached AI Dev Kit is at another ref THEN the Databricks installer SHALL reset only that known checkout to the fixed ref before invoking upstream code.
- WHEN an upstream pin cannot be fetched THEN the installer SHALL fail and report the upstream issue rather than selecting a different ref.

## Requirement Traceability

| Requirement ID | Story | Status |
| --- | --- | --- |
| MCPH-01 | Preserve Codex server subsections | Verified |
| MCPH-02 | Make Fabric registration explicit and pinned | Verified |
| MCPH-03 | Reproduce and secure Report dependencies | Partial: upstream test scripts missing |
| MCPH-04 | Pin Databricks upstream and declare artifacts | Verified |
