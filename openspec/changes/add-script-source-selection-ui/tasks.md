## 1. Implementation
- [ ] 1.1 Add a shared source-derivation helper (normalize trailing slash, parse repo URL, build provider tuple base, validation errors).
- [ ] 1.2 Lift source configuration state into `frontend/src/app/scripts/_components/script-item.tsx` and pass it to `InstallCommand` and `Buttons`.
- [ ] 1.3 Update `InstallCommand`:
  - Replace GitHub/Gitea tabs with a single Source configuration panel (Default, Repo URL, Provider tuple, Raw base).
  - Show derived base preview and inline validation errors.
  - Generate commands with `PHS_NONINTERACTIVE=1` and mode-specific `PHS_*` parameters.
  - Remove mirror-specific helper text.
- [ ] 1.4 Update `Buttons` to build Install/Update/Source links from the derived base and to indicate fallback when inputs are invalid.
- [ ] 1.5 Update docs/JSON command examples to include `PHS_NONINTERACTIVE=1` and remove mirror references:
  - `README.md`
  - `docs/DEV_MODE.md`, `docs/guides/UNATTENDED_DEPLOYMENTS.md`
  - `docs/contribution/*`, `docs/contribution/templates_ct/*`
  - `tools/copy-data/README.md`
  - `frontend/public/json/*.json`
- [ ] 1.6 Remove `.github/workflows/push-to-gitea.yaml` if mirror sync is no longer required.

## 2. Validation
- [ ] 2.1 Run `openspec validate add-script-source-selection-ui --strict` locally.
- [ ] 2.2 Manual UI check: source selection updates command and links; default mode keeps default base; invalid input shows error + fallback; copy button still works.
- [ ] 2.3 Spot-check docs/JSON for updated `PHS_*` parameters and removal of mirror references.
