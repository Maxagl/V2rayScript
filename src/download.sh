get_latest_version() {
    local target="$1"
    local url=""
    local branch="${is_sh_branch:-main}"

    case "${target}" in
    core)
        name="${is_core_name}"
        url="https://api.github.com/repos/${is_core_repo}/releases/latest?v=${RANDOM}"
        ;;
    sh)
        name="${is_core_name} 脚本"
        # 优先检测仓库分支上的 v2ray.sh 版本号，若无则回退至 GitHub Releases
        local raw_ver=""
        raw_ver=$(_wget -qO- "https://raw.githubusercontent.com/${is_sh_repo}/${branch}/v2ray.sh?v=${RANDOM}" 2>/dev/null | awk -F= '/^is_sh_ver=/{gsub(/"|\x27/,"",$2); print $2; exit}')
        if [[ -n ${raw_ver} ]]; then
            latest_ver="${raw_ver}"
            unset name
            return 0
        fi
        url="https://api.github.com/repos/${is_sh_repo}/releases/latest?v=${RANDOM}"
        ;;
    caddy)
        name="Caddy"
        url="https://api.github.com/repos/${is_caddy_repo}/releases/latest?v=${RANDOM}"
        ;;
    esac

    latest_ver=$(_wget -qO- "${url}" 2>/dev/null | grep -m1 '"tag_name"' | grep -Eo 'v[0-9]+(\.[0-9]+)*(-[a-zA-Z0-9._-]+)?')
    if [[ -z ${latest_ver} ]]; then
        err "获取 ${name} 最新版本失败."
    fi
    unset name url
}

download() {
    local target="$1"
    local branch="${is_sh_branch:-main}"
    latest_ver="${2:-}"
    [[ -z ${latest_ver} && ${target} != "dat" ]] && get_latest_version "${target}"

    tmpdir=$(mktemp -d -t "${brand:-BangBang}.XXXXXX" 2>/dev/null || true)
    if [[ -z ${tmpdir} || ! -d ${tmpdir} ]]; then
        tmpdir="/tmp/${brand:-BangBang}-$$-${RANDOM}"
        mkdir -p "${tmpdir}"
    fi
    chmod 700 "${tmpdir}"

    case "${target}" in
    core)
        name="${is_core_name}"
        tmpfile="${tmpdir}/${is_core}.zip"
        link="https://github.com/${is_core_repo}/releases/download/${latest_ver}/${is_core}-linux-${is_core_arch}.zip"
        download_file
        if ! unzip -tq "${tmpfile}" &>/dev/null; then
            rm -rf "${tmpdir}"
            err "${name} 压缩包校验失败."
        fi
        unzip -qo "${tmpfile}" -d "${is_core_dir}/bin"
        chmod +x "${is_core_bin}"
        ;;
    sh)
        name="${is_core_name} 脚本"
        tmpfile="${tmpdir}/sh.zip"
        local primary_link="https://raw.githubusercontent.com/${is_sh_repo}/${branch}/code.zip"
        local release_link="https://github.com/${is_sh_repo}/releases/download/${latest_ver}/code.zip"

        if [[ -n ${2:-} && ${latest_ver} != "${branch}" ]]; then
            link="${release_link}"
            fallback_link="${primary_link}"
        else
            link="${primary_link}"
            fallback_link="${release_link}"
        fi

        download_file
        if ! unzip -tq "${tmpfile}" &>/dev/null; then
            rm -rf "${tmpdir}"
            err "${name} 压缩包校验失败."
        fi
        unzip -qo "${tmpfile}" -d "${is_sh_dir}"
        chmod +x "${is_sh_dir}/${is_core}.sh" "${is_sh_bin}"
        [[ -n ${is_brand_bin:-} ]] && ln -sf "${is_sh_bin}" "${is_brand_bin}"
        [[ -n ${is_brand_bin_lower:-} ]] && ln -sf "${is_sh_bin}" "${is_brand_bin_lower}"
        ;;
    dat)
        name="geoip.dat"
        tmpfile="${tmpdir}/geoip.dat"
        link="https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat"
        fallback_link=""
        download_file
        name="geosite.dat"
        tmpfile="${tmpdir}/geosite.dat"
        link="https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat"
        fallback_link=""
        download_file
        cp -f "${tmpdir}"/*.dat "${is_core_dir}/bin/"
        ;;
    caddy)
        name="Caddy"
        tmpfile="${tmpdir}/caddy.tar.gz"
        link="https://github.com/${is_caddy_repo}/releases/download/${latest_ver}/caddy_${latest_ver#v}_linux_${caddy_arch}.tar.gz"
        fallback_link=""
        download_file
        if [[ -z $(type -P tar) ]]; then
            rm -rf "${tmpdir}"
            err "请先安装 tar"
        fi
        tar zxf "${tmpfile}" -C "${tmpdir}"
        cp -f "${tmpdir}/caddy" "${is_caddy_bin}"
        chmod +x "${is_caddy_bin}"
        ;;
    esac

    rm -rf "${tmpdir}"
    unset latest_ver fallback_link
}

download_file() {
    if _wget -t 5 -c "${link}" -O "${tmpfile}" && [[ -s ${tmpfile} ]]; then
        return 0
    fi
    if [[ -n ${fallback_link:-} ]]; then
        rm -f "${tmpfile}"
        if _wget -t 5 -c "${fallback_link}" -O "${tmpfile}" && [[ -s ${tmpfile} ]]; then
            return 0
        fi
    fi
    rm -rf "${tmpdir}"
    err "\n下载 ${name} 失败.\n"
}
