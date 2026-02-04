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
# Author: Slaviša Arežina (tremor021)
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://github.com/rustdesk/rustdesk-server

APP="RustDesk Server"
var_tags="${var_tags:-remote-desktop}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-512}"
var_disk="${var_disk:-2}"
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

  if [[ ! -x /usr/bin/hbbr ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  RELEASE=$(curl -fsSL https://api.github.com/repos/rustdesk/rustdesk-server/releases/latest | grep "tag_name" | awk '{print substr($2, 2, length($2)-3) }')
  APIRELEASE=$(curl -fsSL https://api.github.com/repos/lejianwen/rustdesk-api/releases/latest | grep "tag_name" | awk '{print substr($2, 3, length($2)-4) }')
  if [[ "${RELEASE}" != "$(cat ~/.rustdesk-hbbr)" ]] || [[ "${APIRELEASE}" != "$(cat ~/.rustdesk-api)" ]] || [[ ! -f ~/.rustdesk-hbbr ]] || [[ ! -f ~/.rustdesk-api ]]; then
    msg_info "Stopping Service"
    systemctl stop rustdesk-hbbr
    systemctl stop rustdesk-hbbs
    if [[ -f /lib/systemd/system/rustdesk-api.service ]]; then
      systemctl stop rustdesk-api
    fi
    msg_info "Stopped Service"

    fetch_and_deploy_gh_release "rustdesk-hbbr" "rustdesk/rustdesk-server" "binary" "latest" "/opt/rustdesk" "rustdesk-server-hbbr*amd64.deb"
    fetch_and_deploy_gh_release "rustdesk-hbbs" "rustdesk/rustdesk-server" "binary" "latest" "/opt/rustdesk" "rustdesk-server-hbbs*amd64.deb"
    fetch_and_deploy_gh_release "rustdesk-utils" "rustdesk/rustdesk-server" "binary" "latest" "/opt/rustdesk" "rustdesk-server-utils*amd64.deb"
    fetch_and_deploy_gh_release "rustdesk-api" "lejianwen/rustdesk-api" "binary" "latest" "/opt/rustdesk" "rustdesk-api-server*amd64.deb"

    msg_info "Starting services"
    systemctl start -q rustdesk-* --all
    msg_ok "Services started"

    msg_ok "Updated successfully!"
  else
    msg_ok "No update required. ${APP} is already at v${RELEASE}"
  fi
  exit
}

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW} Access it using the following URL:${CL}"
echo -e "${TAB}${GATEWAY}${BGN}${IP}:21114${CL}"
