## ADDED Requirements

### Requirement: Source Selection Inputs
The system SHALL accept script source configuration as either a direct raw base (`PHS_RAW_BASE`), a full repo URL (`PHS_REPO_URL`), or a provider tuple (`PHS_REPO_PROVIDER`, `PHS_REPO_OWNER`, `PHS_REPO_NAME`, `PHS_REPO_REF`) for supported providers (GitHub, Gitee), and derive a canonical base raw-content endpoint. The system SHALL normalize the resolved base to ensure a single trailing slash and SHALL export the final value in `PHS_RAW_BASE` for downstream downloads.

#### Scenario: Provider tuple input
- **WHEN** the user provides provider, owner, repo, and ref
- **THEN** the system builds the base endpoint using the provider-specific raw format

#### Scenario: Full URL input
- **WHEN** the user provides a supported full repository URL
- **THEN** the system parses it and derives the canonical base endpoint

#### Scenario: Full URL with ref
- **WHEN** the user provides a repository URL that includes `/tree/<ref>`
- **THEN** the system uses that ref when building the base endpoint

#### Scenario: Raw base override
- **WHEN** `PHS_RAW_BASE` is provided
- **THEN** the system uses it directly without further parsing

#### Scenario: Input precedence
- **WHEN** `PHS_RAW_BASE` and provider tuple inputs are both set
- **THEN** `PHS_RAW_BASE` takes precedence

#### Scenario: URL precedence
- **WHEN** `PHS_REPO_URL` and provider tuple inputs are both set
- **THEN** `PHS_REPO_URL` takes precedence

#### Scenario: Raw base normalization
- **WHEN** `PHS_RAW_BASE` is provided without a trailing slash
- **THEN** the system normalizes it to include a single trailing slash

### Requirement: Input Validation and Fallback
If the provided source inputs are unsupported or unparseable, the system SHALL warn the user and fall back to the default base endpoint. The system SHALL avoid prompting in non-interactive or silent modes.

#### Scenario: Unsupported provider
- **WHEN** `PHS_REPO_PROVIDER` is not GitHub or Gitee
- **THEN** the system warns and falls back to the default base endpoint

#### Scenario: Unparseable URL
- **WHEN** `PHS_REPO_URL` does not match a supported GitHub or Gitee URL format
- **THEN** the system warns and falls back to the default base endpoint

### Requirement: Defaults and Prompting
The system SHALL default to the current repository base when no explicit source is provided and SHALL prompt for source selection before `start()` in interactive CT scripts. The prompt MUST support a configurable timeout with a default of 30 seconds via `PHS_SOURCE_TIMEOUT`; on timeout, the system MUST use the default base. The system MUST skip prompts when `PHS_NONINTERACTIVE=1` or `PHS_SILENT=1`.

#### Scenario: Prompt timeout
- **WHEN** no source parameters are provided and the prompt times out
- **THEN** the system proceeds with the default base endpoint

#### Scenario: Custom prompt timeout
- **WHEN** `PHS_SOURCE_TIMEOUT` is set
- **THEN** the prompt uses that timeout value (in seconds)

#### Scenario: Non-interactive execution
- **WHEN** non-interactive parameters are provided
- **THEN** the system MUST skip prompts and use the provided source values

#### Scenario: Silent mode skip
- **WHEN** `PHS_SILENT=1`
- **THEN** the system MUST skip prompts and use the provided or default base endpoint

### Requirement: Source Diagnostics
The system SHALL run DNS/accessibility diagnostics immediately after source selection using the existing DNS resolution checks (unchanged) and a lightweight raw-file access check. If diagnostics fail, the system MUST warn the user and fall back to the default base endpoint.

#### Scenario: Diagnostics failure (interactive)
- **WHEN** DNS or access checks fail after the user confirms a custom source
- **THEN** the system displays a warning and switches to the default base endpoint

#### Scenario: Diagnostics success
- **WHEN** diagnostics succeed
- **THEN** the system continues without warning

### Requirement: Internal Downloads Use the Base Endpoint
All internal repo download commands (curl/wget/source) that reference repository paths (`misc/`, `ct/`, `vm/`, `install/`, `tools/`, `headers/`) SHALL use the configured base raw endpoint. Third-party URLs MUST remain unchanged. Comment-only references should not be mass-updated except where documentation explicitly describes the new parameters.

#### Scenario: Entry-point source
- **WHEN** a ct or vm script sources `misc/build.func` or `misc/api.func`
- **THEN** it uses the configured base endpoint plus the internal path

#### Scenario: Internal self-update fetch
- **WHEN** a tool or addon uses an internal update command (for example, re-fetching itself)
- **THEN** it uses the configured base endpoint plus the internal path

#### Scenario: Internal file fetch
- **WHEN** a script fetches an internal file such as `misc/core.func`
- **THEN** it uses the configured base endpoint plus the internal path
