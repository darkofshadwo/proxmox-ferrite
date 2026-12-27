#!/usr/bin/env bash
# Where install/ferrite-install.sh lives. The community-scripts engine fetches the
# install script from this base; without it it would look in community-scripts/ProxmoxVE,
# where Ferrite does not exist. Running from a local checkout (ct/ + install/
# side by side) is detected automatically.
export COMMUNITY_SCRIPTS_URL="${COMMUNITY_SCRIPTS_URL:-https://raw.githubusercontent.com/darkofshadwo/proxmox-ferrite/main}"

_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")
# Copyright (c) 2021-2026 community-scripts ORG
# Author: darkofshadwo
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://github.com/koroblabs/ferrite-server

APP="Ferrite"
var_tags="${var_tags:-dns;adblock}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-512}"
var_disk="${var_disk:-4}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_arm64="${var_arm64:-yes}"
var_unprivileged="${var_unprivileged:-1}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -x /usr/local/lib/ferrite/bin/ferrite ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  # The panel can update Ferrite itself (POST /api/update/server), which does not
  # touch ~/.ferrite, so take the installed version from the binary.
  /usr/local/lib/ferrite/bin/ferrite version 2>/dev/null | awk '{print $2}' >~/.ferrite

  if check_for_gh_release "ferrite" "koroblabs/ferrite-server"; then
    msg_info "Updating ${APP} to ${CHECK_UPDATE_RELEASE}"
    # Upstream installer: replaces server binary + web UI, keeps
    # /etc/ferrite/config.toml and /var/lib/ferrite, restarts the service.
    curl -fsSL https://raw.githubusercontent.com/koroblabs/ferrite-server/main/install.sh -o /root/ferrite-install.sh
    $STD sh /root/ferrite-install.sh
    rm -f /root/ferrite-install.sh
    /usr/local/lib/ferrite/bin/ferrite version | awk '{print $2}' >~/.ferrite
    msg_ok "Updated ${APP} to $(cat ~/.ferrite)"
    msg_ok "Updated successfully!"
  fi
  exit
}

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}${CL}"
echo -e "${INFO}${YW}Set a web UI password first: ${BGN}pct exec <CTID> -- ferrite passwd${CL}"
echo -e "${INFO}${YW}Then point your router's / devices' DNS at ${IP}${CL}"
