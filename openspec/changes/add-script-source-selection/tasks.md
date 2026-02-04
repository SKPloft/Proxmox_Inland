## 1. Implementation
- [x] 1.1 Add raw-base resolution helpers in `misc/build.func`:
  - Define defaults (provider/owner/repo/ref and default base).
  - Implement helpers to normalize a base (single trailing slash), build a base from provider tuple, parse GitHub/Gitee repo URLs, and apply precedence.
  - Export the resolved `PHS_RAW_BASE` and the selected provider (if exposed), and honor `PHS_SOURCE_TIMEOUT` defaulting to 30.
- [x] 1.2 Insert source selection + diagnostics hook in `misc/build.func` before `start()`:
  - Prompt only for interactive CT flows (skip when `PHS_NONINTERACTIVE=1` or `PHS_SILENT=1`).
  - Use whiptail with timeout (fallback to `read -t`).
  - Run DNS + lightweight access check against `${PHS_RAW_BASE}misc/core.func`; warn and fall back to default base on failure.
- [x] 1.3 Replace hardcoded internal raw URLs in shared libs:
  - `misc/build.func`: api/core/error_handler/tools.func sources; `FUNCTIONS_FILE_PATH` assignments; install script `lxc-attach` URL; debug `pct exec` source of `misc/install.func`.
  - `misc/core.func`: `silent()` fallback source of `misc/error_handler.func`; `get_header()` header URL.
  - `misc/install.func` and `misc/alpine-install.func`: initial core/error_handler/tools sources; `/usr/bin/update` command string (include `PHS_RAW_BASE`).
- [x] 1.4 Update entrypoint scripts to bootstrap `PHS_RAW_BASE` and use it for initial source:
  - `ct/*.sh` → `misc/build.func`
  - `vm/*.sh` → `misc/api.func`
  - `tools/addon/*.sh` and `tools/pve/pve-privilege-converter.sh` → `misc/core.func`, `misc/tools.func`, `misc/error_handler.func`
- [x] 1.5 Update internal self-update/cron fetches to use `PHS_RAW_BASE`:
  - `tools/addon/*.sh` update-mode curl lines.
  - `tools/pve/cron-update-lxcs.sh` cron command for `update-lxcs-cron.sh`.
  - `install/daemonsync-install.sh`, `install/mysql-install.sh`, `install/navidrome-install.sh` internal addon fetches.

## 2. Validation
- [ ] 2.1 Run `openspec validate add-script-source-selection --strict` locally.
- [ ] 2.2 Run a CT script interactively on the Proxmox VE host and confirm the prompt/timeout uses the default base and diagnostics fallback works.
- [ ] 2.3 Run a CT script with non-interactive parameters (`PHS_NONINTERACTIVE=1` and `PHS_REPO_*` or `PHS_RAW_BASE`) on the Proxmox VE host and confirm no prompt.
- [ ] 2.4 Run a VM or tools script with `PHS_RAW_BASE` override on the Proxmox VE host and confirm it sources `misc/api.func` or `misc/core.func` from the selected base.
