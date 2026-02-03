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
# Author: Omar Minaya
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://lyrion.org/getting-started/

APP="Lyrion Music Server"
var_tags="${var_tags:-media}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-1024}"
var_disk="${var_disk:-3}"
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

  if [[ ! -f /lib/systemd/system/lyrionmusicserver.service ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  DEB_URL=$(curl -s 'https://lyrion.org/getting-started/' | grep -oP '<a\s[^>]*href="\K[^"]*amd64\.deb(?="[^>]*>)' | head -n 1)
  RELEASE=$(echo "$DEB_URL" | grep -oP 'lyrionmusicserver_\K[0-9.]+(?=_amd64\.deb)')
  DEB_FILE="/tmp/lyrionmusicserver_${RELEASE}_amd64.deb"
  if [[ ! -f /opt/lyrion_version.txt ]] || [[ "${RELEASE}" != "$(cat /opt/lyrion_version.txt)" ]]; then
    msg_info "Updating $APP to ${RELEASE}"
    curl -fsSL -o "$DEB_FILE" "$DEB_URL"
    $STD apt install "$DEB_FILE" -y
    systemctl restart lyrion
    $STD rm -f "$DEB_FILE"
    echo "${RELEASE}" >/opt/${APP}_version.txt
    msg_ok "Updated $APP to ${RELEASE}"
    msg_ok "Updated successfully!"
  else
    msg_ok "$APP is already up to date (${RELEASE})"
  fi
  exit
}

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW} Access the web interface at:${CL}"
echo -e "${TAB}${GATEWAY}${BGN}http://${IP}:9000${CL}"
