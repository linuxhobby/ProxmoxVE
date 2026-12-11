# PVE 运维与配置备份

> 由 README 中「PVE Tools 自动化脚本」「虚拟机安装和配置」「PVE 配置备份与恢复」章节合并而来。可一键复制的命令见 [VPS 部署速查](../cheatdeck/vps-command.html)。

## PVE Tools 自动化脚本

### pve_source

```bash
wget -q -O /root/pve_source.tar.gz 'http://szrq.hkfree.work/pve-source/pve_source.tar.gz' \
  && tar zxvf /root/pve_source.tar.gz \
  && /root/./pve_source
```

### 更改 CT 模板源

将 CT 模板下载源替换为清华大学镜像：

```bash
cp /usr/share/perl5/PVE/APLInfo.pm /usr/share/perl5/PVE/APLInfo.pm_back
sed -i 's|http://download.proxmox.com|https://mirrors.tuna.tsinghua.edu.cn/proxmox|g' \
  /usr/share/perl5/PVE/APLInfo.pm
```

### 关闭订阅弹窗（同样适用 PBS）

PVE：

```bash
sed -Ezi.bak \
  "s/(Ext.Msg.show\(\{\s+title: gettext\('No valid sub)/void\(\{ \/\/\1/g" \
  /usr/share/javascript/proxmox-widget-toolkit/proxmoxlib.js \
  && systemctl restart pveproxy.service
```

PBS：

```bash
sed -Ezi.bak \
  "s/(Ext.Msg.show\(\{\s+title: gettext\('No valid sub)/void\(\{ \/\/\1/g" \
  /usr/share/javascript/proxmox-widget-toolkit/proxmoxlib.js \
  && systemctl restart proxmox-backup && systemctl restart proxmox-backup-proxy
```

## PVE 配置备份

把 [唯一工具箱](../scripts/linux_tools.sh) 放到 `/usr/local/bin/linux_tools.sh`，再添加 cron 任务（每周四凌晨 3 点，使用 `--backup` 模式）：

```bash
crontab -e
```

```text
0 3 * * 4 /usr/local/bin/linux_tools.sh --backup
```

## PVE 配置恢复

1. 解压备份：

```bash
tar xzf pve-config-20261212.tar.gz -C /   # 文件名由工具箱 --backup 模式生成，按实际日期修改
```

2. 恢复网络配置（重要：先不要重启），确认 `/etc/network/interfaces` 中的网卡名适配新机器：

```bash
ip link show
nano /etc/network/interfaces
```

3. 重启集群服务、SSH 与宿主机：

```bash
systemctl restart pve-cluster
systemctl restart pvedaemon
systemctl restart pveproxy
systemctl restart ssh
reboot
```

## 相关文档

- [网络与软路由](network.md)
- [存储、PBS 与群晖](storage.md)
- [Debian 13 与 Docker](debian-docker.md)
- [代理与广告拦截名单](lists.md)
