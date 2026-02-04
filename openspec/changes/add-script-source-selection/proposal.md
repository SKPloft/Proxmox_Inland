# Change: Add configurable script source endpoint

## Why
Internal scripts and docs currently hardcode the Gitee raw base, while the web UI still offers a GitHub/Gitea mirror toggle. Switching sources requires editing many files, and the UI cannot pass a consistent non-interactive source to scripts. A single, configurable raw-content base reduces duplication, improves reliability when a host is degraded, and enables UI-driven non-interactive execution.

## What Changes
- Introduce a single canonical raw-content base (`PHS_RAW_BASE`) for all **internal** repo downloads (curl/wget/source), derived from either a provider/owner/repo/ref tuple or a full repo URL (GitHub, Gitee).
- Add interactive source selection (with a configurable timeout, default 30s) before `start()` in interactive CT flows; skip prompts when non-interactive parameters are provided.
- Add immediate DNS/accessibility diagnostics for the selected source and fall back to the default base on failure.
- Update internal script fetches (misc libs, ct/vm/tools entrypoints, self-update commands) to use `PHS_RAW_BASE`.
- Define the non-interactive parameter contract (`PHS_*`) for external callers (UI/automation) without implementing UI changes in this proposal.

## Impact
- Affected specs: `configure-script-source`.
- Affected code (expected): `misc/{build,install,alpine-install,api,core}.func`, `ct/*.sh`, `vm/*.sh`, `tools/**/*.sh` (including addon self-update commands), and install script launch points in `build.func` / `install.func`.
- Validation: OpenSpec validation runs locally; runtime script checks run on the Proxmox VE host via SSH.
- External dependency note: ProxmoxVE-Local UI is separate; UI and docs changes are tracked in `add-script-source-selection-ui`.
