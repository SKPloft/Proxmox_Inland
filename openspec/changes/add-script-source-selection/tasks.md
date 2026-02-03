## 1. Implementation
- [ ] 1.1 Add repo-source configuration parsing/normalization and diagnostics helpers in shared functions.
- [ ] 1.2 Integrate prompts (timeout 30s default) before `start()` and honor non-interactive parameters.
- [ ] 1.3 Replace internal repo curl/wget/source usages with the base endpoint variable (exclude license/docs/comment-only lines).
- [ ] 1.4 Update frontend install-command UI to use a single base endpoint and emit non-interactive parameters.
- [ ] 1.5 Remove the Gitea sync workflow and any mirror-specific UI messaging.
- [ ] 1.6 Document the new parameters and default behavior.

## 2. Validation
- [ ] 2.1 Run a sample CT script with defaults (interactive) and confirm no prompt timeout issues.
- [ ] 2.2 Run a sample CT script with non-interactive parameters (e.g., env vars) and confirm no prompts.
- [ ] 2.3 Verify DNS/accessibility failure path displays the manual-check warning.
