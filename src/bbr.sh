_open_bbr() {
    local sysctl_conf="/etc/sysctl.conf"
    modprobe tcp_bbr &>/dev/null || true

    touch "${sysctl_conf}"
    sed -i '/^[[:space:]]*net\.ipv4\.tcp_congestion_control[[:space:]]*=/d' "${sysctl_conf}"
    sed -i '/^[[:space:]]*net\.core\.default_qdisc[[:space:]]*=/d' "${sysctl_conf}"
    echo "net.core.default_qdisc = fq" >>"${sysctl_conf}"
    echo "net.ipv4.tcp_congestion_control = bbr" >>"${sysctl_conf}"

    sysctl -p "${sysctl_conf}" &>/dev/null || true

    local current_cc
    current_cc=$(sysctl -n net.ipv4.tcp_congestion_control 2>/dev/null || true)
    if [[ ${current_cc} == "bbr" ]]; then
        echo
        _green "..${brand:-BangBang}: 已成功启用 BBR 优化 (tcp_congestion_control = bbr)...."
        echo
    else
        err "BBR 启用失败 (当前拥塞控制算法: ${current_cc:-未知})，请检查当前 VPS 虚拟化环境或内核是否支持 tcp_bbr."
    fi
}

_try_enable_bbr() {
    local kernel_ver major minor
    kernel_ver=$(uname -r)
    major=$(cut -d. -f1 <<<"${kernel_ver}")
    minor=$(cut -d. -f2 <<<"${kernel_ver}" | grep -Eo '^[0-9]+' || echo 0)

    if [[ ${major} -eq 4 && ${minor} -ge 9 ]] || [[ ${major} -ge 5 ]]; then
        _open_bbr
    else
        err "当前内核版本 (${kernel_ver}) 低于 4.9，不支持启用 BBR 优化."
    fi
}
