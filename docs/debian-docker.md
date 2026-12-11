# Debian 13 初始化与 Docker 部署

> 由 `config/pve-sources.list.txt`、`docker/docker环境部署.txt` 及 README 中重复的安装说明合并去重。脚本化入口为 [`scripts/linux_tools.sh`](../scripts/linux_tools.sh)，容器定义统一在 [`docker/compose.yml`](../docker/compose.yml)。

## 基础环境

```bash
mv /etc/localtime /etc/localtime.bak
ln -s /usr/share/zoneinfo/Asia/Shanghai /etc/localtime
date
apt install curl net-tools vim -y
dpkg-reconfigure locales
```

## Debian apt 源

Debian 12（bookworm）：

```text
deb http://mirrors.aliyun.com/debian/ bookworm main contrib non-free non-free-firmware
deb http://mirrors.aliyun.com/debian/ bookworm-updates main contrib non-free non-free-firmware
deb http://mirrors.aliyun.com/debian-security bookworm-security main contrib non-free non-free-firmware
```

Debian 13（trixie，原 `config/pve-sources.list.txt`）：

```text
deb https://mirrors.aliyun.com/debian/ trixie main contrib non-free non-free-firmware
deb-src https://mirrors.aliyun.com/debian/ trixie main contrib non-free non-free-firmware
deb https://mirrors.aliyun.com/debian-security/ trixie-security main contrib non-free non-free-firmware
deb-src https://mirrors.aliyun.com/debian-security/ trixie-security main contrib non-free non-free-firmware
deb https://mirrors.aliyun.com/debian/ trixie-updates main contrib non-free non-free-firmware
deb-src https://mirrors.aliyun.com/debian/ trixie-updates main contrib non-free non-free-firmware
deb https://mirrors.aliyun.com/debian/ trixie-backports main contrib non-free non-free-firmware
deb-src https://mirrors.aliyun.com/debian/ trixie-backports main contrib non-free non-free-firmware
```

修改后备份原配置并执行 `apt update`。

## 安装 Docker（仓库源）

```bash
apt update
apt install ca-certificates curl gnupg lsb-release -y
mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://mirrors.aliyun.com/docker-ce/linux/debian \
  $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt update
apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y
systemctl enable --now docker
systemctl status docker
```

## 官方脚本兜底（绕过旧版 systemd 问题）

```bash
sudo systemctl stop docker docker.socket
sudo systemctl disable docker docker.socket
sudo systemctl enable --now containerd
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
docker run hello-world
docker ps
```

## 内核与 CT 模板备注

```bash
apt install pve-kernel-6.2
```

CT 模板文件示例：`debian-13-standard_13.0-0_amd64.tar.zst`。

## 使用统一 compose 文件

```bash
cd docker
docker compose --profile tailscale up -d
docker compose --profile newsnow up -d
docker compose --profile dosgame up -d
```

`tailscale` 服务里的 `TS_AUTH_KEY` 是示例值，运行前必须替换为自己的 auth key。
