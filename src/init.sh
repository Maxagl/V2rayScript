#!/bin/bash

author="BangBang"
brand="BangBang"
# github=https://github.com/Maxagl/V2rayScript

# 终端颜色定义
red='\e[31m'
yellow='\e[33m'
gray='\e[90m'
green='\e[92m'
blue='\e[94m'
magenta='\e[95m'
cyan='\e[96m'
none='\e[0m'

_red() { echo -e "${red}$*${none}"; }
_blue() { echo -e "${blue}$*${none}"; }
_cyan() { echo -e "${cyan}$*${none}"; }
_green() { echo -e "${green}$*${none}"; }
_yellow() { echo -e "${yellow}$*${none}"; }
_magenta() { echo -e "${magenta}$*${none}"; }
_red_bg() { echo -e "\e[41m$*${none}"; }

_rm() {
    rm -rf "$@"
}
_cp() {
    cp -rf "$@"
}
_sed() {
    sed -i "$@"
}
_mkdir() {
    mkdir -p "$@"
}

is_err=$(_red_bg "错误!")
is_warn=$(_red_bg "警告!")

err() {
    echo -e "\n${is_err} $*\n" >&2
    [[ $is_dont_auto_exit ]] && return
    exit 1
}

warn() {
    echo -e "\n${is_warn} $*\n"
}

# 加载子脚本
load() {
    # shellcheck disable=SC1090
    . "${is_sh_dir}/src/$1"
}

# wget 封装 (带超时控制与安全参数转发)
_wget() {
    wget --no-check-certificate --connect-timeout=15 --read-timeout=60 "$@"
}

# 包管理器探测 (支持 apt-get / dnf / yum)
cmd=$(type -P apt-get || type -P dnf || type -P yum || true)

# 64 位架构探测
case "$(uname -m)" in
amd64 | x86_64)
    is_core_arch="64"
    caddy_arch="amd64"
    ;;
*aarch64* | *arm64* | *armv8*)
    is_core_arch="arm64-v8a"
    caddy_arch="arm64"
    ;;
*)
    err "${brand} 脚本仅支持 64 位系统 (x86_64 / arm64)..."
    ;;
esac

is_core="v2ray"
is_core_name="${brand}"
is_core_dir="/etc/${is_core}"
is_core_bin="${is_core_dir}/bin/${is_core}"
is_core_repo="v2fly/${is_core}-core"
is_conf_dir="${is_core_dir}/conf"
is_log_dir="/var/log/${is_core}"
is_sh_bin="/usr/local/bin/${is_core}"
is_brand_bin="/usr/local/bin/${brand}"
is_brand_bin_lower="/usr/local/bin/${brand,,}"
is_sh_dir="${is_core_dir}/sh"
is_sh_repo="${BANGBANG_SH_REPO:-Maxagl/V2rayScript}"
is_sh_branch="${BANGBANG_SH_BRANCH:-main}"
is_pkg="wget unzip jq qrencode"
is_config_json="${is_core_dir}/config.json"
is_caddy_bin="/usr/local/bin/caddy"
is_caddy_dir="/etc/caddy"
is_caddy_repo="caddyserver/caddy"
is_caddyfile="${is_caddy_dir}/Caddyfile"
is_caddy_conf="${is_caddy_dir}/${brand}"
is_caddy_service=$(systemctl list-units --full -all 2>/dev/null | grep -F "caddy.service" || true)
is_http_port=80
is_https_port=443

# 检测内核版本 (支持 v4 / v5 及未来 v10+ 主版本号)
is_core_ver=""
if [[ -x ${is_core_bin} ]]; then
    is_core_ver=$("${is_core_bin}" version 2>/dev/null | head -n1 | cut -d " " -f1-2)
fi

is_core_major=$(grep -Eo '^[0-9]+' <<<"${is_core_ver#* }" || true)
if [[ -n ${is_core_major} && ${is_core_major} -lt 5 ]]; then
    # core version less than 5, e.g. v4.45.2
    is_core_ver_lt_5=1
    if [[ -f /lib/systemd/system/v2ray.service ]] && grep -q 'run -config' /lib/systemd/system/v2ray.service; then
        sed -i 's/run //' /lib/systemd/system/v2ray.service
        systemctl daemon-reload
    fi
else
    is_with_run_arg="run"
    if [[ -f /lib/systemd/system/v2ray.service ]] && ! grep -q 'run -config' /lib/systemd/system/v2ray.service; then
        sed -i 's/-config/run -config/' /lib/systemd/system/v2ray.service
        systemctl daemon-reload
    fi
fi

if pgrep -f "${is_core_bin}" &>/dev/null; then
    is_core_status=$(_green "running")
else
    is_core_status=$(_red_bg "stopped")
    is_core_stop=1
fi

if [[ -f ${is_caddy_bin} && -d ${is_caddy_dir} && -n ${is_caddy_service} ]]; then
    is_caddy=1
    # fix caddy run; ver >= 2.8.2
    if [[ -f /lib/systemd/system/caddy.service ]] && ! grep -q -- '--adapter caddyfile' /lib/systemd/system/caddy.service; then
        load systemd.sh
        install_service caddy
        systemctl restart caddy &
    fi
    is_caddy_ver=$("${is_caddy_bin}" version 2>/dev/null | head -n1 | cut -d " " -f1)
    is_tmp_http_port=$(grep -E '^ {2,}http_port|^http_port' "${is_caddyfile}" 2>/dev/null | grep -Eo '[0-9]+' | head -n1 || true)
    is_tmp_https_port=$(grep -E '^ {2,}https_port|^https_port' "${is_caddyfile}" 2>/dev/null | grep -Eo '[0-9]+' | head -n1 || true)
    [[ -n ${is_tmp_http_port} ]] && is_http_port="${is_tmp_http_port}"
    [[ -n ${is_tmp_https_port} ]] && is_https_port="${is_tmp_https_port}"
    if pgrep -f "${is_caddy_bin}" &>/dev/null; then
        is_caddy_status=$(_green "running")
    else
        is_caddy_status=$(_red_bg "stopped")
        is_caddy_stop=1
    fi
fi

load core.sh

# 兼容旧版配置迁移
is_old_dir="/etc/v2ray/233boy"
is_old_conf="/etc/v2ray/233blog_v2ray_backup.conf"
if [[ -f ${is_old_conf} && -d ${is_old_dir} ]]; then
    load old.sh
fi

if [[ ${#args[@]} -eq 0 ]]; then
    args=("main")
fi
main "${args[@]}"
