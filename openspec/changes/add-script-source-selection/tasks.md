## 1. Implementation
- [ ] 1.1 Add source selection normalization helpers (parse `PHS_RAW_BASE` / `PHS_REPO_URL` / tuple, apply precedence, normalize trailing slash) and expose `PHS_RAW_BASE` + selected provider.
- [ ] 1.2 Integrate selection + diagnostics in build.func start flow (prompt with timeout, skip in non-interactive or `PHS_SILENT`, validate base with DNS + lightweight access check, fall back on failure).
- [ ] 1.3 Update shared misc libs and internal fetch points to use `PHS_RAW_BASE` (`build.func`, `install.func`, `alpine-install.func`, `api.func`, `core.func` header fetches, install script launch points).
- [ ] 1.4 Update entrypoint scripts to honor `PHS_RAW_BASE` for internal sourcing (`ct/*.sh` -> `misc/build.func`, `vm/*.sh` -> `misc/api.func`, `tools/**/*.sh` -> `misc/core/tools/error_handler`) and update self-update commands to use `PHS_RAW_BASE` (tools/addon update fetches, `/usr/bin/update` in install/alpine).
- [ ] 1.5 Update frontend UI: replace GitHub/Gitea tabs with a single source config, emit `PHS_*` params in install commands, and update source links (buttons) to use the selected base.
- [ ] 1.6 Remove the Gitea sync workflow and mirror-specific UI copy.
- [ ] 1.7 Document the new parameters and defaults in docs (build.func env var reference, configuration reference, contribution templates/guides).
- [ ] 1.8 Update docs and JSON command examples that embed raw URLs to include the new `PHS_*` parameters.

## 2. Validation
- [ ] 2.1 Run `openspec validate add-script-source-selection --strict` locally.
- [ ] 2.2 Run a CT script interactively on the Proxmox VE host and confirm the prompt/timeout uses the default base and diagnostics fallback works.
- [ ] 2.3 Run a CT script with non-interactive parameters (`PHS_NONINTERACTIVE=1` and `PHS_REPO_*` or `PHS_RAW_BASE`) on the Proxmox VE host and confirm no prompt.
- [ ] 2.4 Run a VM or tools script with `PHS_RAW_BASE` override on the Proxmox VE host and confirm it sources `misc/api.func` or `misc/core.func` from the selected base.
- [ ] 2.5 Verify UI-generated command includes `PHS_*` parameters and source links match the selection.
- [ ] 2.6 Spot-check doc/JSON command examples to ensure they include the new `PHS_*` parameters.
