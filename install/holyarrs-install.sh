#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: tactilebiscuit4
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://github.com/HolyArrs/HolyArrs

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

fetch_and_deploy_gh_release "holyarrs" "HolyArrs/HolyArrs" "singlefile" "latest" "/opt/holyarrs" "holyarrs_*_linux_$(arch_resolve)"

msg_info "Creating Service"
mkdir -p /opt/holyarrs_data
cat <<EOF >/etc/systemd/system/holyarrs.service
[Unit]
Description=HolyArrs
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
Environment=PUID=0
Environment=PGID=0
WorkingDirectory=/opt/holyarrs_data
ExecStart=/opt/holyarrs/holyarrs -config /opt/holyarrs_data
Restart=always
RestartSec=3
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
EOF
systemctl enable -q --now holyarrs
msg_ok "Created Service"

motd_ssh
customize
cleanup_lxc
