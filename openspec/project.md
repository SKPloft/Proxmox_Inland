# Project Context

## Purpose
Proxmox VE Helper-Scripts is a community-maintained collection of automation scripts that simplify Proxmox VE setup and management. The repository provides:
- One-command LXC container creation and app installation scripts
- VM provisioning scripts for common images
- Host maintenance and utility tools
- A web frontend and API that catalog scripts and metadata

## Tech Stack
- Bash (primary scripting language)
- Proxmox VE host tooling (pct/qm/pvesh/pvesm)
- Debian-based containers and package management (apt); Alpine used for some images
- Go (api/)
- Frontend: Next.js 15, React 19, TypeScript, Tailwind CSS (frontend/)
- JSON metadata for the website (frontend/public/json)

## Project Conventions

### Code Style
- Follow `.editorconfig` (2-space indent, LF, max line length 120, final newline).
- Scripts use `#!/usr/bin/env bash` and are based on the templates in:
  - `docs/contribution/templates_ct/`
  - `docs/contribution/templates_install/`
  - `docs/contribution/templates_json/`
- Prefer shared helper functions from `misc/*.func` (logging, error handling, prompts).
- Keep scripts consistent with coding standards in `docs/contribution/CONTRIBUTING.md`.

### Architecture Patterns
- `ct/*.sh` scripts orchestrate container creation and call shared workflows in `misc/build.func` and `misc/install.func`.
- `install/*-install.sh` scripts run inside the container to install/configure the target app.
- `vm/*.sh` scripts provision VMs; `tools/` scripts target host maintenance tasks.
- Shared libraries live in `misc/` (e.g., `core.func`, `tools.func`, `error_handler.func`).
- Configuration defaults and variable precedence are documented in `docs/TECHNICAL_REFERENCE.md`.
- The frontend consumes JSON metadata from `frontend/public/json`; the Go API in `api/` provides data-collection endpoints backed by MongoDB.

### Testing Strategy
- Primary validation is manual execution on a Proxmox VE test node.
- Use `VERBOSE=yes` when debugging scripts.
- CI workflows perform lint/format checks and script validation (see `.github/workflows/`).

### Git Workflow
- Use feature branches (e.g., `feature/my-feature`) and rebase onto `upstream/main`.
- Commit messages follow conventional prefixes such as `feat:`, `fix:`, `chore:`.
- For contributions, avoid committing temporary local changes to `misc/build.func` and `misc/install.func` used for fork testing (see `docs/contribution/CONTRIBUTING.md`).
- Follow the full contribution process in `docs/contribution/README.md`.

## Domain Context
- Proxmox VE virtualization (LXC and QEMU/KVM VMs), storage pools, and network configuration.
- Scripts automate installation of self-hosted applications and related services.
- Strong emphasis on safe defaults, clear prompts, and recoverable failure modes.

## Important Constraints
- Target Proxmox VE 8.4.x/9.x on Debian-based hosts.
- Scripts typically run as root on the Proxmox host and require network access.
- Keep behavior compatible with existing helper functions and configuration defaults.

## External Dependencies
- Proxmox VE CLI tools (`pct`, `qm`, `pvesh`, `pvesm`) and standard Linux utilities.
- Package managers (apt/apk), curl/wget, systemd tools, and whiptail for interactive UI.
- Remote helper sources referenced in `misc/build.func` and `misc/install.func`.
- Frontend build tooling (Node.js, Next.js, TypeScript).
