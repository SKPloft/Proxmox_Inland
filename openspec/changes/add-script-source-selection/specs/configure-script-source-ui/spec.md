## ADDED Requirements

### Requirement: UI Source Configuration
The web UI SHALL provide a single source configuration for internal script downloads, allowing users to specify provider/owner/repo/ref or a full repo URL. The UI MUST default to the current repository and MUST NOT present mirror-specific toggles that hardcode alternate endpoints.

#### Scenario: Default source
- **WHEN** the user does not provide any source configuration
- **THEN** the UI uses the current repository base endpoint

#### Scenario: Custom source
- **WHEN** the user provides provider/owner/repo/ref or a full URL
- **THEN** the UI reflects the derived base endpoint as the active source

### Requirement: Non-Interactive Parameter Passing
The web UI SHALL generate commands or execution parameters that pass the source configuration to scripts in a non-interactive form, enabling scripts to run without prompts.

#### Scenario: Custom parameters passed
- **WHEN** the user specifies a custom source
- **THEN** the generated command includes the non-interactive source parameters

#### Scenario: No custom parameters
- **WHEN** the user uses the default source
- **THEN** the generated command runs without additional source parameters
