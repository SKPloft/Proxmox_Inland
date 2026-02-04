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
# Author: Snarkenfaugister
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://github.com/pocket-id/pocket-id

APP="PocketID"
var_tags="${var_tags:-identity-provider}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-2048}"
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

  if [[ ! -d /opt/pocket-id ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  # Mandatory as of v2.x.x
  ENCRYPTION_KEY=$(openssl rand -base64 32)
  if ! grep -q '^ENCRYPTION_KEY=' /opt/pocket-id/.env; then
    echo "ENCRYPTION_KEY=$ENCRYPTION_KEY" >> /opt/pocket-id/.env
  fi

  if check_for_gh_release "pocket-id" "pocket-id/pocket-id"; then
    if [ "$(printf '%s\n%s' "$(cat ~/.pocket-id 2>/dev/null || echo 0.0.0)" "1.0.0" | sort -V | head -n1)" = "$(cat ~/.pocket-id 2>/dev/null || echo 0.0.0)" ] &&
      [ "$(cat ~/.pocket-id 2>/dev/null || echo 0.0.0)" != "1.0.0" ]; then
      msg_info "Migrating ${APP}"
      systemctl -q disable --now pocketid-backend pocketid-frontend caddy
      mv /etc/caddy/Caddyfile ~/Caddyfile.bak
      $STD apt remove --purge caddy nodejs -y
      $STD apt autoremove -y
      rm /etc/apt/{keyrings/nodesource.gpg,sources.list.d/nodesource.list}
      rm -r /usr/local/go
      cp -r /opt/pocket-id/backend/data /opt/data
      cp /opt/pocket-id/backend/.env /opt/env
      sed -i -e 's/PUBLIC_//g' \
        -e '/^SQLITE_DB_PATH/d' \
        -e '/^POSTGRES/s/^/# /' \
        -e '/^UPLOAD_PATH/d' \
        -e 's/8080/1411/' /opt/env
      rm -r /opt/pocket-id
      rm /etc/systemd/system/pocketid-frontend.service
      BACKEND="/etc/systemd/system/pocketid-backend.service"
      sed -i -e 's/Backend/Service/' \
        -e 's/\/backend\|-backend//g' "$BACKEND"
      mv "$BACKEND" ${BACKEND//-backend/}
      systemctl daemon-reload
      systemctl -q enable pocketid
      mkdir /opt/pocket-id
      mv /opt/data /opt/pocket-id
      msg_ok "Migration complete. The reverse proxy port has been changed to 1411."
    else
      msg_info "Stopping Service"
      systemctl stop pocketid
      msg_ok "Stopped Service"
      cp /opt/pocket-id/.env /opt/env
    fi

    fetch_and_deploy_gh_release "pocket-id" "pocket-id/pocket-id" "singlefile" "latest" "/opt/pocket-id/" "pocket-id-linux-amd64"
    mv /opt/env /opt/pocket-id/.env

    msg_info "Starting Service"
    systemctl start pocketid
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
echo -e "${INFO}${YW} Configure your reverse proxy to point to:${BGN} ${IP}:1411${CL}"
echo -e "${INFO}${YW} Access it using the following URL:${CL}"
echo -e "${TAB}${GATEWAY}${BGN}https://{PUBLIC_URL}/setup${CL}"
