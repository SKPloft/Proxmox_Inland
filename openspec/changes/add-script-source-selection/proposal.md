# Change: Add configurable script source endpoint

## Why
Internal scripts currently hardcode raw URLs, which makes switching between GitHub and Gitee brittle and spreads repository details across many files. A single, configurable raw-content base reduces duplication, improves reliability when a host is degraded, and enables UI-driven non-interactive execution.

## What Changes
- Introduce a single configurable base raw-content endpoint for all **internal** repo downloads (curl/wget/source), with support for GitHub and Gitee.
- Add interactive selection (provider/owner/repo/ref or full URL) before `start()` with a configurable input timeout (default 30s).
- Add immediate DNS/accessibility diagnostics for the selected source, reusing existing checks.
- Define non-interactive parameters so the web UI can pass source settings without prompts.
- Remove Gitea mirror workflow and UI toggles that hardcode alternate endpoints, replacing them with the single base endpoint.

## Impact
- Affected specs: `configure-script-source`, `configure-script-source-ui`.
- Affected code (expected): `misc/build.func`, `misc/install.func`, `misc/core.func`, internal `ct/*.sh`, `vm/*.sh`, `tools/*`, frontend install command UI (`frontend/src/app/scripts/_components/script-items/install-command.tsx`), and `.github/workflows/push-to-gitea.yaml`.
- External dependency note: ProxmoxVE-Local web UI lives in a separate repo; this proposal defines the parameter contract it should follow.
