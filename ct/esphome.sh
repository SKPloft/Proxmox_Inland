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
# Copyright (c) 2021-2026 tteck
# Author: tteck (tteckster)
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://esphome.io/

APP="ESPHome"
var_tags="${var_tags:-automation}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-1024}"
var_disk="${var_disk:-10}"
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
  if [[ ! -f /etc/systemd/system/esphomeDashboard.service ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  msg_info "Stopping Service"
  systemctl stop esphomeDashboard
  msg_ok "Stopped Service"

  VENV_PATH="/opt/esphome/.venv"
  ESPHOME_BIN="${VENV_PATH}/bin/esphome"
  export PYTHON_VERSION="3.12"

  if [[ ! -d "$VENV_PATH" || ! -x "$ESPHOME_BIN" ]]; then
    PYTHON_VERSION="3.12" setup_uv
    msg_info "Migrating to uv/venv"
    rm -rf "$VENV_PATH"
    mkdir -p /opt/esphome
    cd /opt/esphome
    $STD uv venv "$VENV_PATH"
    $STD "$VENV_PATH/bin/python" -m ensurepip --upgrade
    $STD "$VENV_PATH/bin/python" -m pip install --upgrade pip
    $STD "$VENV_PATH/bin/python" -m pip install esphome tornado esptool
    msg_ok "Migrated to uv/venv"
  else
    msg_info "Updating ESPHome"
    PYTHON_VERSION="3.12" setup_uv
    $STD "$VENV_PATH/bin/python" -m pip install --upgrade esphome tornado esptool
    msg_ok "Updated ESPHome"
  fi
  SERVICE_FILE="/etc/systemd/system/esphomeDashboard.service"
  if ! grep -q "${VENV_PATH}/bin/esphome" "$SERVICE_FILE"; then
    msg_info "Updating systemd service"
    cat <<EOF >"$SERVICE_FILE"
[Unit]
Description=ESPHome Dashboard
After=network.target

[Service]
ExecStart=${VENV_PATH}/bin/esphome dashboard /root/config/
Restart=always
User=root

[Install]
WantedBy=multi-user.target
EOF
    $STD systemctl daemon-reload
    msg_ok "Updated systemd service"
  fi

  msg_info "Linking esphome to /usr/local/bin"
  rm -f /usr/local/bin/esphome
  ln -s /opt/esphome/.venv/bin/esphome /usr/local/bin/esphome
  msg_ok "Linked esphome binary"

  msg_info "Starting Service"
  systemctl start esphomeDashboard
  msg_ok "Started Service"
  msg_ok "Updated successfully!"
  exit
}

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW} Access it using the following URL:${CL}"
echo -e "${TAB}${GATEWAY}${BGN}http://${IP}:6052${CL}"
