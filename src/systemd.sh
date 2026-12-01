install_service() {
    local svc="$1"
    local is_doc_site="https://www.v2fly.org/"

    case "${svc}" in
    xray | v2ray)
        [[ ${svc} == "xray" ]] && is_doc_site="https://xtls.github.io/"
        cat >"/lib/systemd/system/${is_core}.service" <<EOF
[Unit]
Description=${is_core_name} Service
Documentation=${is_doc_site}
After=network.target nss-lookup.target

[Service]
#User=nobody
User=root
NoNewPrivileges=true
ExecStart=${is_core_bin} run -config ${is_config_json} -confdir ${is_conf_dir}
Restart=on-failure
RestartPreventExitStatus=23
LimitNPROC=10000
LimitNOFILE=1048576
PrivateTmp=true
ProtectSystem=full
#CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
#AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE

[Install]
WantedBy=multi-user.target
EOF
        ;;
    caddy)
        cat >/lib/systemd/system/caddy.service <<EOF
# https://github.com/caddyserver/dist/blob/master/init/caddy.service
[Unit]
Description=Caddy (${is_core_name} Auto TLS)
Documentation=https://caddyserver.com/docs/
After=network.target network-online.target
Requires=network-online.target

[Service]
Type=notify
User=root
Group=root
ExecStart=${is_caddy_bin} run --environ --config ${is_caddyfile} --adapter caddyfile
ExecReload=${is_caddy_bin} reload --config ${is_caddyfile} --adapter caddyfile
TimeoutStopSec=5s
LimitNPROC=10000
LimitNOFILE=1048576
PrivateTmp=true
ProtectSystem=full
#AmbientCapabilities=CAP_NET_BIND_SERVICE

[Install]
WantedBy=multi-user.target
EOF
        ;;
    *)
        return 1
        ;;
    esac

    # 先重载 unit 定义，再启用开机自启
    systemctl daemon-reload
    systemctl enable "${svc}"
}
