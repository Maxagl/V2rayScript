# BangBangScript

基于开源 V2Ray 一键脚本深度优化重构的自用部署脚本，已将内部标识、节点备注前缀、系统服务描述与管理命令统一为 **BangBang**，适用于新购 VPS 快速开箱部署。

仓库地址：<https://github.com/Maxagl/V2rayScript.git>

---

## 环境要求

- **操作系统**：Ubuntu / Debian / CentOS / Rocky Linux / AlmaLinux（需支持 `apt-get`、`dnf` 或 `yum` 及 `systemd`）
- **系统架构**：64 位（`x86_64` / `amd64` / `arm64` / `aarch64`）
- **执行权限**：`root` 用户

---

## 新 VPS 快速上手

### 1. 切换到 `root` 用户

SSH 登录新 VPS 后，如果当前不是 `root` 用户，先执行：

```bash
sudo -i
```

### 2. 一键安装

根据 VPS 预装的工具，任选以下 **一种** 命令执行即可：

**方式一：使用 `curl` 一键安装（推荐）**

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript)
```

**方式二：使用 `wget` 一键安装**

```bash
bash <(wget -qO- https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript)
```

**方式三：先下载再运行（方便携带自定义参数）**

```bash
wget -O BangBangScript https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript
chmod +x BangBangScript
./BangBangScript
```

**方式四：通过 Git 克隆运行**

```bash
git clone https://github.com/Maxagl/V2rayScript.git
cd V2rayScript
bash BangBangScript
```

> 安装过程会自动检测依赖（`wget`、`unzip`、`jq`）、开启 NTP 时间同步、探测服务器公网 IP、注册 systemd 服务并生成一个默认 TCP 节点配置与导入链接。

---

## 安装脚本参数

如需自定义安装行为，可在运行脚本时附加以下参数：

```text
Usage: BangBangScript [-f <path> | -l | -p <addr> | -v <ver> | -r <owner/repo> | -h]
  -f, --core-file <path>          使用本地内核压缩包安装, e.g., -f /root/v2ray-linux-64.zip
  -l, --local-install             从当前目录本地安装管理脚本
  -p, --proxy <addr>              通过代理下载 (支持 HTTP/HTTPS/SOCKS5)
  -v, --core-version <ver>        指定内核版本安装, e.g., -v v5.4.1
  -r, --repo <owner/repo>         自定义上游管理脚本 GitHub 仓库 (默认: 233boy/v2ray)
  -h, --help                      查看帮助信息
```

常用带参示例：

```bash
# 查看帮助
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript) -h

# 指定内核版本安装
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript) -v v5.4.1

# 通过 SOCKS5 / HTTP 代理下载安装（公网 IP 探测仍强制直连，不会误取代理 IP）
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript) -p socks5://127.0.0.1:2333

# 使用本地已上传的内核压缩包安装
./BangBangScript -f /root/v2ray-linux-64.zip
```

---

## 安装后常用管理命令

安装完成后，直接在终端输入 `BangBang`（或 `bangbang`）即可打开交互式管理菜单：

```bash
BangBang
```

常用快捷子命令：

| 命令 | 说明 |
| --- | --- |
| `BangBang` | 打开交互式管理主菜单 |
| `BangBang info` | 查看当前节点配置详情 |
| `BangBang url` | 输出节点分享链接（可直接复制到客户端） |
| `BangBang qr` | 输出节点二维码 |
| `BangBang add` | 添加新配置（如 VMess / VLESS / Trojan / Shadowsocks 等） |
| `BangBang change` | 修改现有配置的端口、协议、域名、UUID 等 |
| `BangBang del` | 删除指定配置 |
| `BangBang status` | 查看运行状态 |
| `BangBang start` / `stop` / `restart` | 启动 / 停止 / 重启服务 |
| `BangBang bbr` | 一键开启系统 BBR 网络加速 |
| `BangBang update` | 更新内核或管理脚本 |
| `BangBang log` / `BangBang logerr` | 查看运行日志 / 错误日志 |
| `BangBang reinstall` | 重装脚本 |
| `BangBang uninstall` | 彻底卸载 BangBang 服务与配置 |

---

## 新 VPS 常见避坑提示

1. **放行端口（最常见连不上的原因）**
   - 如果云厂商控制台有「安全组 / 防火墙」（如 AWS、GCP、Azure、Oracle Cloud、阿里云、腾讯云等），请务必放行节点所使用的端口（TCP/UDP）。
   - 如果系统内部开启了防火墙，请放行对应端口（把 `<端口>` 替换为实际端口）：
     ```bash
     # Ubuntu / Debian (UFW)
     ufw allow <端口>/tcp
     ufw allow <端口>/udp

     # CentOS / Rocky / Alma (firewalld)
     firewall-cmd --permanent --add-port=<端口>/tcp
     firewall-cmd --permanent --add-port=<端口>/udp
     firewall-cmd --reload
     ```
2. **开启 BBR 加速**
   - 安装完成后建议执行一次 `BangBang bbr`，可显著改善跨国网络丢包与延迟。
3. **系统时间校验**
   - VMess 协议要求客户端与服务端时间误差在 90 秒以内；安装脚本会自动尝试开启 `timedatectl set-ntp true`，如系统不支持请手动校时。
4. **重装 / 卸载说明**
   - 已安装环境下直接再次运行 `BangBangScript` 会提示已安装；如需重装请执行 `BangBang reinstall`，如需彻底移除请执行 `BangBang uninstall`。
   - 如执行 `BangBang update sh` 从上游拉取了新版管理脚本，上游代码会覆盖本地的 `BangBang` 品牌定制，可按需重新执行安装脚本恢复。
