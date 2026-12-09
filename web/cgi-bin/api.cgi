#!/bin/sh
PATH=/opt/sbin:/opt/bin:/usr/sbin:/usr/bin:/sbin:/bin

ZPRO_DIR="/opt/zapret-pro"
ZPRO_CORE="${ZPRO_DIR}/scripts/zpro-core.sh"
ZPRO_CONF="${ZPRO_DIR}/config/zpro.conf"
ZPRO_CLIENTS="${ZPRO_DIR}/config/clients.txt"
ZPRO_LOG="${ZPRO_DIR}/logs/zpro.log"
IPSET_DIR="/opt/zapret2/ipset"
USER_LIST="${IPSET_DIR}/zapret-hosts-user.txt"
AUTO_LIST="${IPSET_DIR}/zapret-hosts-auto.txt"
EXCLUDE_LIST="${IPSET_DIR}/zapret-hosts-user-exclude.txt"

printf "Content-Type: application/json; charset=utf-8\r\n"
printf "Cache-Control: no-store\r\n\r\n"

urldecode() {
    printf '%s' "$1" | sed 's/+/ /g; s/%/\\x/g' | xargs -0 printf '%b' 2>/dev/null || printf '%s' "$1"
}

# Read POST body if present
BODY=""
if [ "${REQUEST_METHOD:-GET}" = "POST" ] && [ -n "${CONTENT_LENGTH:-}" ] && [ "$CONTENT_LENGTH" -gt 0 ] 2>/dev/null; then
    BODY="$(dd bs=1 count="$CONTENT_LENGTH" 2>/dev/null)"
fi

PARAMS="${QUERY_STRING:-}"
[ -n "$BODY" ] && PARAMS="${PARAMS}&${BODY}"

get_param() {
    _key="$1"
    _raw="$(printf '%s' "$PARAMS" | tr '&' '\n' | awk -F= -v k="$_key" '$1==k {sub(/^[^=]*=/,""); print; exit}')"
    urldecode "$_raw"
}

ACTION="$(get_param action)"

get_list_file() {
    case "$1" in
        user)    echo "$USER_LIST" ;;
        auto)    echo "$AUTO_LIST" ;;
        exclude) echo "$EXCLUDE_LIST" ;;
        clients) echo "$ZPRO_CLIENTS" ;;
        *)       echo "" ;;
    esac
}

case "$ACTION" in
    status)
        "$ZPRO_CORE" status-json
        ;;

    service)
        CMD="$(get_param cmd)"
        case "$CMD" in
            start|stop|restart)
                "$ZPRO_CORE" "$CMD" >/dev/null 2>&1
                printf '{"ok":true,"cmd":"%s"}\n' "$CMD"
                ;;
            *)
                echo '{"ok":false,"error":"Geçersiz komut"}'
                ;;
        esac
        ;;

    save_settings)
        # Mevcut config'i yükle
        [ -f "$ZPRO_CONF" ] && . "$ZPRO_CONF"
        
        _p="$(get_param dpi_profile)";   [ -n "$_p" ] && DPI_PROFILE="$_p"
        _q="$(get_param quic_mode)";     [ -n "$_q" ] && QUIC_MODE="$_q"
        _f="$(get_param filter_mode)";   [ -n "$_f" ] && FILTER_MODE="$_f"
        _s="$(get_param scope_mode)";    [ -n "$_s" ] && SCOPE_MODE="$_s"
        _sp="$(get_param stream_pack)";  [ -n "$_sp" ] && STREAM_PACK="$_sp"
        _v6="$(get_param ipv6_enabled)";[ -n "$_v6" ] && IPV6_ENABLED="$_v6"
        _wan="$(get_param wan_iface)";   [ -n "$_wan" ] && WAN_IFACE="$_wan"
        _cust="$(get_param custom_opt)"
        # custom_opt boş gönderilmiş olabilir, sadece has_custom=1 ise güncelle
        _hc="$(get_param has_custom)"
        [ "$_hc" = "1" ] && CUSTOM_OPT="$_cust"

        cat > "$ZPRO_CONF" <<EOF
DPI_PROFILE="${DPI_PROFILE:-tt_stream_opt}"
QUIC_MODE="${QUIC_MODE:-tcp_force}"
FILTER_MODE="${FILTER_MODE:-autohostlist}"
SCOPE_MODE="${SCOPE_MODE:-global}"
IPV6_ENABLED="${IPV6_ENABLED:-0}"
STREAM_PACK="${STREAM_PACK:-1}"
WAN_IFACE="${WAN_IFACE:-auto}"
CUSTOM_OPT="${CUSTOM_OPT:-}"
EOF
        "$ZPRO_CORE" restart >/dev/null 2>&1
        echo '{"ok":true}'
        ;;

    get_list)
        _type="$(get_param type)"
        _file="$(get_list_file "$_type")"
        if [ -z "$_file" ]; then
            echo '{"ok":false,"items":[]}'
            exit 0
        fi
        touch "$_file" 2>/dev/null
        printf '{"ok":true,"items":['
        _first=1
        grep -vE '^(#|$)' "$_file" 2>/dev/null | head -n 300 | while IFS= read -r line; do
            _clean="$(printf '%s' "$line" | tr -d '\r' | sed 's/"/\\"/g')"
            if [ "$_first" = "1" ]; then
                printf '"%s"' "$_clean"
                _first=0
            else
                printf ',"%s"' "$_clean"
            fi
        done
        printf ']}\n'
        ;;

    add_list)
        _type="$(get_param type)"
        _raw_item="$(get_param item)"
        # Tam URL yapıştırıldıysa (https://site.com/yol?x=1) yalnızca domain/IP al
        _item="$(printf '%s' "$_raw_item" | sed 's|^https\?://||I; s|/.*||; s|?.*||; s|:.*||' | tr -cd 'a-zA-Z0-9.-' | tr 'A-Z' 'a-z')"
        _file="$(get_list_file "$_type")"
        if [ -z "$_file" ] || [ -z "$_item" ]; then
            echo '{"ok":false,"error":"Geçersiz veri"}'
            exit 0
        fi
        touch "$_file" 2>/dev/null
        if ! grep -qxF "$_item" "$_file" 2>/dev/null; then
            echo "$_item" >> "$_file"
            [ -f "$ZPRO_CONF" ] && . "$ZPRO_CONF"
            if [ "$_type" = "clients" ] && [ "${SCOPE_MODE:-global}" = "smart" ]; then
                "$ZPRO_CORE" apply-firewall >/dev/null 2>&1
            elif [ "$_type" != "clients" ] && [ "${FILTER_MODE:-none}" != "none" ]; then
                "$ZPRO_CORE" restart >/dev/null 2>&1
            fi
        fi
        echo '{"ok":true}'
        ;;

    del_list)
        _type="$(get_param type)"
        _item="$(get_param item | tr -cd 'a-zA-Z0-9.:/-')"
        _file="$(get_list_file "$_type")"
        if [ -z "$_file" ] || [ -z "$_item" ] || [ ! -f "$_file" ]; then
            echo '{"ok":false,"error":"Bulunamadı"}'
            exit 0
        fi
        grep -vxF "$_item" "$_file" > "${_file}.tmp" 2>/dev/null && mv "${_file}.tmp" "$_file"
        [ -f "$ZPRO_CONF" ] && . "$ZPRO_CONF"
        if [ "$_type" = "clients" ] && [ "${SCOPE_MODE:-global}" = "smart" ]; then
            "$ZPRO_CORE" apply-firewall >/dev/null 2>&1
        elif [ "$_type" != "clients" ] && [ "${FILTER_MODE:-none}" != "none" ]; then
            "$ZPRO_CORE" restart >/dev/null 2>&1
        fi
        echo '{"ok":true}'
        ;;

    clear_auto)
        : > "$AUTO_LIST"
        "$ZPRO_CORE" restart >/dev/null 2>&1
        echo '{"ok":true}'
        ;;

    test_domain)
        _dom="$(get_param domain)"
        "$ZPRO_CORE" test-domain "$_dom"
        ;;

    auto_blockcheck)
        _dom="$(get_param domain)"
        "$ZPRO_CORE" auto-blockcheck "${_dom:-discord.com}" json
        ;;

    auto_isp)
        "$ZPRO_CORE" auto-isp json
        ;;

    lan_devices)
        "$ZPRO_CORE" lan-devices
        ;;

    health_check)
        "$ZPRO_CORE" health-check
        ;;

    factory_reset)
        "$ZPRO_CORE" factory-reset >/dev/null 2>&1
        echo '{"ok":true}'
        ;;

    dns_status)
        if [ -x "${ZPRO_DIR}/scripts/zpro-plugins.sh" ]; then
            "${ZPRO_DIR}/scripts/zpro-plugins.sh" status-json
        else
            echo '{"ok":false,"pkg_installed":false,"running":false,"enabled":"0","provider":"","provider_name":"Eklenti Modülü Eksik","system_dns":"Modem Varsayılanı"}'
        fi
        ;;

    dns_install)
        _prov="$(get_param provider)"
        _curl="$(get_param custom_url)"
        _out="$("${ZPRO_DIR}/scripts/zpro-plugins.sh" install "$_prov" "$_curl" 2>&1)"
        _rc=$?
        _esc="$(printf '%s' "$_out" | tr -d '\000-\037\177' | sed 's/\\/\\\\/g; s/"/\\"/g')"
        if [ "$_rc" -eq 0 ]; then
            printf '{"ok":true,"msg":"%s"}\n' "$_esc"
        else
            printf '{"ok":false,"error":"%s"}\n' "$_esc"
        fi
        ;;

    dns_remove)
        _mode="$(get_param mode)"
        _out="$("${ZPRO_DIR}/scripts/zpro-plugins.sh" remove "$_mode" 2>&1)"
        _esc="$(printf '%s' "$_out" | tr -d '\000-\037\177' | sed 's/\\/\\\\/g; s/"/\\"/g')"
        printf '{"ok":true,"msg":"%s"}\n' "$_esc"
        ;;

    healthy_status)
        if [ ! -x "${ZPRO_DIR}/scripts/zpro-healthy.sh" ]; then
            curl -fsSL "https://raw.githubusercontent.com/Zaptomark/keenetic-zapret-pro/main/scripts/zpro-healthy.sh" -o "${ZPRO_DIR}/scripts/zpro-healthy.sh" 2>/dev/null && chmod +x "${ZPRO_DIR}/scripts/zpro-healthy.sh" 2>/dev/null
        fi
        if [ -x "${ZPRO_DIR}/scripts/zpro-healthy.sh" ]; then
            "${ZPRO_DIR}/scripts/zpro-healthy.sh" metrics-json
        else
            echo '{"ok":false,"enabled":false,"error":"zpro-healthy.sh modülü bulunamadı, Güncelle butonuna basın."}'
        fi
        ;;

    healthy_install)
        if [ ! -x "${ZPRO_DIR}/scripts/zpro-healthy.sh" ]; then
            curl -fsSL "https://raw.githubusercontent.com/Zaptomark/keenetic-zapret-pro/main/scripts/zpro-healthy.sh" -o "${ZPRO_DIR}/scripts/zpro-healthy.sh" 2>/dev/null && chmod +x "${ZPRO_DIR}/scripts/zpro-healthy.sh" 2>/dev/null
        fi
        if [ ! -x "${ZPRO_DIR}/scripts/zpro-healthy.sh" ]; then
            echo '{"ok":false,"error":"zpro-healthy.sh indirilemedi! Lütfen önce üstten Güncelle butonuna basın."}'
            exit 0
        fi
        _out="$("${ZPRO_DIR}/scripts/zpro-healthy.sh" install 2>&1)"
        _rc=$?
        _esc="$(printf '%s' "$_out" | tr -d '\000-\037\177' | sed 's/\\/\\\\/g; s/"/\\"/g')"
        if [ "$_rc" -eq 0 ]; then
            printf '{"ok":true,"msg":"%s"}\n' "$_esc"
        else
            printf '{"ok":false,"error":"%s"}\n' "$_esc"
        fi
        ;;

    healthy_remove)
        if [ -x "${ZPRO_DIR}/scripts/zpro-healthy.sh" ]; then
            _out="$("${ZPRO_DIR}/scripts/zpro-healthy.sh" remove 2>&1)"
            _esc="$(printf '%s' "$_out" | tr -d '\000-\037\177' | sed 's/\\/\\\\/g; s/"/\\"/g')"
            printf '{"ok":true,"msg":"%s"}\n' "$_esc"
        else
            echo '{"ok":false,"error":"Modül bulunamadı."}'
        fi
        ;;

    logs)
        printf '{"ok":true,"lines":['
        if [ -f "$ZPRO_LOG" ]; then
            _first=1
            tail -n 60 "$ZPRO_LOG" 2>/dev/null | while IFS= read -r line; do
                _esc="$(printf '%s' "$line" | tr -d '\000-\037\177' | sed 's/\\/\\\\/g; s/"/\\"/g')"
                if [ "$_first" = "1" ]; then
                    printf '"%s"' "$_esc"
                    _first=0
                else
                    printf ',"%s"' "$_esc"
                fi
            done
        fi
        printf ']}\n'
        ;;

    clear_logs)
        : > "$ZPRO_LOG" 2>/dev/null || true
        echo '{"ok":true}'
        ;;

    update)
        if "$ZPRO_CORE" update >/dev/null 2>&1; then
            echo '{"ok":true}'
        else
            echo '{"ok":false,"error":"Güncelleme başarısız, logları kontrol edin."}'
        fi
        ;;

    *)
        echo '{"ok":false,"error":"Bilinmeyen API isteği"}'
        ;;
esac
