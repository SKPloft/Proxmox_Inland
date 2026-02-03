## ADDED Requirements

### Requirement: Source Selection Inputs
The system SHALL accept script source configuration as either (provider, owner, repo, ref) or a full repo URL for supported providers (GitHub, Gitee) and derive a canonical base raw-content endpoint.

#### Scenario: Provider tuple input
- **WHEN** the user provides provider, owner, repo, and ref
- **THEN** the system builds the base endpoint using the provider-specific raw format

#### Scenario: Full URL input
- **WHEN** the user provides a supported full repository URL
- **THEN** the system parses it and derives the canonical base endpoint

### Requirement: Defaults and Prompting
The system SHALL default to the current repository base when no explicit source is provided and SHALL prompt for source selection before `start()` in interactive CT scripts. The prompt MUST support a configurable timeout with a default of 30 seconds; on timeout, the system MUST use the default base.

#### Scenario: Prompt timeout
- **WHEN** no source parameters are provided and the prompt times out
- **THEN** the system proceeds with the default base endpoint

#### Scenario: Non-interactive execution
- **WHEN** non-interactive parameters are provided
- **THEN** the system MUST skip prompts and use the provided source values

### Requirement: Source Diagnostics
The system SHALL run DNS/accessibility diagnostics immediately after source selection using the existing DNS resolution checks (unchanged) and a lightweight raw-file access check. If diagnostics fail, the system MUST warn the user and fall back to the default base endpoint.

#### Scenario: Diagnostics failure (interactive)
- **WHEN** DNS or access checks fail after the user confirms a custom source
- **THEN** the system displays a warning and switches to the default base endpoint

#### Scenario: Diagnostics success
- **WHEN** diagnostics succeed
- **THEN** the system continues without warning

### Requirement: Internal Downloads Use the Base Endpoint
All internal repo download commands (curl/wget/source) SHALL use the configured base raw endpoint. Third‑party URLs and non-command references (license links, documentation examples, comments) MUST remain unchanged.

#### Scenario: Internal file fetch
- **WHEN** a script fetches an internal file such as `misc/core.func`
- **THEN** it uses the configured base endpoint plus the internal path
