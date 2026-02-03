## Context
Internal scripts currently embed raw URLs for repo content (mostly Gitee) and the website UI offers a GitHub/Gitea toggle. This spreads source logic across many files and makes repo switching hard. The change must keep third‑party URLs intact and only affect internal repo downloads.

## Goals / Non-Goals
- Goals:
  - Provide a single base raw-content endpoint for internal script downloads.
  - Allow selection via provider/owner/repo/ref or a full repo URL.
  - Prompt interactively before `start()` with a default 30s input timeout.
  - Run DNS/accessibility checks immediately after selection and warn on failures.
  - Support non-interactive execution by passing parameters from a UI.
  - Remove Gitea mirror workflows and UI toggles that hardcode alternate endpoints.
- Non-Goals:
  - Do not rewrite third‑party upstream URLs.
  - Do not change license/documentation references or non-command examples.
  - Do not add providers beyond GitHub and Gitee in this change.

## Decisions
- **Base endpoint format**: Canonicalize to `PHS_RAW_BASE` of the form:
  - GitHub: `https://raw.githubusercontent.com/<owner>/<repo>/<ref>/`
  - Gitee: `https://gitee.com/<owner>/<repo>/raw/<ref>/`
- **Inputs**: Accept either (provider, owner, repo, ref) **or** a full repo URL; normalize to the canonical base.
- **Precedence**: Non-interactive parameters take precedence; interactive prompts only run when values are unset.
- **Interactive prompts**: Use whiptail (with timeout) when available; fall back to `read -t` for headless usage. Timeout defaults to 30s and uses the current repo base.
- **Diagnostics**: Reuse the existing DNS resolution pattern from `misc/install.func` (do not change its logic) and add a lightweight access check to a known internal file (e.g., `misc/core.func`). On failure, display a warning and fall back to the default base endpoint.
- **UI contract**: Define environment variables (e.g., `PHS_REPO_PROVIDER`, `PHS_REPO_OWNER`, `PHS_REPO_NAME`, `PHS_REPO_REF`, `PHS_REPO_URL`, `PHS_NONINTERACTIVE`) so any UI can pass settings to scripts without prompts.

## Risks / Trade-offs
- **Bootstrap limitation**: The very first script fetch still requires a reachable source; mitigated by allowing local execution (e.g., PVEScripts-Local) to select the base before additional downloads.
- **User friction**: Adding prompts may slow interactive flows; mitigated with a short timeout and defaulting to current repo.
- **Cross-repo coordination**: ProxmoxVE-Local UI changes are outside this repo; mitigated by defining a clear parameter contract here.

## Migration Plan
1. Introduce base endpoint configuration and diagnostics in shared functions.
2. Update internal download commands to use the base endpoint variable.
3. Update frontend install-command UI to a single configurable source and remove Gitea toggle.
4. Remove the Gitea sync workflow.

## Open Questions
- None.
