#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: darkofshadwo
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://github.com/koroblabs/ferrite-server

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Dependencies"
$STD apt install -y \
  curl \
  ca-certificates \
  tar \
  iproute2
msg_ok "Installed Dependencies"

msg_info "Installing Ferrite"
# Upstream installer: fetches the latest server + web UI release, verifies the
# SHA256 digests, creates user 'ferrite', /etc/ferrite/config.toml,
# /var/lib/ferrite and the systemd unit (CAP_NET_BIND_SERVICE/NET_ADMIN/NET_RAW).
curl -fsSL https://raw.githubusercontent.com/koroblabs/ferrite-server/main/install.sh -o /root/ferrite-install.sh
$STD sh /root/ferrite-install.sh
rm -f /root/ferrite-install.sh
systemctl is-active --quiet ferrite || {
  msg_error "Ferrite did not start, see: journalctl -u ferrite -n 30"
  exit 1
}
/usr/local/lib/ferrite/bin/ferrite version | awk '{print $2}' >~/.ferrite
msg_ok "Installed Ferrite $(cat ~/.ferrite)"

motd_ssh
customize
cleanup_lxc
