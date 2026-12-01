# BangBangScript

自托管、零广告、深度优化的 **BangBang (V2Ray)** 一键部署与管理脚本套件。

仓库内同时提供入口安装脚本 `BangBangScript`、预打包的 `code.zip` 以及完整源码 `v2ray.sh` / `src/*.sh`，安装、更新、重装全部直接指向当前仓库，不依赖第三方管理脚本源。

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

### 2. 一键安装（公开仓库模式）

如果仓库已设为 **Public**，根据 VPS 预装的工具任选以下一种命令执行：

**方式一：使用 `curl` 一键安装（推荐）**

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript)
```

**方式二：使用 `wget` 一键安装**

```bash
bash <(wget -qO- https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript)
```

**方式三：先下载再运行（方便附加自定义参数）**

```bash
wget -O BangBangScript https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript
chmod +x BangBangScript
./BangBangScript
```

**方式四：Git 克隆后本地安装（无需再次下载 `code.zip`）**

```bash
git clone https://github.com/Maxagl/V2rayScript.git
cd V2rayScript
bash BangBangScript -l
```

---

### 3. 一键安装（私有仓库模式 / 带锁仓库）

如果仓库保持 **Private**，需先在 GitHub 生成一个仅限本仓库 **Contents: Read-only** 权限的 Fine-grained Personal Access Token，再在新 VPS 上执行（脚本会自动使用该 Token 下载私有仓库内的 `code.zip`）：

```bash
export GITHUB_TOKEN="你的GitHub_Token"
bash <(curl -fsSL -H "Authorization: Bearer ${GITHUB_TOKEN}" https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript)
unset GITHUB_TOKEN
```

或者通过 `git clone` 本地安装：

```bash
git clone https://你的GitHub_Token@github.com/Maxagl/V2rayScript.git
cd V2rayScript
bash BangBangScript -l
```

> 安装过程会自动检测依赖（`wget`、`unzip`、`jq`）、开启 NTP 时间同步、探测服务器公网 IP、注册 `BangBang Service` systemd 服务，并生成一个默认 TCP 节点配置与导入链接。

---

## 安装脚本参数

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

常用带参示例：

```bash
# 查看帮助
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript) -h

# 指定内核版本安装
bash <(curl -fsSL https://raw.githubusercontent.com/Maxagl/V2rayScript/main/BangBangScript) -v v5.4.1

# 通过 SOCKS5 / HTTP 代理下载安装（公网 IP 探测仍强制直连，不会误取代理出口 IP）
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
| `BangBang url` | 输出节点分享链接（备注前缀已统一为 `BangBang-`） |
| `BangBang qr` | 输出节点二维码 |
| `BangBang add` | 添加新配置（VMess / VLESS / Trojan / Shadowsocks / Socks 等） |
| `BangBang change` | 修改现有配置的端口、协议、域名、UUID 等 |
| `BangBang del` | 删除指定配置 |
| `BangBang status` | 查看运行状态 |
| `BangBang start` / `stop` / `restart` | 启动 / 停止 / 重启服务 |
| `BangBang bbr` | 一键开启系统 BBR 网络加速（自动校验是否真正生效） |
| `BangBang update core` | 更新 V2Ray 内核 |
| `BangBang update sh` | 从当前仓库拉取最新 `code.zip` 更新管理脚本 |
| `BangBang log` / `BangBang logerr` | 查看访问日志 / 错误日志 |
| `BangBang reinstall` | 重装脚本 |
| `BangBang uninstall` | 彻底卸载 BangBang 服务、命令与配置 |

---

## 仓库目录结构

```text
.
├── BangBangScript    # 一键安装入口脚本
├── code.zip          # 优化并打包好的完整管理脚本包 (在线安装自动拉取)
├── v2ray.sh          # 管理命令入口脚本
├── src/              # 管理脚本全部模块源码 (支持 git clone 后 -l 本地安装)
│   ├── init.sh       # 运行期环境与版本初始化
│   ├── core.sh       # 主菜单与节点配置管理核心
│   ├── download.sh   # 内核、管理脚本、规则文件与 Caddy 下载模块
│   ├── systemd.sh    # systemd 服务注册模块
│   ├── bbr.sh        # BBR 加速启用与校验模块
│   ├── caddy.sh      # Caddy 自动 TLS 配置模块
│   ├── dns.sh        # DNS 配置模块 (原子写入)
│   ├── log.sh        # 日志级别管理模块 (原子写入)
│   ├── help.sh       # 帮助与关于信息模块
│   └── old.sh        # 旧版配置兼容迁移模块
├── LICENSE           # GPL-3.0 开源协议
└── README.md         # 使用说明文档
```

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
4. **私有仓库与在线更新**
   - 如果仓库保持私有，在线执行 `BangBang update sh` 时同样需要提供访问权限；如改公开仓库，则所有一键安装与在线更新均可免密直接执行。
