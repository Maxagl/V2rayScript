# BangBang VPS 脚本工具箱 (V2Ray + Hysteria 2 + WARP)

自托管、零广告、深度优化的 **BangBang** 一键部署套件，提供三套互不冲突、可联动配合的服务：

- **[BangBangScript](./BangBangScript)**（命令 `BangBang` / `bangbang`）：**V2Ray** 体系（VMess / VLESS / Trojan / Shadowsocks / Socks），TCP/TLS 稳定兜底。
- **[BangBangHy2](./BangBangHy2)**（命令 `BangBangHy2` / `hy2`）：**Hysteria 2** 体系（QUIC/UDP），弱网/晚高峰高丢包环境下极速传输，支持端口跳跃。
- **[BangBangWarp](./BangBangWarp)**（命令 `BangBangWarp` / `bbwarp`）：**Cloudflare WARP** 本地 SOCKS5 代理模式，一键对接 V2Ray / Hysteria 2 实现 **Netflix / Disney+ / ChatGPT / Claude 流媒体解锁** 与 **全局防检测出站**（零断网风险、零第三方统计上报）。

仓库地址：<https://github.com/Maxagl/V2rayScript.git>

---

## 环境要求

- **操作系统**：Ubuntu / Debian / CentOS / Rocky Linux / AlmaLinux（需支持 `apt-get`、`dnf` 或 `yum` 及 `systemd`）
- **系统架构**：64 位（`x86_64` / `amd64` / `arm64` / `aarch64`）
- **执行权限**：`root` 用户（非 root 先执行 `sudo -i`）

---

## 一、BangBang V2Ray (`BangBangScript`)

### 新 VPS 一键安装

**公开仓库模式（推荐 `curl` 或 `wget` 任选其一）：**

```bash
# curl 一键安装
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript)

# wget 一键安装
bash <(wget -qO- https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript)
```

**私有仓库模式（仓库带锁时使用 GitHub Fine-grained Token，`Contents: Read-only`）：**

```bash
export GITHUB_TOKEN="你的GitHub_Token"
bash <(curl -fsSL -H "Authorization: Bearer ${GITHUB_TOKEN}" https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript)
unset GITHUB_TOKEN
```

**Git 克隆后本地安装（无需额外下载 `code.zip`）：**

```bash
git clone https://github.com/Maxagl/V2rayScript.git
cd V2rayScript
bash BangBangScript -l
```

### V2Ray 安装参数

```text
Usage: BangBangScript [-f <path> | -l | -p <addr> | -v <ver> | -r <owner/repo> | -t <token> | -h]
  -f, --core-file <path>          使用本地内核压缩包安装, e.g., -f /root/v2ray-linux-64.zip
  -l, --local-install             从当前目录本地安装管理脚本
  -p, --proxy <addr>              通过代理下载 (支持 HTTP/HTTPS/SOCKS5)
  -v, --core-version <ver>        指定内核版本安装, e.g., -v v5.4.1
  -r, --repo <owner/repo>         自定义管理脚本 GitHub 仓库 (默认: Maxagl/V2rayScript)
  -t, --token <token>             私有 GitHub 仓库访问 Token (也可通过环境变量 GITHUB_TOKEN 传入)
  -h, --help                      查看帮助信息
```

### V2Ray 常用管理命令

安装完成后直接输入 `BangBang`（或 `bangbang`）：

| 命令 | 说明 |
| --- | --- |
| `BangBang` | 打开交互式管理主菜单 |
| `BangBang info` / `url` / `qr` | 查看节点配置 / 分享链接 / 二维码 |
| `BangBang add` / `change` / `del` | 添加 / 修改 / 删除节点配置 |
| `BangBang status` / `start` / `stop` / `restart` | 查看状态 / 启动 / 停止 / 重启 |
| `BangBang bbr` | 一键开启并校验 BBR 加速（安装时也会自动尝试开启） |
| `BangBang update sh` / `BangBang update sh -f` | 更新管理脚本（`-f` 强制拉取最新版） |
| `BangBang update core` | 更新 V2Ray 内核 |
| `BangBang fix-config.json` | 重新生成优化版 `config.json`（保留现有节点不变） |
| `BangBang log` / `logerr` | 查看访问日志 / 错误日志 |
| `BangBang reinstall` / `uninstall` | 重装 / 彻底卸载 |

---

## 二、BangBang Hysteria 2 (`BangBangHy2`)

> 适合晚高峰丢包、高延迟线路；与 V2Ray 路径、服务、端口完全隔离，可在同一台 VPS 上双装。

### 新 VPS 一键安装

**公开仓库模式：**

```bash
# 打开交互式菜单（选 1 安装）
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangHy2)

# 或直接执行安装
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangHy2) install
```

**私有仓库模式：**

```bash
bash <(curl -fsSL -H "Authorization: Bearer 你的GitHub_Token" https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangHy2) install
```

### Hysteria 2 常用管理命令

安装完成后会自动注册全局命令 `BangBangHy2`（简写 `hy2`）：

| 命令 | 说明 |
| --- | --- |
| `BangBangHy2` 或 `hy2` | 打开交互式管理面板（修改端口/端口跳跃/密码/证书/伪装站） |
| `hy2 info` / `url` / `qr` | 查看节点详情 / `hysteria2://` 分享链接 / 二维码 |
| `hy2 status` / `start` / `stop` / `restart` | 查看状态 / 启动 / 停止 / 重启服务 |
| `hy2 log` | 查看 Hysteria 2 实时日志 |
| `hy2 update` | 从官方仓库更新 Hysteria 2 内核 |
| `hy2 update-sh` | 更新 `BangBangHy2` 管理脚本 |
| `hy2 uninstall` | 彻底卸载（仅清理本脚本的端口跳跃规则，不误删其他防火墙规则） |

---

## 三、BangBang WARP (`BangBangWarp`) — 流媒体解锁 & 防检测

> 基于 Cloudflare 官方 `cloudflare-warp` 客户端的 **纯本地 SOCKS5 代理模式 (`127.0.0.1:40000`)**，不会接管 VPS 主网卡，绝不导致 SSH 失联或影响节点入站，且支持一键为 V2Ray / Hysteria 2 配置分流或全局防检测出站。

### 新 VPS 一键安装

**公开仓库模式：**

```bash
# 直接安装并启动本地 WARP 代理 (127.0.0.1:40000)
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangWarp) install

# 或打开交互式菜单
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangWarp)
```

**私有仓库模式：**

```bash
bash <(curl -fsSL -H "Authorization: Bearer 你的GitHub_Token" https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangWarp) install
```

### 一键联动 V2Ray / Hysteria 2

安装完 `BangBangWarp` 后，直接输入 `bbwarp` 打开菜单，或执行以下快捷命令：

| 命令 | 说明 |
| --- | --- |
| `bbwarp` | 打开交互式 WARP 管理面板 |
| `bbwarp status` | 查看 WARP 运行状态、出口 IP、地区及 Netflix / ChatGPT 解锁检测 |
| `bbwarp v2ray-split` | **推荐**：仅让 V2Ray 的流媒体/AI（OpenAI/Claude/Gemini/Netflix/Disney+/Spotify/TikTok）走 WARP |
| `bbwarp v2ray-global` | 让 V2Ray **所有对外出站**走 WARP（彻底隐藏 VPS 真实出口 IP、防出口检测） |
| `bbwarp v2ray-off` | 关闭 V2Ray 的 WARP 出站，恢复直连 |
| `bbwarp hy2-split` | **推荐**：仅让 Hysteria 2 的流媒体/AI 分流走 WARP |
| `bbwarp hy2-global` | 让 Hysteria 2 **所有对外出站**走 WARP（隐藏 VPS 出口 IP） |
| `bbwarp hy2-off` | 关闭 Hysteria 2 的 WARP 出站，恢复直连 |
| `bbwarp refresh` | 重新注册并刷新 WARP 出口 IP（用于换 IP 尝试解锁流媒体） |
| `bbwarp license` | 绑定 WARP+ License 密钥 |
| `bbwarp uninstall` | 彻底卸载 WARP，并自动恢复 V2Ray / Hysteria 2 直连 |

---

## 四、仓库目录结构

```text
.
├── BangBangScript    # V2Ray 一键安装入口脚本
├── BangBangHy2       # Hysteria 2 一键安装与管理脚本 (单文件自包含)
├── BangBangWarp      # Cloudflare WARP 本地代理与解锁/防检测联动脚本
├── code.zip          # 优化后的 V2Ray 管理脚本包 (在线安装与更新自动拉取)
├── v2ray.sh          # V2Ray 管理命令入口
├── src/              # V2Ray 管理模块源码 (支持 git clone 后 -l 本地安装)
│   ├── init.sh       # 运行期环境与版本初始化
│   ├── core.sh       # 主菜单与节点配置核心 (稳定超时策略/公共DNS/无广告)
│   ├── download.sh   # 内核、脚本、规则与 Caddy 下载模块 (防 CDN 缓存)
│   ├── systemd.sh    # systemd 服务注册模块
│   ├── bbr.sh        # BBR 加速启用与校验模块
│   ├── caddy.sh      # Caddy 自动 TLS 配置模块
│   ├── dns.sh        # DNS 配置模块 (原子写入)
│   ├── log.sh        # 日志管理模块 (原子写入)
│   ├── help.sh       # 帮助信息模块
│   └── old.sh        # 旧版配置兼容迁移模块
├── LICENSE           # GPL-3.0 开源协议
└── README.md         # 使用说明文档
```

---

## 五、新 VPS 常见避坑指南

1. **放行端口（最常见连不上的原因）**
   - **V2Ray** 通常使用 **TCP** 端口（mKCP/QUIC 为 UDP）；**Hysteria 2** 使用 **UDP** 端口（开启端口跳跃时需同时放行跳跃端口段，例如 `UDP 20000-25000`）。
   - 云厂商控制台安全组（AWS / GCP / Oracle / 阿里云 / 腾讯云等）和系统防火墙均需放行对应协议与端口：
     ```bash
     # Ubuntu / Debian (UFW)
     ufw allow <端口>/tcp
     ufw allow <端口>/udp
     # 如 Hysteria 2 开启了端口跳跃范围 (示例 20000-25000):
     ufw allow 20000:25000/udp

     # CentOS / Rocky / Alma (firewalld)
     firewall-cmd --permanent --add-port=<端口>/tcp
     firewall-cmd --permanent --add-port=<端口>/udp
     firewall-cmd --permanent --add-port=20000-25000/udp
     firewall-cmd --reload
     ```
2. **客户端速度慢排查要点**
   - 确认客户端使用 **绕过大陆 / 规则分流模式**，关闭不必要的 **Mux 多路复用**；
   - 校对本机系统时间（VMess 要求时间误差 < 90 秒）；
   - 晚高峰或运营商限速严重时，优先切换使用 **Hysteria 2（`hy2`）** 并开启 **端口跳跃**。
3. **旧版 VPS 强制升级脚本**
   - 如果此前装过旧版本且 `BangBang update sh` 提示已是最新，可直接执行：
     ```bash
     BangBang update sh -f
     BangBang fix-config.json
     ```
