# Proxmox Virtual Environment 笔记

> 最后更新：2026/12/11

内容已按用途收敛到四个位置：[`cheatdeck/`](cheatdeck/) 是在线命令速查站，[`docs/`](docs/) 是合并后的运维文档，[`scripts/`](scripts/) 与 [`network/install_tailscale.sh`](network/install_tailscale.sh) 是一键脚本，[`docker/compose.yml`](docker/compose.yml) 是统一的容器定义。

## 目录

- [仓库结构](#仓库结构)
- [终端锦囊 CheatDeck](#终端锦囊-cheatdeck)
- [脚本入口](#脚本入口)
- [文档索引](#文档索引)
- [容器部署](#容器部署)

## 仓库结构

```text
ProxmoxVE/
├── README.md                  仓库总入口
├── cheatdeck/                 终端锦囊：命令速查站（git subtree + GitHub Pages）
├── docs/                      合并后的运维文档
│   ├── pve-ops.md             PVE 运维、订阅弹窗、配置备份与恢复
│   ├── debian-docker.md       Debian 13 换源、Docker 安装、compose 用法
│   ├── storage.md             PBS 挂载 NAS、群晖 DSM 导入
│   ├── network.md             ImmortalWrt、防火墙、路由器、Tailscale 入口
│   └── lists.md               PassWall 名单与广告拦截域名
├── scripts/
│   ├── linux_tools.sh         唯一整合工具箱（Debian + Tailscale + PVE）
│   ├── debianinstall.sh       兼容入口 → --debian
│   ├── openbbr.sh             兼容入口 → --bbr
│   ├── pve-tools.sh           第三方 vendored 完整版 PVE 工具
│   ├── pve-backup.sh          PVE 配置备份
│   └── delete-video-cache.sh  群晖视频缓存清理
├── network/
│   └── install_tailscale.sh   兼容入口 → --tailscale
└── docker/
    └── compose.yml            Tailscale / NewsNow / DOS 游戏（profiles）
```

## 终端锦囊 CheatDeck

CheatDeck 已通过 `git subtree` 合并进本仓库，源码位于 [`cheatdeck/`](cheatdeck/)，包含 Hermes Agent、Tailscale、PVE、VPS 四张命令速查表。

线上访问：**https://linuxhobby.github.io/ProxmoxVE/cheatdeck/**（GitHub Pages 以 `main` / 根目录为源）；原 CheatDeck Pages `https://linuxhobby.github.io/CheatDeck/` 暂作旧地址保留。本地预览和子项目说明见 [`cheatdeck/README.md`](cheatdeck/README.md)。

## 脚本入口

> 需要 root 权限；兼容入口通过 `curl` 或 `wget` 下载整合工具箱，再进入对应模式。

[`scripts/linux_tools.sh`](scripts/linux_tools.sh) 是唯一的整合工具箱，支持：

| 模式 | 作用 |
|---|---|
| 无参数 | 打开整合主菜单 |
| `--debian` | Debian 13 初始化菜单 |
| `--tailscale` | Tailscale 高级管理菜单 |
| `--pve` | PVE 9.0 精简工具菜单 |
| `--bbr` | 开启 BBR |
| `--help` | 查看模式说明 |

主入口：

```bash
wget -q -O /tmp/linux_tools.sh https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/scripts/linux_tools.sh && bash /tmp/linux_tools.sh
```

为保持旧的一键安装命令有效，以下路径继续保留为兼容入口，不再各自维护一套重复逻辑：

| 兼容入口 | 对应模式 |
|---|---|
| [`scripts/debianinstall.sh`](https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/scripts/debianinstall.sh) | `--debian` |
| [`network/install_tailscale.sh`](https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/network/install_tailscale.sh) | `--tailscale` |
| [`scripts/openbbr.sh`](https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/scripts/openbbr.sh) | `--bbr` |

按用途保持独立的脚本：

- [`scripts/pve-tools.sh`](scripts/pve-tools.sh)：上游 `Mapleawaa/PVE-Tools-9` 的完整版工具，自更新指向上游，不并入整合脚本。
- [`scripts/pve-backup.sh`](scripts/pve-backup.sh)：供 cron 调用的 PVE 配置备份。
- [`scripts/delete-video-cache.sh`](scripts/delete-video-cache.sh)：群晖视频缓存清理。

可一键复制的完整命令见 [VPS 部署速查](cheatdeck/vps-command.html)。

## 文档索引

原先分散在 `adblock/`、`config/`、`docker/`、`nas/`、`network/`、`pbs/` 的笔记已合并去重到 [`docs/`](docs/)：

| 文档 | 内容 |
|---|---|
| [`docs/pve-ops.md`](docs/pve-ops.md) | PVE Tools 自动化脚本、订阅弹窗、配置备份与恢复 |
| [`docs/debian-docker.md`](docs/debian-docker.md) | Debian 12/13 apt 源、Docker 安装、compose 用法 |
| [`docs/storage.md`](docs/storage.md) | PBS 挂载群晖/绿联 NAS、群晖 DSM 导入、缓存清理 |
| [`docs/network.md`](docs/network.md) | ImmortalWrt 安装、防火墙命令与快照、路由器配置、Tailscale 入口 |
| [`docs/lists.md`](docs/lists.md) | PassWall 名单与广告拦截域名（单一域名源） |

Tailscale CLI 命令以 [CheatDeck Tailscale 速查](cheatdeck/tailscale-command.html) 为唯一速查入口，不再另存 Markdown 副本。

## 容器部署

三个原 compose 文件已合并为 [`docker/compose.yml`](docker/compose.yml)，用 profiles 选择服务：

```bash
cd docker
docker compose --profile tailscale up -d
docker compose --profile newsnow up -d
docker compose --profile dosgame up -d
```

`tailscale` 服务中的 `TS_AUTH_KEY` 是示例值，运行前必须替换。
