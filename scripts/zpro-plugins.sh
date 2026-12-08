#!/bin/sh
# ==============================================================================
# Keenetic Zapret Pro (ZPro) - Eklenti & Gizlilik DNS Yöneticisi
# ==============================================================================

PATH=/opt/sbin:/opt/bin:/usr/sbin:/usr/bin:/sbin:/bin

ZPRO_DIR="/opt/zapret-pro"
DNS_CONF="${ZPRO_DIR}/config/dns_plugin.conf"
ZPRO_LOG="${ZPRO_DIR}/logs/zpro.log"
DOH_PORT="5053"

mkdir -p "${ZPRO_DIR}/config" "${ZPRO_DIR}/logs" 2>/dev/null

log_dns() {
    _ts="$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null || echo 'now')"
    printf '[%s] [DNS-Plugin] %s\n' "$_ts" "$1" >> "$ZPRO_LOG"
}

get_provider_meta() {
    # $1 = provider id -> outputs "name|doh_url|bootstrap"
    case "$1" in
        cloudflare)
            echo "Cloudflare DoH (1.1.1.1)|https://cloudflare-dns.com/dns-query|1.1.1.1,1.0.0.1"
            ;;
        cloudflare_family)
            echo "Cloudflare Aile Koruması (1.1.1.3)|https://family.cloudflare-dns.com/dns-query|1.1.1.3,1.0.0.3"
            ;;
        adguard)
            echo "AdGuard DNS (Reklam & İzleyici Engelli)|https://dns.adguard-dns.com/dns-query|94.140.14.14,94.140.15.15"
            ;;
        quad9)
            echo "Quad9 Güvenlik Odaklı (9.9.9.9)|https://dns.quad9.net/dns-query|9.9.9.9,149.112.112.112"
            ;;
        mullvad)
            echo "Mullvad Sıfır Kayıt (Gizlilik)|https://dns.mullvad.net/dns-query|194.242.2.2"
            ;;
        custom)
            echo "Özel DoH Sunucusu|${CUSTOM_DOH_URL:-https://cloudflare-dns.com/dns-query}|1.1.1.1,9.9.9.9"
            ;;
        *)
            echo ""
            ;;
    esac
}

load_dns_conf() {
    DNS_ENABLED="0"
    DNS_PROVIDER=""
    CUSTOM_DOH_URL=""
    [ -f "$DNS_CONF" ] && . "$DNS_CONF"
}

save_dns_conf() {
    cat > "$DNS_CONF" <<EOF
DNS_ENABLED="${DNS_ENABLED}"
DNS_PROVIDER="${DNS_PROVIDER}"
CUSTOM_DOH_URL="${CUSTOM_DOH_URL}"
EOF
}

clear_dns_firewall() {
    while iptables -t nat -D PREROUTING -j ZPRO_DNS 2>/dev/null; do :; done
    iptables -t nat -F ZPRO_DNS 2>/dev/null || true
    iptables -t nat -X ZPRO_DNS 2>/dev/null || true
}

apply_dns_firewall() {
    load_dns_conf
    clear_dns_firewall
    [ "$DNS_ENABLED" = "1" ] || return 0
    pgrep -f "https-dns-proxy" >/dev/null 2>&1 || return 0

    iptables -t nat -N ZPRO_DNS 2>/dev/null || true
    iptables -t nat -F ZPRO_DNS 2>/dev/null || true
    # Yalnızca yerel ağdan (br0) gelen 53. port DNS isteklerini şifreli DoH vekiline yönlendir
    iptables -t nat -A ZPRO_DNS -i br0 -p udp --dport 53 -j REDIRECT --to-ports "$DOH_PORT" 2>/dev/null || true
    iptables -t nat -A ZPRO_DNS -i br0 -p tcp --dport 53 -j REDIRECT --to-ports "$DOH_PORT" 2>/dev/null || true
    iptables -t nat -I PREROUTING 1 -j ZPRO_DNS 2>/dev/null || true
}

stop_dns_plugin() {
    clear_dns_firewall
    killall https-dns-proxy 2>/dev/null || true
    /opt/etc/init.d/S50https-dns-proxy stop >/dev/null 2>&1 || true
}

start_dns_plugin() {
    load_dns_conf
    [ "$DNS_ENABLED" = "1" ] || return 0
    [ -n "$DNS_PROVIDER" ] || return 0

    if ! command -v https-dns-proxy >/dev/null 2>&1; then
        log_dns "HATA: https-dns-proxy kurulu değil."
        return 1
    fi

    _meta="$(get_provider_meta "$DNS_PROVIDER")"
    [ -z "$_meta" ] && return 1
    _url="$(printf '%s' "$_meta" | cut -d'|' -f2)"
    _bs="$(printf '%s' "$_meta" | cut -d'|' -f3)"

    stop_dns_plugin
    # 0.0.0.0 üzerinde dinle (yalnızca br0 PREROUTING REDIRECT ile erişilir)
    https-dns-proxy -d -a 0.0.0.0 -p "$DOH_PORT" -r "$_url" -b "$_bs" >/dev/null 2>&1 || \
    https-dns-proxy -a 0.0.0.0 -p "$DOH_PORT" -r "$_url" -b "$_bs" >/dev/null 2>&1 &
    sleep 1
    apply_dns_firewall
    log_dns "Gizlilik DNS başlatıldı: $DNS_PROVIDER ($_url)"
}

install_dns_plugin() {
    _prov="${1:-cloudflare}"
    _curl="${2:-}"

    _meta="$(get_provider_meta "$_prov")"
    if [ -z "$_meta" ]; then
        echo "[HATA] Geçersiz DNS paketi: $_prov"
        return 1
    fi

    if ! command -v https-dns-proxy >/dev/null 2>&1; then
        echo "[INFO] OPKG üzerinden 'https-dns-proxy' paketi kuruluyor..."
        opkg update >/dev/null 2>&1 || true
        if ! opkg install https-dns-proxy >/dev/null 2>&1; then
            echo "[HATA] https-dns-proxy kurulamadı! İnternet ve OPKG bağlantısını kontrol edin."
            return 1
        fi
        # Varsayılan init betiğinin bizim ayarımızla çakışmasını önle
        chmod -x /opt/etc/init.d/S50https-dns-proxy 2>/dev/null || true
    fi

    DNS_ENABLED="1"
    DNS_PROVIDER="$_prov"
    [ "$_prov" = "custom" ] && [ -n "$_curl" ] && CUSTOM_DOH_URL="$_curl"
    save_dns_conf

    start_dns_plugin
    echo "[OK] $(printf '%s' "$_meta" | cut -d'|' -f1) kuruldu ve aktif edildi!"
}

remove_dns_plugin() {
    stop_dns_plugin
    DNS_ENABLED="0"
    DNS_PROVIDER=""
    save_dns_conf
    if [ "${1:-}" = "purge" ]; then
        opkg remove https-dns-proxy >/dev/null 2>&1 || true
        echo "[OK] Gizlilik DNS eklentisi ve https-dns-proxy paketi sistemden kaldırıldı."
    else
        echo "[OK] Gizlilik DNS eklentisi devre dışı bırakıldı, modem varsayılan DNS'ine dönüldü."
    fi
    log_dns "Gizlilik DNS devre dışı bırakıldı."
}

get_system_dns() {
    # Keenetic varsayılan DNS sunucularını oku
    _sys=""
    if command -v ndmc >/dev/null 2>&1; then
        _sys="$(ndmc -c "show dns-proxy" 2>/dev/null | awk '/server:|upstream:/{print $2}' | tr '\n' ',' | sed 's/,$//')"
    fi
    if [ -z "$_sys" ] && [ -r /etc/resolv.conf ]; then
        _sys="$(awk '/^nameserver/{print $2}' /etc/resolv.conf 2>/dev/null | tr '\n' ',' | sed 's/,$//')"
    fi
    _clean="$(printf '%s' "${_sys:-Modem Varsayılanı (Otomatik)}" | tr -d '\000-\037\177' | sed 's/"/\\"/g')"
    echo "$_clean"
}

status_json() {
    load_dns_conf
    _pkg_ok="false"
    command -v https-dns-proxy >/dev/null 2>&1 && _pkg_ok="true"
    _running="false"
    pgrep -f "https-dns-proxy" >/dev/null 2>&1 && _running="true"
    _sys_dns="$(get_system_dns | tr -d '\r' | sed 's/"/\\"/g')"
    _prov_name="Yok (Modem Varsayılanı)"
    _prov_url=""
    if [ "$DNS_ENABLED" = "1" ] && [ -n "$DNS_PROVIDER" ]; then
        _m="$(get_provider_meta "$DNS_PROVIDER")"
        _prov_name="$(printf '%s' "$_m" | cut -d'|' -f1)"
        _prov_url="$(printf '%s' "$_m" | cut -d'|' -f2)"
    fi
    _safe_custom="$(printf '%s' "$CUSTOM_DOH_URL" | sed 's/\\/\\\\/g; s/"/\\"/g')"

    cat <<EOF
{
  "ok": true,
  "pkg_installed": ${_pkg_ok},
  "running": ${_running},
  "enabled": "${DNS_ENABLED}",
  "provider": "${DNS_PROVIDER}",
  "provider_name": "${_prov_name}",
  "provider_url": "${_prov_url}",
  "custom_url": "${_safe_custom}",
  "system_dns": "${_sys_dns}"
}
EOF
}

case "${1:-}" in
    status-json)    status_json ;;
    install)        install_dns_plugin "${2:-cloudflare}" "${3:-}" ;;
    start)          start_dns_plugin ;;
    stop)           stop_dns_plugin ;;
    apply-firewall) apply_dns_firewall ;;
    remove)         remove_dns_plugin "${2:-}" ;;
    *)
        echo "Kullanım: $0 {status-json|install <provider> [url]|start|stop|apply-firewall|remove [purge]}"
        exit 1
        ;;
esac
