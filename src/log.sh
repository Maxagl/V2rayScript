is_log_level_list=(
    debug
    info
    warning
    error
    none
    del
)

log_set() {
    if [[ -n ${2:-} ]]; then
        is_log_level_use=""
        local v
        for v in "${is_log_level_list[@]}"; do
            if [[ ${2,,} == "${v}" ]]; then
                is_log_level_use="${v}"
                break
            fi
        done
        if [[ -z ${is_log_level_use} ]]; then
            err "无法识别 log 参数: $* \n请使用 ${brand:-BangBang} log [${is_log_level_list[*]}] 进行相关设定.\n备注: del 参数仅临时删除 log 文件; none 参数将不会生成 log 文件."
        fi

        local updated_json=""
        case "${is_log_level_use}" in
        del)
            rm -rf "${is_log_dir:?}"/*.log
            msg "\n $(_green "已临时删除 log 文件, 如果你想要完全禁止生成 log 文件请使用: ${brand:-BangBang} log none")\n"
            ;;
        none)
            rm -rf "${is_log_dir:?}"/*.log
            updated_json=$(jq '.log={"loglevel":"none"}' "${is_config_json}") || err "更新 Log 配置失败 (jq 处理错误)."
            ;;
        *)
            updated_json=$(jq \
                --arg access "/var/log/${is_core}/access.log" \
                --arg error "/var/log/${is_core}/error.log" \
                --arg level "${is_log_level_use}" \
                '.log={access:$access,error:$error,loglevel:$level}' \
                "${is_config_json}") || err "更新 Log 配置失败 (jq 处理错误)."
            ;;
        esac

        if [[ -n ${updated_json} ]]; then
            printf '%s\n' "${updated_json}" >"${is_config_json}.tmp" && mv -f "${is_config_json}.tmp" "${is_config_json}"
        fi

        manage restart &
        [[ $2 != "del" ]] && msg "\n已更新 Log 设定为: $(_green "${is_log_level_use}")\n"
    else
        case "$1" in
        log)
            if [[ -f "${is_log_dir}/access.log" ]]; then
                msg "\n 提醒: 按 $(_green "Ctrl + C") 退出\n"
                tail -f "${is_log_dir}/access.log"
            else
                err "无法找到 access.log 文件."
            fi
            ;;
        *)
            if [[ -f "${is_log_dir}/error.log" ]]; then
                msg "\n 提醒: 按 $(_green "Ctrl + C") 退出\n"
                tail -f "${is_log_dir}/error.log"
            else
                err "无法找到 error.log 文件."
            fi
            ;;
        esac
    fi
}
