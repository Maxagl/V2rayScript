is_dns_list=(
    1.1.1.1
    8.8.8.8
    https://dns.google/dns-query
    https://cloudflare-dns.com/dns-query
    https://family.cloudflare-dns.com/dns-query
    set
    none
)

dns_set() {
    if [[ -n ${1:-} ]]; then
        case "${1,,}" in
        11 | 1111)
            is_dns_use="${is_dns_list[0]}"
            ;;
        88 | 8888)
            is_dns_use="${is_dns_list[1]}"
            ;;
        gg | google)
            is_dns_use="${is_dns_list[2]}"
            ;;
        cf | cloudflare)
            is_dns_use="${is_dns_list[3]}"
            ;;
        nosex | family)
            is_dns_use="${is_dns_list[4]}"
            ;;
        set)
            if [[ -n ${2:-} ]]; then
                is_dns_use="${2,,}"
            else
                ask string is_dns_use "请输入 DNS: "
            fi
            ;;
        none)
            is_dns_use="none"
            ;;
        *)
            err "无法识别 DNS 参数: $*"
            ;;
        esac
    else
        is_tmp_list=("${is_dns_list[@]}")
        ask list is_dns_use null "\n请选择 DNS:\n"
        if [[ ${is_dns_use} == "set" ]]; then
            ask string is_dns_use "请输入 DNS: "
        fi
    fi

    local updated_json=""
    if [[ ${is_dns_use} == "none" ]]; then
        updated_json=$(jq '.dns={}' "${is_config_json}") || err "更新 DNS 配置失败 (jq 处理错误)."
    else
        local dns_val="${is_dns_use/https/https+local}"
        updated_json=$(jq --arg dns "${dns_val}" '.dns.servers=[$dns]' "${is_config_json}") || err "更新 DNS 配置失败 (jq 处理错误)."
    fi

    if [[ -n ${updated_json} ]]; then
        printf '%s\n' "${updated_json}" >"${is_config_json}.tmp" && mv -f "${is_config_json}.tmp" "${is_config_json}"
    else
        err "生成 DNS 配置为空，已中止写入以保护原配置."
    fi

    manage restart &
    msg "\n已更新 DNS 为: $(_green "${is_dns_use}")\n"
}
