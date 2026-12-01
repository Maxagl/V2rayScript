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
        local raw_ver=""
        # 优先走 GitHub Contents API (无 raw CDN 5 分钟缓存延迟)，失败后回退 raw 与 Releases
        raw_ver=$(_wget --header="Accept: application/vnd.github.raw" -qO- "https://api.github.com/repos/${is_sh_repo}/contents/v2ray.sh?ref=${branch}" 2>/dev/null | awk -F= '/^is_sh_ver=/{gsub(/["'"'"']/, "", $2); print $2; exit}')
        if [[ -z ${raw_ver} ]]; then
            raw_ver=$(_wget -qO- "https://raw.githubusercontent.com/${is_sh_repo}/${branch}/v2ray.sh?t=$(date +%s)" 2>/dev/null | awk -F= '/^is_sh_ver=/{gsub(/["'"'"']/, "", $2); print $2; exit}')
        fi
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

    extra_wget_header=""
    fallback_link=""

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
        local api_link="https://api.github.com/repos/${is_sh_repo}/contents/code.zip?ref=${branch}"
        local raw_link="https://raw.githubusercontent.com/${is_sh_repo}/${branch}/code.zip?t=$(date +%s)"
        local release_link="https://github.com/${is_sh_repo}/releases/download/${latest_ver}/code.zip"

        if [[ -n ${2:-} && ${latest_ver} != "${branch}" && ${latest_ver} != "force" && ${latest_ver} != *-BangBang ]]; then
            link="${release_link}"
            fallback_link="${raw_link}"
        else
            link="${api_link}"
            extra_wget_header="Accept: application/vnd.github.raw"
            fallback_link="${raw_link}"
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
        download_file
        name="geosite.dat"
        tmpfile="${tmpdir}/geosite.dat"
        link="https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat"
        download_file
        cp -f "${tmpdir}"/*.dat "${is_core_dir}/bin/"
        ;;
    caddy)
        name="Caddy"
        tmpfile="${tmpdir}/caddy.tar.gz"
        link="https://github.com/${is_caddy_repo}/releases/download/${latest_ver}/caddy_${latest_ver#v}_linux_${caddy_arch}.tar.gz"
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
    unset latest_ver fallback_link extra_wget_header
}

download_file() {
    local wargs=(-t 5)
    [[ -n ${extra_wget_header:-} ]] && wargs+=(--header="${extra_wget_header}")
    if _wget "${wargs[@]}" "${link}" -O "${tmpfile}" && [[ -s ${tmpfile} ]]; then
        return 0
    fi
    if [[ -n ${fallback_link:-} ]]; then
        rm -f "${tmpfile}"
        if _wget -t 5 "${fallback_link}" -O "${tmpfile}" && [[ -s ${tmpfile} ]]; then
            return 0
        fi
    fi
    rm -rf "${tmpdir}"
    err "\n下载 ${name} 失败.\n"
}
