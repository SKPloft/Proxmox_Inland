## ADDED Requirements

### Requirement: Source Configuration Modes
The web UI SHALL provide a single source configuration with mutually exclusive modes: Default (current repository), Repo URL, Provider tuple, and Raw base. The UI MUST default to the current repository on initial render and MUST NOT present mirror-specific GitHub/Gitea toggles. Switching modes SHALL clear inputs from other modes to prevent mixed state.

#### Scenario: Default mode
- **WHEN** the user opens a script item without selecting a source
- **THEN** the UI shows Default mode and uses the current repository base endpoint

#### Scenario: Mode switching
- **WHEN** the user switches from Repo URL mode to Provider tuple mode
- **THEN** the repo URL input is cleared and provider tuple inputs become active

### Requirement: Derived Base Preview and Validation
The UI SHALL derive a canonical raw base endpoint from the selected mode (GitHub/Gitee formats) and normalize it to a single trailing slash. The derived base MUST be displayed read-only and used for command/link generation. If inputs are incomplete or invalid, the UI SHALL show an inline error and fall back to the default base for commands and links.

#### Scenario: Derived base preview
- **WHEN** the user enters a valid GitHub repo URL
- **THEN** the UI displays the corresponding raw base endpoint with a trailing slash

#### Scenario: Invalid input fallback
- **WHEN** the user enters an unsupported or malformed repo URL
- **THEN** the UI shows an error and uses the default base endpoint for commands and links

### Requirement: Non-Interactive Command Generation
The UI SHALL generate install commands that always include `PHS_NONINTERACTIVE=1`. When Default mode is selected, the command MUST NOT include any additional `PHS_*` source parameters. When a custom mode is selected, the command MUST include only the matching parameters and MUST exclude other mode fields.

#### Scenario: Default command
- **WHEN** the user leaves the source in Default mode
- **THEN** the generated command includes `PHS_NONINTERACTIVE=1` and no other `PHS_*` parameters

#### Scenario: Raw base selection
- **WHEN** the user provides a raw base directly
- **THEN** the generated command includes `PHS_NONINTERACTIVE=1` and `PHS_RAW_BASE=<value>` only

#### Scenario: Repo URL selection
- **WHEN** the user provides a full repository URL
- **THEN** the generated command includes `PHS_NONINTERACTIVE=1` and `PHS_REPO_URL=<value>` only

#### Scenario: Provider tuple selection
- **WHEN** the user provides provider, owner, repo, and ref
- **THEN** the generated command includes `PHS_NONINTERACTIVE=1`, `PHS_REPO_PROVIDER`, `PHS_REPO_OWNER`, `PHS_REPO_NAME`, and `PHS_REPO_REF` only

### Requirement: Source Links Reflect Selection
The UI SHALL render internal script source links (Install Source, Update Source, Source Code) using the derived base endpoint for the current selection. The path mapping SHALL follow the script type (ct/vm/pve/addon/turnkey/install/update). If the selection is invalid, links SHALL use the default base and indicate the fallback.

#### Scenario: Links updated
- **WHEN** the user selects a custom source
- **THEN** install/update/source links use the selected base endpoint and mapped path

#### Scenario: Invalid selection fallback
- **WHEN** the selected source inputs are invalid
- **THEN** links use the default base endpoint and the UI indicates a fallback state

### Requirement: Shared Source State
The UI SHALL share the same source configuration between install commands and link rendering for a given script item so that both reflect the same selection.

#### Scenario: Shared state
- **WHEN** the user changes the source selection
- **THEN** the install command and links update together to the same base endpoint
