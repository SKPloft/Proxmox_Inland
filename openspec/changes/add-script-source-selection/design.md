## Context
Internal scripts currently embed raw URLs for repo content (Gitee in this fork), making repo switching difficult and inconsistent. The website UI still exposes a GitHub/Gitea mirror toggle, but UI changes are handled in a separate proposal.

## Goals / Non-Goals
- Goals:
  - Provide a single base raw-content endpoint for internal script downloads.
  - Allow selection via provider/owner/repo/ref, full repo URL, or direct raw base.
  - Prompt interactively before `start()` with a default 30s input timeout in CT flows.
  - Run DNS/accessibility checks immediately after selection and warn on failures.
  - Support non-interactive execution by defining a clear `PHS_*` parameter contract.
  - Cover entrypoint sourcing for ct/vm/tools scripts and internal self-update commands.
- Non-Goals:
  - Do not rewrite third-party upstream URLs.
  - Do not change license/documentation references unless they are command examples describing how to run scripts.
  - Do not add providers beyond GitHub and Gitee in this change.
  - Do not change the web UI or documentation in this proposal.

## Decisions
- **Base endpoint format**: Canonicalize to `PHS_RAW_BASE` with a trailing slash.
  - GitHub: `https://raw.githubusercontent.com/<owner>/<repo>/<ref>/`
  - Gitee: `https://gitee.com/<owner>/<repo>/raw/<ref>/`
- **Default base**: The repo's current raw base (Gitee for this fork) when no override is provided.
- **Inputs**:
  - `PHS_RAW_BASE` (full raw base) takes priority.
  - `PHS_REPO_URL` (full repo URL) is parsed to derive `PHS_RAW_BASE`.
  - Provider tuple: `PHS_REPO_PROVIDER`, `PHS_REPO_OWNER`, `PHS_REPO_NAME`, `PHS_REPO_REF`.
- **Precedence**: `PHS_RAW_BASE` > `PHS_REPO_URL` > provider tuple > interactive prompt > default base.
- **Interactive prompts**: Use whiptail (with timeout) when available; fall back to `read -t` for headless usage. Prompt only in build.func CT flows and only when interactive (skip when `PHS_NONINTERACTIVE=1` or `PHS_SILENT=1`). Timeout defaults to 30s via `PHS_SOURCE_TIMEOUT` and uses the current repo base.
- **Diagnostics**: Reuse the existing DNS resolution pattern (getent + ok/fail). Add a lightweight access check to a known internal file (e.g., `${PHS_RAW_BASE}misc/core.func`). On failure, warn and fall back to the default base. Do not change network_check behavior inside install/alpine scripts.
- **External parameter contract**: Define environment variables (`PHS_REPO_PROVIDER`, `PHS_REPO_OWNER`, `PHS_REPO_NAME`, `PHS_REPO_REF`, `PHS_REPO_URL`, `PHS_RAW_BASE`, `PHS_NONINTERACTIVE`) for external callers. UI usage is handled in a separate proposal.
- **Scope boundary**: Replace executable internal fetches in `ct/`, `vm/`, `tools/`, `misc/`, and `install/` paths; leave comment-only references alone except where docs/examples explicitly describe how to run scripts.

## Risks / Trade-offs
- **Bootstrap limitation**: The initial script fetch still depends on the URL used to invoke it; mitigated by allowing `PHS_RAW_BASE` overrides at the entrypoint and by keeping prompts quick.
- **User friction**: Adding prompts may slow interactive flows; mitigated with a short timeout and defaulting to current repo.
- **Large surface area**: Many scripts contain hardcoded internal fetches; mitigate with scripted replacement and a clear allowlist.

## Migration Plan
1. Introduce base endpoint configuration and diagnostics in shared functions.
2. Update internal download commands (misc libs, ct/vm/tools entrypoints, self-update paths) to use `PHS_RAW_BASE`.

## Open Questions
- None.
