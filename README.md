# Proxmox Virtual Environment 笔记

## 仓库结构

```text
ProxmoxVE/
├── README.md
├── cheatdeck/                 终端锦囊：Hermes / Tailscale / PVE / 部署与工具箱速查站
├── docs/                      运维文档
│   ├── pve-ops.md             PVE 运维、订阅弹窗、配置备份与恢复
│   ├── debian-docker.md       Debian 13 换源、Docker 安装、compose 用法
│   ├── storage.md             PBS 挂载 NAS、群晖 DSM 导入
│   ├── network.md             ImmortalWrt、防火墙、路由器、Tailscale 入口
│   └── lists.md               PassWall 名单与广告拦截域名
├── scripts/
│   └── linux_tools.sh         唯一脚本工具箱，全部功能按模式分发
└── docker/
    └── compose.yml            Tailscale / NewsNow / DOS 游戏（profiles）
```

## 终端锦囊 CheatDeck

- 源码：[`cheatdeck/`](cheatdeck/)
- 线上：https://linuxhobby.github.io/ProxmoxVE/cheatdeck/
- 本地预览：`python3 -m http.server 8000 --directory cheatdeck`

## 唯一工具箱

> 除 `--mac-setup` 外需 root 权限；`--pve-tools`、`--mac-setup` 需联网。

[`scripts/linux_tools.sh`](scripts/linux_tools.sh) 按模式分发：

| 模式 | 作用 |
|---|---|
| 无参数 | 打开整合主菜单 |
| `--debian` | Debian 13 初始化菜单 |
| `--tailscale` | Tailscale 高级管理菜单 |
| `--pve` | PVE 9.0 精简工具菜单 |
| `--bbr` | 开启 BBR |
| `--pve-tools` | 在线获取上游 PVE-Tools 完整版 |
| `--backup` | 备份 PVE 配置（供 cron 调用） |
| `--clean-video-cache` | 清理群晖视频缓存 |
| `--mac-setup` | 运行 macOS 初始化脚本（无需 root） |
| `--help` | 查看模式说明 |

主入口：

```bash
wget -q -O /tmp/linux_tools.sh https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/scripts/linux_tools.sh && bash /tmp/linux_tools.sh
```

模式示例：

```bash
bash /tmp/linux_tools.sh --debian
bash /tmp/linux_tools.sh --tailscale
bash /tmp/linux_tools.sh --pve-tools
bash /tmp/linux_tools.sh --mac-setup --dry-run
```

`--pve-tools` 下载地址（`PVE_TOOLS_DIST_URL` 可覆盖，GPL-3.0-only）：

```
https://github.com/PVE-Tools/PVE-Tools-9/releases/latest/download/PVE-Tools.sh
```

`--mac-setup` 下载地址（`MAC_SETUP_URL` 可覆盖）：

```
https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/cheatdeck/mac_setup.sh
```

cron 自动备份：

```bash
wget -q -O /usr/local/bin/linux_tools.sh https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/scripts/linux_tools.sh && chmod +x /usr/local/bin/linux_tools.sh
```

```text
0 3 * * 4 /usr/local/bin/linux_tools.sh --backup
```

入口、模式与部署命令：[部署与工具箱速查](cheatdeck/vps-command.html)。

## 文档索引

| 文档 | 内容 |
|---|---|
| [`docs/pve-ops.md`](docs/pve-ops.md) | PVE Tools 自动化脚本、订阅弹窗、配置备份与恢复 |
| [`docs/debian-docker.md`](docs/debian-docker.md) | Debian 12/13 apt 源、Docker 安装、compose 用法 |
| [`docs/storage.md`](docs/storage.md) | PBS 挂载群晖/绿联 NAS、群晖 DSM 导入、缓存清理 |
| [`docs/network.md`](docs/network.md) | ImmortalWrt 安装、防火墙命令与快照、路由器配置、Tailscale 入口 |
| [`docs/lists.md`](docs/lists.md) | PassWall 名单与广告拦截域名（单一域名源） |

Tailscale CLI 速查：[CheatDeck Tailscale 速查](cheatdeck/tailscale-command.html)。

## 容器部署

[`docker/compose.yml`](docker/compose.yml) 用 profiles 选择服务：

```bash
cd docker
docker compose --profile tailscale up -d
docker compose --profile newsnow up -d
docker compose --profile dosgame up -d
```

`tailscale` 服务中的 `TS_AUTH_KEY` 是示例值，运行前必须替换。
