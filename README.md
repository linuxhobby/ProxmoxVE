# Proxmox Virtual Environment 笔记

> 最后更新：2026/12/11

内容已按用途收敛到四个位置：[`cheatdeck/`](cheatdeck/) 是在线命令速查站，[`docs/`](docs/) 是合并后的运维文档，[`scripts/linux_tools.sh`](scripts/linux_tools.sh) 是仓库唯一的脚本工具箱，[`docker/compose.yml`](docker/compose.yml) 是统一的容器定义。

## 目录

- [仓库结构](#仓库结构)
- [终端锦囊 CheatDeck](#终端锦囊-cheatdeck)
- [唯一工具箱](#唯一工具箱)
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
│   └── linux_tools.sh         唯一脚本工具箱，全部功能按模式分发
└── docker/
    └── compose.yml            Tailscale / NewsNow / DOS 游戏（profiles）
```

## 终端锦囊 CheatDeck

CheatDeck 已通过 `git subtree` 合并进本仓库，源码位于 [`cheatdeck/`](cheatdeck/)，包含 Hermes Agent、Tailscale、PVE、VPS 四张命令速查表。

线上访问：**https://linuxhobby.github.io/ProxmoxVE/cheatdeck/**（GitHub Pages 以 `main` / 根目录为源）；原独立 CheatDeck 仓库及其 Pages 已删除。本地预览和子项目说明见 [`cheatdeck/README.md`](cheatdeck/README.md)。

## 唯一工具箱

> 需要 root 权限；`--pve-tools` 还需要联网。

`scripts/linux_tools.sh` 是仓库里唯一的脚本。原先的 Debian 初始化、Tailscale 管理、BBR、PVE 精简工具、PVE 配置备份、群晖缓存清理全部合并为模式：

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
| `--help` | 查看模式说明 |

主入口：

```bash
wget -q -O /tmp/linux_tools.sh https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/scripts/linux_tools.sh && bash /tmp/linux_tools.sh
```

所有功能都通过同一个 raw URL 下载，再追加模式参数，例如：

```bash
bash /tmp/linux_tools.sh --debian
bash /tmp/linux_tools.sh --tailscale
bash /tmp/linux_tools.sh --pve-tools
```

旧的一键脚本路径已删除，请统一改用上面的模式参数；完整可复制命令见 [VPS 部署速查](cheatdeck/vps-command.html)。

`--pve-tools` 会下载上游 `Mapleawaa/PVE-Tools-9` 的官方 release（GPL-3.0-only）：

```
https://github.com/PVE-Tools/PVE-Tools-9/releases/latest/download/PVE-Tools.sh
```

本仓库不再保存 7556 行 vendored 副本；可用 `PVE_TOOLS_DIST_URL` 覆盖下载地址。

cron 自动备份也使用同一个工具箱：

```bash
wget -q -O /usr/local/bin/linux_tools.sh https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/scripts/linux_tools.sh && chmod +x /usr/local/bin/linux_tools.sh
```

```text
0 3 * * 4 /usr/local/bin/linux_tools.sh --backup
```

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
