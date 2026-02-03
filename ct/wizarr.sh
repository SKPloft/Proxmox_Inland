#!/usr/bin/env bash
PHS_RAW_BASE="${PHS_RAW_BASE:-}"
if [[ -z "$PHS_RAW_BASE" ]]; then
  if [[ -n "${PHS_REPO_URL:-}" ]]; then
    if [[ "$PHS_REPO_URL" =~ ^https?://(www\.)?github\.com/([^/]+)/([^/]+)(/.*)?$ ]]; then
      PHS_REPO_PROVIDER="github"
      PHS_REPO_OWNER="${BASH_REMATCH[2]}"
      PHS_REPO_NAME="${BASH_REMATCH[3]%.git}"
      PHS_REPO_PATH="${BASH_REMATCH[4]}"
    elif [[ "$PHS_REPO_URL" =~ ^https?://(www\.)?gitee\.com/([^/]+)/([^/]+)(/.*)?$ ]]; then
      PHS_REPO_PROVIDER="gitee"
      PHS_REPO_OWNER="${BASH_REMATCH[2]}"
      PHS_REPO_NAME="${BASH_REMATCH[3]%.git}"
      PHS_REPO_PATH="${BASH_REMATCH[4]}"
    fi
    if [[ -n "${PHS_REPO_PATH:-}" && "$PHS_REPO_PATH" =~ ^/(tree|blob)/([^/]+) ]]; then
      PHS_REPO_REF="${PHS_REPO_REF:-${BASH_REMATCH[2]}}"
    fi
  fi
  PHS_REPO_PROVIDER="${PHS_REPO_PROVIDER:-gitee}"
  PHS_REPO_OWNER="${PHS_REPO_OWNER:-gitdumpkpppp}"
  PHS_REPO_NAME="${PHS_REPO_NAME:-proxmoxve_inland}"
  PHS_REPO_REF="${PHS_REPO_REF:-main}"
  case "${PHS_REPO_PROVIDER,,}" in
    github) PHS_RAW_BASE="https://raw.githubusercontent.com/${PHS_REPO_OWNER}/${PHS_REPO_NAME}/${PHS_REPO_REF}/" ;;
    gitee) PHS_RAW_BASE="https://gitee.com/${PHS_REPO_OWNER}/${PHS_REPO_NAME}/raw/${PHS_REPO_REF}/" ;;
    *) PHS_RAW_BASE="https://gitee.com/gitdumpkpppp/proxmoxve_inland/raw/main/" ;;
  esac
fi
PHS_RAW_BASE="${PHS_RAW_BASE%/}/"

source <(curl -fsSL ${PHS_RAW_BASE}misc/build.func)
# Copyright (c) 2021-2026 community-scripts ORG
# Author: vhsdream
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://github.com/wizarrrr/wizarr

APP="Wizarr"
var_tags="${var_tags:-media;arr}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-1024}"
var_disk="${var_disk:-4}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_unprivileged="${var_unprivileged:-1}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -d /opt/wizarr ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  setup_uv

  if check_for_gh_release "wizarr" "wizarrrr/wizarr"; then
    msg_info "Stopping Service"
    systemctl stop wizarr
    msg_ok "Stopped Service"

    msg_info "Creating Backup"
    BACKUP_FILE="/opt/wizarr_backup_$(date +%F).tar.gz"
    $STD tar -czf "$BACKUP_FILE" /opt/wizarr/{.env,start.sh} /opt/wizarr/database/ &>/dev/null
    rm -rf /opt/wizarr/migrations/versions/*
    msg_ok "Backup Created"

    fetch_and_deploy_gh_release "wizarr" "wizarrrr/wizarr" "tarball"

    msg_info "Updating Wizarr"
    cd /opt/wizarr
    $STD /usr/local/bin/uv sync --frozen
    $STD /usr/local/bin/uv run --frozen pybabel compile -d app/translations
    $STD npm --prefix app/static install
    $STD npm --prefix app/static run build:css
    mkdir -p ./.cache
    $STD tar -xf "$BACKUP_FILE" --directory=/
    if grep -q 'workers' /opt/wizarr/start.sh; then
      sed -i 's/--workers 4//' /opt/wizarr/start.sh
    fi
    if ! grep -qE 'FLASK|WORKERS|VERSION' /opt/wizarr/.env; then
      {
        echo "FLASK_ENV=production"
        echo "GUNICORN_WORKERS=4"
        echo "APP_VERSION=$(sed 's/^20/v&/' ~/.wizarr)"
      } >>/opt/wizarr/.env
    else
      sed -i "s/_VERSION=v.*$/_VERSION=v$(cat ~/.wizarr)/" /opt/wizarr/.env
    fi
    rm -rf "$BACKUP_FILE"
    export FLASK_SKIP_SCHEDULER=true
    $STD /usr/local/bin/uv run --frozen flask db upgrade
    msg_ok "Updated Wizarr"

    msg_info "Starting Service"
    systemctl start wizarr
    msg_ok "Started Service"
    msg_ok "Updated successfully!"
  fi
  exit
}

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW} Access it using the following URL:${CL}"
echo -e "${TAB}${GATEWAY}${BGN}http://${IP}:5690${CL}"
