#!/bin/sh
# ==============================================================================
# Keenetic Zapret Pro (ZPro) - Healthy (İsteğe Bağlı Modem Sağlık & İstatistik Modülü)
# ==============================================================================

PATH=/opt/sbin:/opt/bin:/usr/sbin:/usr/bin:/sbin:/bin

ZPRO_DIR="/opt/zapret-pro"
HEALTHY_CONF="${ZPRO_DIR}/config/healthy.conf"
ZPRO_CORE="${ZPRO_DIR}/scripts/zpro-core.sh"
ZPRO_LOG="${ZPRO_DIR}/logs/zpro.log"

mkdir -p "${ZPRO_DIR}/config" "${ZPRO_DIR}/logs" 2>/dev/null

load_healthy_conf() {
    HEALTHY_ENABLED="0"
    WATCHDOG_ENABLED="1"
    [ -f "$HEALTHY_CONF" ] && . "$HEALTHY_CONF"
}

save_healthy_conf() {
    cat > "$HEALTHY_CONF" <<EOF
HEALTHY_ENABLED="${HEALTHY_ENABLED}"
WATCHDOG_ENABLED="${WATCHDOG_ENABLED}"
EOF
}

install_healthy() {
    HEALTHY_ENABLED="1"
    WATCHDOG_ENABLED="1"
    save_healthy_conf

    # Varsa Entware cron içine 2 dakikalık watchdog ekle
    if [ -d /opt/var/spool/cron/crontabs ]; then
        _cf="/opt/var/spool/cron/crontabs/root"
        touch "$_cf" 2>/dev/null || true
        if ! grep -q "zpro-healthy.sh" "$_cf" 2>/dev/null; then
            echo "*/2 * * * * ${ZPRO_DIR}/scripts/zpro-healthy.sh watchdog >/dev/null 2>&1" >> "$_cf"
        fi
    fi

    echo "[OK] Healthy modem sağlık modülü kuruldu ve aktif edildi!"
}

remove_healthy() {
    HEALTHY_ENABLED="0"
    WATCHDOG_ENABLED="0"
    save_healthy_conf

    _cf="/opt/var/spool/cron/crontabs/root"
    if [ -f "$_cf" ]; then
        grep -v "zpro-healthy.sh" "$_cf" > "${_cf}.tmp" 2>/dev/null && mv "${_cf}.tmp" "$_cf"
    fi

    echo "[OK] Healthy modülü devre dışı bırakıldı ve kaldırıldı."
}

run_watchdog() {
    load_healthy_conf
    [ "$HEALTHY_ENABLED" = "1" ] && [ "$WATCHDOG_ENABLED" = "1" ] || return 0
    [ -f "${ZPRO_DIR}/config/zpro.conf" ] && . "${ZPRO_DIR}/config/zpro.conf"
    [ "${DPI_PROFILE:-}" = "passthrough" ] && return 0

    if ! pgrep -x nfqws2 >/dev/null 2>&1; then
        _ts="$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null || echo 'now')"
        printf '[%s] [Healthy-Watchdog] nfqws2 durmuş tespit edildi, otomatik yeniden başlatılıyor.\n' "$_ts" >> "$ZPRO_LOG"
        "$ZPRO_CORE" start >/dev/null 2>&1
    fi
}

get_wan_if() {
    _if="$(ip route show default 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev"){print $(i+1); exit}}')"
    echo "${_if:-eth3}"
}

metrics_json() {
    load_healthy_conf
    if [ "$HEALTHY_ENABLED" != "1" ]; then
        echo '{"ok":true,"enabled":false}'
        return 0
    fi

    # CPU load & cores
    _load1="$(awk '{print $1}' /proc/loadavg 2>/dev/null || echo '0.00')"
    _load5="$(awk '{print $2}' /proc/loadavg 2>/dev/null || echo '0.00')"
    _load15="$(awk '{print $3}' /proc/loadavg 2>/dev/null || echo '0.00')"
    _cores="$(grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo 1)"
    [ "$_cores" -lt 1 ] 2>/dev/null && _cores=1

    # RAM & Swap (MB)
    _mem_tot="$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mem_free="$(awk '/MemFree/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mem_buf="$(awk '/Buffers/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mem_cac="$(awk '/^Cached:/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mem_avail="$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo $((_mem_free + _mem_buf + _mem_cac)))"
    _mem_used=$((_mem_tot - _mem_avail))
    [ "$_mem_used" -lt 0 ] && _mem_used=0

    # Disk /opt
    _disk_line="$(df -m /opt 2>/dev/null | awk 'NR==2{print $2 "|" $3 "|" $4 "|" $5}')"
    _disk_tot="$(printf '%s' "$_disk_line" | cut -d'|' -f1)"
    _disk_used="$(printf '%s' "$_disk_line" | cut -d'|' -f2)"
    _disk_free="$(printf '%s' "$_disk_line" | cut -d'|' -f3)"
    _disk_pct="$(printf '%s' "$_disk_line" | cut -d'|' -f4 | tr -d '%')"

    # Thermal (varsa)
    _temp="Desteklenmiyor"
    for tz in /sys/class/thermal/thermal_zone*/temp; do
        if [ -r "$tz" ]; then
            _raw_t="$(cat "$tz" 2>/dev/null | tr -cd '0-9')"
            if [ -n "$_raw_t" ] && [ "$_raw_t" -gt 1000 ] 2>/dev/null; then
                _temp="$((_raw_t / 1000)) °C"
                break
            elif [ -n "$_raw_t" ] && [ "$_raw_t" -gt 0 ] 2>/dev/null; then
                _temp="${_raw_t} °C"
                break
            fi
        fi
    done

    # WAN RX/TX (raw bytes + MB)
    _wan="$(get_wan_if)"
    _rx_b="0" _tx_b="0" _rx_mb="0" _tx_mb="0" _rx_err="0" _tx_err="0"
    if [ -r "/sys/class/net/${_wan}/statistics/rx_bytes" ]; then
        _rx_b="$(cat "/sys/class/net/${_wan}/statistics/rx_bytes" 2>/dev/null || echo 0)"
        _tx_b="$(cat "/sys/class/net/${_wan}/statistics/tx_bytes" 2>/dev/null || echo 0)"
        _rx_mb="$(awk -v b="$_rx_b" 'BEGIN{printf "%.2f", b/1048576}')"
        _tx_mb="$(awk -v b="$_tx_b" 'BEGIN{printf "%.2f", b/1048576}')"
        _rx_err="$(cat "/sys/class/net/${_wan}/statistics/rx_errors" 2>/dev/null || echo 0)"
        _tx_err="$(cat "/sys/class/net/${_wan}/statistics/tx_errors" 2>/dev/null || echo 0)"
    fi

    # Conntrack
    _ct_cur="$(cat /proc/sys/net/netfilter/nf_conntrack_count 2>/dev/null || echo 0)"
    _ct_max="$(cat /proc/sys/net/netfilter/nf_conntrack_max 2>/dev/null || echo 0)"

    # Servis durumları
    _nfq_ok="false"; pgrep -x nfqws2 >/dev/null 2>&1 && _nfq_ok="true"
    _web_ok="false"; pgrep -x lighttpd >/dev/null 2>&1 && _web_ok="true"
    _dns_ok="false"; pgrep -f "https-dns-proxy" >/dev/null 2>&1 && _dns_ok="true"

    _uptime="$(awk '{d=int($1/86400); h=int(($1%86400)/3600); m=int(($1%3600)/60); printf "%dg %ds %dd", d, h, m}' /proc/uptime 2>/dev/null || echo "-")"
    _kernel="$(uname -r 2>/dev/null || echo '-')"
    _arch="$(uname -m 2>/dev/null || echo '-')"

    # Anlık Ping (1.1.1.1 ve 8.8.8.8)
    _ping_cf="$(ping -c 1 -W 1 1.1.1.1 2>/dev/null | sed -n 's/.*time=\([0-9.]*\).*/\1/p' | head -n1)"
    _ping_gg="$(ping -c 1 -W 1 8.8.8.8 2>/dev/null | sed -n 's/.*time=\([0-9.]*\).*/\1/p' | head -n1)"
    [ -n "$_ping_cf" ] && _ping_cf="${_ping_cf} ms" || _ping_cf="Zaman aşımı"
    [ -n "$_ping_gg" ] && _ping_gg="${_ping_gg} ms" || _ping_gg="Zaman aşımı"

    cat <<EOF
{
  "ok": true,
  "enabled": true,
  "watchdog": "${WATCHDOG_ENABLED}",
  "uptime": "${_uptime}",
  "system": {
    "kernel": "${_kernel}",
    "arch": "${_arch}"
  },
  "ping": {
    "cloudflare": "${_ping_cf}",
    "google": "${_ping_gg}"
  },
  "cpu": {
    "cores": ${_cores},
    "load1": "${_load1}",
    "load5": "${_load5}",
    "load15": "${_load15}"
  },
  "memory": {
    "total_mb": ${_mem_tot:-0},
    "used_mb": ${_mem_used:-0},
    "free_mb": ${_mem_avail:-0},
    "cached_mb": ${_mem_cac:-0}
  },
  "disk": {
    "total_mb": ${_disk_tot:-0},
    "used_mb": ${_disk_used:-0},
    "free_mb": ${_disk_free:-0},
    "pct": ${_disk_pct:-0}
  },
  "temp": "${_temp}",
  "network": {
    "wan": "${_wan}",
    "rx_bytes": ${_rx_b:-0},
    "tx_bytes": ${_tx_b:-0},
    "rx_mb": "${_rx_mb}",
    "tx_mb": "${_tx_mb}",
    "rx_err": ${_rx_err:-0},
    "tx_err": ${_tx_err:-0},
    "conntrack_cur": ${_ct_cur:-0},
    "conntrack_max": ${_ct_max:-0}
  },
  "services": {
    "nfqws2": ${_nfq_ok},
    "lighttpd": ${_web_ok},
    "dns_proxy": ${_dns_ok}
  }
}
EOF
}

case "${1:-}" in
    metrics-json) metrics_json ;;
    install)      install_healthy ;;
    remove)       remove_healthy ;;
    watchdog)     run_watchdog ;;
    *)
        echo "Kullanım: $0 {metrics-json|install|remove|watchdog}"
        exit 1
        ;;
esac
