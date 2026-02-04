# Change: Add UI source selection for script commands and links

## Why
The script runtime now supports a flexible `PHS_*` source configuration, but the web UI still exposes a GitHub/Gitea mirror toggle and hardcoded raw links. This disconnect forces users to edit commands manually and prevents a consistent, non-interactive source selection path.

## What Changes
- Replace GitHub/Gitea mirror tabs with a single Source configuration panel (Default, Repo URL, Provider tuple, Raw base).
- Derive and preview the canonical raw base endpoint in the UI, validate inputs, and fall back to the default base when inputs are invalid.
- Generate install commands with `PHS_NONINTERACTIVE=1` plus the appropriate `PHS_*` parameters for the selected mode.
- Drive the Links dropdown (Install Source, Update Source, Source Code) from the same source selection state.
- Remove mirror-specific UI copy and deprecate mirror-sync references in docs/JSON/workflows.

## Impact
- Affected specs: `configure-script-source-ui`.
- Affected code (expected): `frontend/src/app/scripts/_components/script-items/install-command.tsx`, `frontend/src/app/scripts/_components/script-items/buttons.tsx`, `frontend/src/app/scripts/_components/script-item.tsx`, plus a shared helper module for source derivation.
- Docs/JSON/workflows: `README.md`, `docs/DEV_MODE.md`, `docs/guides/UNATTENDED_DEPLOYMENTS.md`, `docs/contribution/*`, `docs/contribution/templates_ct/*`, `tools/copy-data/README.md`, `frontend/public/json/*.json`, `.github/workflows/push-to-gitea.yaml`.
- Validation: OpenSpec validation plus manual UI checks for command and link updates.
