cat > /root/uninstall-naive.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
    echo "请使用 root 用户运行此脚本。"
    exit 1
fi

echo "======================================"
echo " NaiveProxy + Caddy 完整卸载"
echo "======================================"

# 备份 Caddy 配置
BACKUP="/root/caddy-backup-$(date +%Y%m%d-%H%M%S)"

if [[ -d /etc/caddy ]]; then
    cp -a /etc/caddy "$BACKUP"
    echo "[备份] Caddy 配置已保存到 $BACKUP"
fi

# 停止并禁用服务
echo "[1/6] 停止 Caddy 服务..."
systemctl disable --now caddy 2>/dev/null || true

# 卸载 Caddy
echo "[2/6] 卸载 Caddy 软件包..."
if dpkg -s caddy >/dev/null 2>&1; then
    apt-get purge -y caddy
fi

# 删除可能残留的 NaiveProxy/Caddy 文件
echo "[3/6] 清理程序及配置..."

rm -f /usr/bin/caddy
rm -f /root/_naive_url_

rm -rf /var/www/xkcdpw-html
rm -rf /etc/caddy
rm -rf /var/lib/caddy
rm -rf /var/log/caddy

# 清理 systemd 残留
rm -f /etc/systemd/system/caddy.service
rm -rf /etc/systemd/system/caddy.service.d
rm -f /etc/systemd/system/multi-user.target.wants/caddy.service
systemctl daemon-reload
systemctl reset-failed

# 删除 Caddy 软件源
echo "[4/6] 删除 Caddy 软件源..."

rm -f /etc/apt/sources.list.d/caddy-stable.list
rm -f /etc/apt/sources.list.d/caddy-stable.sources
rm -f /usr/share/keyrings/caddy-stable-archive-keyring.gpg
rm -f /etc/apt/keyrings/caddy-stable-archive-keyring.gpg

# 更新软件包索引
echo "[5/6] 更新软件包索引..."
apt-get update

# 清理下载缓存
apt-get clean

echo "[6/6] 检查卸载结果..."

if command -v caddy >/dev/null 2>&1; then
    echo "[警告] 仍然发现 Caddy：$(command -v caddy)"
else
    echo "[完成] 未发现 Caddy 可执行文件"
fi

if systemctl list-unit-files caddy.service --no-legend 2>/dev/null | grep -q caddy; then
    echo "[警告] 仍然发现 Caddy systemd 服务"
else
    echo "[完成] 未发现 Caddy systemd 服务"
fi

echo
echo "======================================"
echo " 卸载流程结束"
echo "======================================"
echo "配置备份：${BACKUP:-无}"
echo "注意：防火墙端口和 DNS 记录需要单独处理。"
EOF
