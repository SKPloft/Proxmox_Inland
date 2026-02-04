## Context
The current UI uses GitHub/Gitea tabs and hardcoded raw links. Scripts now accept a flexible `PHS_*` source configuration, so the UI needs a unified source selector that drives install commands and source links consistently.

## Goals / Non-Goals
- Goals:
  - Provide a single source configuration panel with clear, mutually exclusive modes.
  - Derive and preview the raw base endpoint in the UI.
  - Always generate non-interactive commands with correct `PHS_*` parameters.
  - Ensure Links dropdown uses the same selected source.
  - Remove mirror-specific UI copy and docs/workflow references tied to the old toggle.
- Non-Goals:
  - No new backend/API changes.
  - No new source providers beyond GitHub/Gitee.
  - No global theme overhaul; reuse existing UI primitives.

## UX Guidance (ui-ux-pro-max)
- Favor a compact, data-dense layout with minimal padding to keep the “How to install” panel readable.
- Use clear, technical typography for raw URLs (monospace styling on the derived base preview).
- Avoid emoji icons; continue using Lucide icons already in the UI.
- Provide visible focus/hover states and keep transitions within 150–300ms.

## State Model
- `SourceMode`: `default | repo_url | provider | raw_base`.
- `SourceConfig` fields:
  - `provider` (github | gitee)
  - `owner`, `repo`, `ref`
  - `repoUrl`
  - `rawBase`
- `DerivedSource`:
  - `base`: canonical raw base with trailing slash
  - `isValid`: boolean
  - `error`: optional message

## Derivation Logic
- Default base uses the current repository (same as existing raw URL format).
- `raw_base` mode: normalize to a single trailing slash.
- `repo_url` mode: parse GitHub/Gitee URLs (including `/tree/<ref>`), derive raw base, and normalize.
- `provider` mode: build raw base from provider tuple and normalize.
- If invalid, display inline error and fall back to default base for commands/links.

## Command Generation
- Always include `PHS_NONINTERACTIVE=1` for UI-generated commands.
- Default mode adds no other `PHS_*` parameters.
- Custom modes include only the matching parameters (raw base vs repo URL vs provider tuple).
- Commands should be shell-safe (quote values with spaces or special characters).

## Link Generation
- Use the derived base to build install/update/source links with the same path mapping as today.
- If the selection is invalid, links use the default base and display a fallback indicator.

## Component Wiring
- Lift source configuration state to `ScriptItem` so `InstallCommand` and `Buttons` share it.
- `InstallCommand` owns the source configuration UI and emits updates to the parent.
- `Buttons` consumes the derived base to build URLs.

## Docs/JSON/Workflow Cleanup
- Update command examples to include `PHS_NONINTERACTIVE=1` and the relevant `PHS_*` parameters.
- Remove mirror-specific references and the mirror sync workflow if still present.
