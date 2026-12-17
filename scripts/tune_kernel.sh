
# Giảm overhead timer, phù hợp asyncio
sysctl -w net.ipv4.tcp_slow_start_after_idle=0
sysctl -w net.ipv4.tcp_notsent_lowat=16384

# Tăng backlog cho 4 process
sysctl -w net.core.netdev_budget=600
sysctl -w net.core.netdev_budget_usecs=8000
#!/usr/bin/env bash
# Tinh chỉnh kernel cho tải mạng cao ở mức 1Gbps
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root"
  exit 1
fi

echo "[*] Tuning net.core..."
sysctl -w net.core.netdev_max_backlog=65536
sysctl -w net.core.somaxconn=65535
sysctl -w net.core.rmem_max=16777216
sysctl -w net.core.wmem_max=16777216

echo "[*] Tuning TCP..."
sysctl -w net.ipv4.tcp_tw_reuse=1
sysctl -w net.ipv4.tcp_fin_timeout=15
sysctl -w net.ipv4.tcp_max_syn_backlog=65535
sysctl -w net.ipv4.ip_local_port_range="1024 65535"

echo "[*] Enabling RPS/RFS (best effort)..."
for iface in $(ls /sys/class/net); do
  if [[ -d /sys/class/net/$iface/queues ]]; then
    for rps in /sys/class/net/$iface/queues/rx-*/rps_cpus; do
      [[ -w "$rps" ]] && echo f > "$rps" 2>/dev/null || true
    done
  fi
done

echo "[+] Done. Persistent settings can be written to /etc/sysctl.d/99-l7.conf"