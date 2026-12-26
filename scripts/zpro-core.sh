#!/bin/sh
# ==============================================================================
# Keenetic Zapret Pro (ZPro) - Çekirdek Motor
# ==============================================================================

PATH=/opt/sbin:/opt/bin:/usr/sbin:/usr/bin:/sbin:/bin

ZPRO_DIR="/opt/zapret-pro"
ZPRO_CONF="${ZPRO_DIR}/config/zpro.conf"
ZPRO_CLIENTS="${ZPRO_DIR}/config/clients.txt"
ZPRO_LOG="${ZPRO_DIR}/logs/zpro.log"
ZAPRET_DIR="/opt/zapret2"
ZAPRET_CONF="${ZAPRET_DIR}/config"
NFQWS_BIN="${ZAPRET_DIR}/nfq2/nfqws2"
IPSET_DIR="${ZAPRET_DIR}/ipset"
USER_LIST="${IPSET_DIR}/zapret-hosts-user.txt"
AUTO_LIST="${IPSET_DIR}/zapret-hosts-auto.txt"
EXCLUDE_LIST="${IPSET_DIR}/zapret-hosts-user-exclude.txt"

NFQ_NUM="200"
ZPRO_MARK="0x40000000"

mkdir -p "${ZPRO_DIR}/config" "${ZPRO_DIR}/logs" "$IPSET_DIR" 2>/dev/null

log_msg() {
    _ts="$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null || echo 'now')"
    printf '[%s] %s\n' "$_ts" "$1" >> "$ZPRO_LOG"
    # Log dosyasını max 500 satırda tut
    if [ -f "$ZPRO_LOG" ]; then
        _lc="$(wc -l < "$ZPRO_LOG" 2>/dev/null || echo 0)"
        if [ "$_lc" -gt 600 ]; then
            tail -n 400 "$ZPRO_LOG" > "${ZPRO_LOG}.tmp" && mv "${ZPRO_LOG}.tmp" "$ZPRO_LOG"
        fi
    fi
}

load_conf() {
    # Varsayılanlar (TT 1000M Fiber & Yayın Stabilitesi)
    DPI_PROFILE="tt_stream_opt"
    QUIC_MODE="tcp_force"
    FILTER_MODE="none"
    SCOPE_MODE="global"
    IPV6_ENABLED="0"
    STREAM_PACK="1"
    WAN_IFACE="auto"
    CUSTOM_OPT=""

    [ -f "$ZPRO_CONF" ] && . "$ZPRO_CONF"
}

save_conf() {
    cat > "$ZPRO_CONF" <<EOF
DPI_PROFILE="${DPI_PROFILE}"
QUIC_MODE="${QUIC_MODE}"
FILTER_MODE="${FILTER_MODE}"
SCOPE_MODE="${SCOPE_MODE}"
IPV6_ENABLED="${IPV6_ENABLED}"
STREAM_PACK="${STREAM_PACK}"
WAN_IFACE="${WAN_IFACE}"
CUSTOM_OPT="${CUSTOM_OPT}"
EOF
}

init_defaults() {
    if [ ! -f "$ZPRO_CONF" ]; then
        load_conf
        save_conf
    else
        load_conf
    fi
    touch "$USER_LIST" "$AUTO_LIST" "$EXCLUDE_LIST" "$ZPRO_CLIENTS" 2>/dev/null
    sync_lists
    log_msg "Varsayılan yapılandırma hazırlandı (Profil: $DPI_PROFILE, QUIC: $QUIC_MODE)."
}

get_wan_iface() {
    if [ "${WAN_IFACE:-auto}" != "auto" ] && [ -n "${WAN_IFACE:-}" ]; then
        echo "$WAN_IFACE"
        return 0
    fi
    _if="$(ip route show default 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev"){print $(i+1); exit}}')"
    [ -z "$_if" ] && _if="$(ip -4 route show 2>/dev/null | awk '/default/{for(i=1;i<=NF;i++) if($i=="dev"){print $(i+1); exit}}')"
    echo "${_if:-eth3}"
}

sync_lists() {
    load_conf
    touch "$USER_LIST" "$EXCLUDE_LIST" "$AUTO_LIST" 2>/dev/null

    # Önceki sürümden kalmış bozuk/çok uzun URL satırlarını otomatik temizle
    for _lf in "$USER_LIST" "$EXCLUDE_LIST"; do
        if [ -s "$_lf" ]; then
            awk 'length($0) <= 80 && $0 !~ /^https?3a2f/' "$_lf" > "${_lf}.clean" 2>/dev/null && mv "${_lf}.clean" "$_lf"
        fi
    done

    # Yayın donmasına yol açan video CDN'lerini kullanıcı/auto listesinden temizle (exclude üzerinden temiz akış)
    for _lf in "$USER_LIST" "$AUTO_LIST"; do
        if [ -s "$_lf" ]; then
            grep -vxE 'live-video\.net|ttvnw\.net|jtvnw\.net|googlevideo\.com|kick\.com|twitch\.tv' "$_lf" > "${_lf}.clean" 2>/dev/null || : > "${_lf}.clean"
            mv "${_lf}.clean" "$_lf"
        fi
    done

    # Varsayılan exclude listesini ekle (yoksa)
    if [ -f "${ZPRO_DIR}/lists/exclude-default.txt" ]; then
        while IFS= read -r dom || [ -n "$dom" ]; do
            case "$dom" in
                ""|\#*) continue ;;
            esac
            if ! grep -qxF "$dom" "$EXCLUDE_LIST" 2>/dev/null; then
                echo "$dom" >> "$EXCLUDE_LIST"
            fi
        done < "${ZPRO_DIR}/lists/exclude-default.txt"
    fi

    # Yayın & CDN paketi aktifse streaming-cdn.txt domainlerini ekle
    if [ "$STREAM_PACK" = "1" ] && [ -f "${ZPRO_DIR}/lists/streaming-cdn.txt" ]; then
        while IFS= read -r dom || [ -n "$dom" ]; do
            case "$dom" in
                ""|\#*) continue ;;
            esac
            if ! grep -qxF "$dom" "$USER_LIST" 2>/dev/null; then
                echo "$dom" >> "$USER_LIST"
            fi
        done < "${ZPRO_DIR}/lists/streaming-cdn.txt"
    fi
}

build_nfqws_opt() {
    load_conf
    _hl=""
    case "$FILTER_MODE" in
        hostlist|autohostlist|none) _hl="<HOSTLIST>" ;;
        *) _hl="" ;;
    esac

    _quic_opt=""
    if [ "$QUIC_MODE" = "bypass" ]; then
        _quic_opt=" --new --filter-udp=443 ${_hl} --filter-l7=quic --payload=quic_initial --lua-desync=fake:blob=fake_default_quic:ip_ttl=3:repeats=4"
    fi

    case "$DPI_PROFILE" in
        tt_stream_opt)
            # TT 1000M Fiber Yayın & Akış Modu: Multisplit (fake TTL olmadan CDN'leri bozmaz)
            _http="--filter-tcp=80 ${_hl} --filter-l7=http --payload=http_req --lua-desync=http_hostcase:spell=hoSt"
            _tls="--filter-tcp=443 ${_hl} --filter-l7=tls --payload=tls_client_hello --lua-desync=multisplit:pos=1,sniext+1:seqovl=1"
            echo "${_http} --new ${_tls}${_quic_opt}"
            ;;
        tt_fiber_ttl3)
            # TT Fiber Dengeli: TTL3 Fake + Multisplit
            _http="--filter-tcp=80 ${_hl} --filter-l7=http --payload=http_req --lua-desync=fake:blob=fake_default_http:ip_ttl=3:repeats=1"
            _tls="--filter-tcp=443 ${_hl} --filter-l7=tls --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:ip_ttl=3:repeats=1 --lua-desync=multisplit:pos=1,sniext+1"
            echo "${_http} --new ${_tls}${_quic_opt}"
            ;;
        tt_fiber_ttl2)
            # Klasik TT Fiber TTL2 Fake
            _http="--filter-tcp=80 ${_hl} --filter-l7=http --payload=http_req --lua-desync=fake:blob=fake_default_http:ip_ttl=2:repeats=1"
            _tls="--filter-tcp=443 ${_hl} --filter-l7=tls --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:ip_ttl=2:repeats=1"
            echo "${_http} --new ${_tls}${_quic_opt}"
            ;;
        tt_aggressive)
            # Agresif: Multidisorder + Seqovl
            _http="--filter-tcp=80 ${_hl} --filter-l7=http --payload=http_req --lua-desync=http_unixeol"
            _tls="--filter-tcp=443 ${_hl} --filter-l7=tls --payload=tls_client_hello --lua-desync=multidisorder:pos=2,sniext+1:seqovl=1"
            echo "${_http} --new ${_tls}${_quic_opt}"
            ;;
        superonline_fiber)
            # Superonline Fiber: Hostcase + TTL6 Multisplit
            _http="--filter-tcp=80 ${_hl} --filter-l7=http --payload=http_req --lua-desync=http_hostcase:spell=hoSt"
            _tls="--filter-tcp=443 ${_hl} --filter-l7=tls --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:ip_ttl=6:repeats=1 --lua-desync=multisplit:pos=1,sniext+1"
            echo "${_http} --new ${_tls}${_quic_opt}"
            ;;
        turknet_gigafiber)
            # TurkNet GigaFiber / VDSL: Temiz Multisplit
            _http="--filter-tcp=80 ${_hl} --filter-l7=http --payload=http_req --lua-desync=http_hostcase:spell=hoSt"
            _tls="--filter-tcp=443 ${_hl} --filter-l7=tls --payload=tls_client_hello --lua-desync=multisplit:pos=1,sniext+1:seqovl=1"
            echo "${_http} --new ${_tls}${_quic_opt}"
            ;;
        kablonet)
            # Kablonet / Türksat: Multidisorder
            _http="--filter-tcp=80 ${_hl} --filter-l7=http --payload=http_req --lua-desync=http_unixeol"
            _tls="--filter-tcp=443 ${_hl} --filter-l7=tls --payload=tls_client_hello --lua-desync=multidisorder:pos=2,sniext+1:seqovl=1"
            echo "${_http} --new ${_tls}${_quic_opt}"
            ;;
        vodafone)
            # Vodafone Net: UnixEOL + TTL4 Multisplit
            _http="--filter-tcp=80 ${_hl} --filter-l7=http --payload=http_req --lua-desync=http_unixeol"
            _tls="--filter-tcp=443 ${_hl} --filter-l7=tls --payload=tls_client_hello --lua-desync=multisplit:pos=2,sniext+1:ip_ttl=4"
            echo "${_http} --new ${_tls}${_quic_opt}"
            ;;
        custom)
            echo "${CUSTOM_OPT}"
            ;;
        passthrough|*)
            echo ""
            ;;
    esac
}

sync_zapret_config() {
    load_conf
    _opt="$(build_nfqws_opt)"
    _dis_v6="1"
    [ "$IPV6_ENABLED" = "1" ] && _dis_v6="0"

    cat > "$ZAPRET_CONF" <<EOF
# ZPro tarafından otomatik yönetilir
MODE_FILTER=${FILTER_MODE}
DISABLE_IPV6=${_dis_v6}
NFQWS2_ENABLE=1
NFQWS2_PORTS_TCP=80,443
NFQWS2_PORTS_UDP=443
NFQWS2_TCP_PKT_OUT=6
NFQWS2_TCP_PKT_IN=2
NFQWS2_UDP_PKT_OUT=3
NFQWS2_UDP_PKT_IN=2
NFQWS2_OPT="${_opt}"
EOF
}

load_kmods() {
    for mod in xt_NFQUEUE xt_connbytes xt_multiport nfnetlink_queue xt_mark; do
        modprobe "$mod" 2>/dev/null || insmod "/lib/modules/$(uname -r)/${mod}.ko" 2>/dev/null || true
    done
}

clear_firewall() {
    # ZPro mangle kurallarını temizle
    while iptables -t mangle -D POSTROUTING -j ZPRO_OUT 2>/dev/null; do :; done
    while iptables -t mangle -D PREROUTING -j ZPRO_IN 2>/dev/null; do :; done
    iptables -t mangle -F ZPRO_OUT 2>/dev/null || true
    iptables -t mangle -X ZPRO_OUT 2>/dev/null || true
    iptables -t mangle -F ZPRO_IN 2>/dev/null || true
    iptables -t mangle -X ZPRO_IN 2>/dev/null || true

    # QUIC DROP/REJECT kurallarını temizle
    while iptables -t filter -D FORWARD -j ZPRO_QUIC 2>/dev/null; do :; done
    iptables -t filter -F ZPRO_QUIC 2>/dev/null || true
    iptables -t filter -X ZPRO_QUIC 2>/dev/null || true
}

setup_ipset_clients() {
    load_conf
    ipset create zpro_clients hash:ip -exist 2>/dev/null || true
    ipset flush zpro_clients 2>/dev/null || true
    if [ -f "$ZPRO_CLIENTS" ]; then
        while IFS= read -r ip || [ -n "$ip" ]; do
            case "$ip" in
                ""|\#*) continue ;;
            esac
            ipset add zpro_clients "$ip" -exist 2>/dev/null || true
        done < "$ZPRO_CLIENTS"
    fi
}

apply_firewall() {
    # Paralel NDM netfilter kancası çakışmalarını önle (max 3sn bekle)
    _fw_lock="/tmp/zpro-fw.lock"
    _w=0
    while ! mkdir "$_fw_lock" 2>/dev/null; do
        _w=$((_w + 1))
        [ "$_w" -ge 6 ] && { rmdir "$_fw_lock" 2>/dev/null || true; break; }
        sleep 1
    done

    load_conf
    clear_firewall
    if [ "$DPI_PROFILE" = "passthrough" ]; then
        rmdir "$_fw_lock" 2>/dev/null || true
        return 0
    fi

    _wan="$(get_wan_iface)"
    setup_ipset_clients

    # 1. QUIC Kontrolü (TCP'ye Zorla: UDP 443 REJECT/DROP -> Yayın donmalarını çözer)
    if [ "$QUIC_MODE" = "tcp_force" ]; then
        iptables -t filter -N ZPRO_QUIC 2>/dev/null || true
        iptables -t filter -F ZPRO_QUIC 2>/dev/null || true
        if [ "$SCOPE_MODE" = "smart" ]; then
            iptables -t filter -A ZPRO_QUIC -o "$_wan" -p udp --dport 443 -m set --match-set zpro_clients src -j REJECT --reject-with icmp-port-unreachable 2>/dev/null || \
            iptables -t filter -A ZPRO_QUIC -o "$_wan" -p udp --dport 443 -m set --match-set zpro_clients src -j DROP 2>/dev/null || true
        else
            iptables -t filter -A ZPRO_QUIC -o "$_wan" -p udp --dport 443 -j REJECT --reject-with icmp-port-unreachable 2>/dev/null || \
            iptables -t filter -A ZPRO_QUIC -o "$_wan" -p udp --dport 443 -j DROP 2>/dev/null || true
        fi
        iptables -t filter -I FORWARD 1 -j ZPRO_QUIC 2>/dev/null || true
    fi

    # 2. NFQUEUE Yönlendirmesi (1000M Fiber için connbytes 1:10 optimizasyonu)
    iptables -t mangle -N ZPRO_OUT 2>/dev/null || true
    iptables -t mangle -F ZPRO_OUT 2>/dev/null || true
    iptables -t mangle -N ZPRO_IN 2>/dev/null || true
    iptables -t mangle -F ZPRO_IN 2>/dev/null || true

    # nfqws2'nin kendi enjekte ettiği paketleri tekrar kuyruğa sokma
    iptables -t mangle -A ZPRO_OUT -m mark --mark ${ZPRO_MARK}/${ZPRO_MARK} -j RETURN

    _src_match=""
    [ "$SCOPE_MODE" = "smart" ] && _src_match="-m set --match-set zpro_clients src"

    # TCP 80, 443 (sadece ilk 8 paket nfqws2'ye gider: autohostlist retransmission tespiti + 1000Mbps akış çekirdekten geçer!)
    iptables -t mangle -A ZPRO_OUT -o "$_wan" $_src_match -p tcp -m multiport --dports 80,443 -m connbytes --connbytes 1:8 --connbytes-dir original --connbytes-mode packets -j NFQUEUE --queue-num "$NFQ_NUM" --queue-bypass 2>/dev/null || \
    iptables -t mangle -A ZPRO_OUT -o "$_wan" $_src_match -p tcp -m multiport --dports 80,443 -j NFQUEUE --queue-num "$NFQ_NUM" --queue-bypass

    # Gelen SYN-ACK / RST / Redirect paketleri (ilk 3 paket — hızlı autohostlist tespiti, minimum CPU yükü)
    iptables -t mangle -A ZPRO_IN -i "$_wan" -p tcp -m multiport --sports 80,443 -m connbytes --connbytes 1:3 --connbytes-dir reply --connbytes-mode packets -j NFQUEUE --queue-num "$NFQ_NUM" --queue-bypass 2>/dev/null || true

    # Eğer QUIC bypass seçiliyse UDP 443'ü de NFQUEUE'ya yönlendir
    if [ "$QUIC_MODE" = "bypass" ]; then
        iptables -t mangle -A ZPRO_OUT -o "$_wan" $_src_match -p udp --dport 443 -m connbytes --connbytes 1:4 --connbytes-dir original --connbytes-mode packets -j NFQUEUE --queue-num "$NFQ_NUM" --queue-bypass 2>/dev/null || \
        iptables -t mangle -A ZPRO_OUT -o "$_wan" $_src_match -p udp --dport 443 -j NFQUEUE --queue-num "$NFQ_NUM" --queue-bypass
    fi

    iptables -t mangle -I POSTROUTING 1 -j ZPRO_OUT
    iptables -t mangle -I PREROUTING 1 -j ZPRO_IN
    rmdir "$_fw_lock" 2>/dev/null || true
}

start_nfqws() {
    load_conf
    if [ "$DPI_PROFILE" = "passthrough" ]; then
        log_msg "Geçiş modu (passthrough) aktif; nfqws2 başlatılmadı."
        return 0
    fi
    if [ ! -x "$NFQWS_BIN" ]; then
        log_msg "HATA: nfqws2 bulunamadı ($NFQWS_BIN)."
        return 1
    fi

    sync_lists
    sync_zapret_config

    _raw_opt="$(build_nfqws_opt)"
    # <HOSTLIST> placeholder'ını gerçek zapret2 argümanlarına dönüştür
    _hl_args=""
    case "$FILTER_MODE" in
        hostlist)
            _hl_args="--hostlist=${USER_LIST} --hostlist-exclude=${EXCLUDE_LIST}"
            ;;
        autohostlist)
            _hl_args="--hostlist=${USER_LIST} --hostlist-auto=${AUTO_LIST} --hostlist-auto-fail-threshold=2 --hostlist-auto-fail-time=60 --hostlist-auto-retrans-threshold=2 --hostlist-exclude=${EXCLUDE_LIST}"
            ;;
        none)
            _hl_args="--hostlist-exclude=${EXCLUDE_LIST}"
            ;;
    esac

    _final_opt="$(printf '%s' "$_raw_opt" | sed "s|<HOSTLIST>|${_hl_args}|g")"

    load_kmods
    killall nfqws2 2>/dev/null || true
    sleep 1

    # nfqws2'yi daemon olarak başlat
    _lua_args=""
    [ -f "${ZAPRET_DIR}/lua/zapret-lib.lua" ] && _lua_args="--lua-init=@${ZAPRET_DIR}/lua/zapret-lib.lua"
    [ -f "${ZAPRET_DIR}/lua/zapret-antidpi.lua" ] && _lua_args="${_lua_args} --lua-init=@${ZAPRET_DIR}/lua/zapret-antidpi.lua"
    [ -f "${ZAPRET_DIR}/lua/zapret-auto.lua" ] && _lua_args="${_lua_args} --lua-init=@${ZAPRET_DIR}/lua/zapret-auto.lua"

    # shellcheck disable=SC2086
    "$NFQWS_BIN" --daemon --qnum="$NFQ_NUM" --dpi-desync-fwmark="$ZPRO_MARK" $_lua_args $_final_opt >> "$ZPRO_LOG" 2>&1
    _rc=$?

    if [ "$_rc" -ne 0 ]; then
        log_msg "nfqws2 ilk denemede hata verdi (rc=$_rc), standart parametrelerle deneniyor..."
        # shellcheck disable=SC2086
        "$NFQWS_BIN" --daemon --qnum="$NFQ_NUM" $_lua_args $_final_opt >> "$ZPRO_LOG" 2>&1
        _rc=$?
    fi

    if [ "$_rc" -ne 0 ]; then
        log_msg "HATA: nfqws2 başlatılamadı (Profil: $DPI_PROFILE)! İnternetin kesilmemesi için firewall kuralları temizleniyor."
        clear_firewall
        if [ "$DPI_PROFILE" = "custom" ]; then
            log_msg "Özel NFQWS2_OPT hatalı olabilir; güvenli TT Dengeli (tt_fiber_ttl3) profiline dönülüyor..."
            DPI_PROFILE="tt_fiber_ttl3"
            save_conf
            exec "$0" start
        fi
        return 1
    fi

    apply_firewall
    log_msg "nfqws2 ve firewall kuralları başlatıldı (Profil: $DPI_PROFILE, QUIC: $QUIC_MODE, Filtre: $FILTER_MODE)."
}

stop_nfqws() {
    clear_firewall
    killall nfqws2 2>/dev/null || true
    log_msg "nfqws2 ve ZPro firewall kuralları durduruldu."
}

status_json() {
    load_conf
    _pid="$(pgrep -x nfqws2 2>/dev/null | head -n1)"
    _running="false"
    [ -n "$_pid" ] && _running="true"

    _lhttpd_pid="$(pgrep -x lighttpd 2>/dev/null | head -n1)"
    _wan="$(get_wan_iface)"

    # CPU ve RAM
    _mem_total="$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mem_avail="$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo 2>/dev/null || awk '/MemFree/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mem_used=$((_mem_total - _mem_avail))
    _uptime="$(awk '{d=int($1/86400); h=int(($1%86400)/3600); m=int(($1%3600)/60); printf "%dg %ds %dd", d, h, m}' /proc/uptime 2>/dev/null || echo "-")"
    _load="$(awk '{print $1}' /proc/loadavg 2>/dev/null || echo "0.00")"

    # NFQUEUE drops & nfqws2 RAM & conntrack
    _q_drops="0"
    if [ -r /proc/net/netfilter/nfnetlink_queue ]; then
        _q_drops="$(awk -v q="$NFQ_NUM" '$1==q {print $7+$8; found=1} END{if(!found) print 0}' /proc/net/netfilter/nfnetlink_queue 2>/dev/null || echo 0)"
    fi
    _nfq_rss="0"
    if [ -n "$_pid" ] && [ -r "/proc/${_pid}/status" ]; then
        _nfq_rss="$(awk '/VmRSS/{print int($2)}' "/proc/${_pid}/status" 2>/dev/null || echo 0)"
    fi
    _ct_cnt="$(cat /proc/sys/net/netfilter/nf_conntrack_count 2>/dev/null || echo 0)"

    # Liste sayıları
    _user_cnt="$(awk '!/^(#|$)/{c++} END{print c+0}' "$USER_LIST" 2>/dev/null)"
    _auto_cnt="$(awk '!/^(#|$)/{c++} END{print c+0}' "$AUTO_LIST" 2>/dev/null)"
    _excl_cnt="$(awk '!/^(#|$)/{c++} END{print c+0}' "$EXCLUDE_LIST" 2>/dev/null)"
    _cli_cnt="$(awk '!/^(#|$)/{c++} END{print c+0}' "$ZPRO_CLIENTS" 2>/dev/null)"
    _zap_ver="$(cat "${ZAPRET_DIR}/version" 2>/dev/null || echo 'Bilinmiyor')"

    # Escape CUSTOM_OPT for JSON
    _safe_custom="$(printf '%s' "$CUSTOM_OPT" | sed 's/\\/\\\\/g; s/"/\\"/g')"

    cat <<EOF
{
  "running": ${_running},
  "pid": "${_pid}",
  "lighttpd_pid": "${_lhttpd_pid}",
  "zapret_version": "${_zap_ver}",
  "wan_iface": "${_wan}",
  "dpi_profile": "${DPI_PROFILE}",
  "quic_mode": "${QUIC_MODE}",
  "filter_mode": "${FILTER_MODE}",
  "scope_mode": "${SCOPE_MODE}",
  "stream_pack": "${STREAM_PACK}",
  "ipv6_enabled": "${IPV6_ENABLED}",
  "custom_opt": "${_safe_custom}",
  "mem_total_mb": ${_mem_total},
  "mem_used_mb": ${_mem_used},
  "load_avg": "${_load}",
  "uptime": "${_uptime}",
  "queue_drops": ${_q_drops},
  "nfqws_rss_kb": ${_nfq_rss},
  "conntrack_count": ${_ct_cnt},
  "counts": {
    "user": ${_user_cnt},
    "auto": ${_auto_cnt},
    "exclude": ${_excl_cnt},
    "clients": ${_cli_cnt}
  }
}
EOF
}

resolve_ipv4_doh() {
    _d="$1"
    _ip="$(nslookup "$_d" 2>/dev/null | awk '/^Address/{for(i=1;i<=NF;i++) if($i ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/ && $i!="127.0.0.1"){print $i; exit}}')"
    if [ -z "$_ip" ]; then
        # İSS UDP 53 engeli varsa doğrudan 1.1.1.1 DoH (HTTPS 443) üzerinden çöz
        _ip="$(curl -4 -s -m 3 -H "accept: application/dns-json" "https://1.1.1.1/dns-query?name=${_d}&type=A" 2>/dev/null | grep -oE '"data":"[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+"' | head -n1 | cut -d'"' -f4)"
    fi
    echo "$_ip"
}

test_domain() {
    _dom="$1"
    [ -z "$_dom" ] && { echo '{"ok":false,"error":"Domain belirtilmedi"}'; return 1; }
    # Sadece geçerli hostname karakterleri
    _clean_dom="$(printf '%s' "$_dom" | tr -cd 'a-zA-Z0-9.-')"
    [ -z "$_clean_dom" ] && { echo '{"ok":false,"error":"Geçersiz domain"}'; return 1; }

    _dns_ip="$(resolve_ipv4_doh "$_clean_dom")"
    if [ -n "$_dns_ip" ]; then
        _res="$(curl -4 -sI -m 5 --resolve "${_clean_dom}:443:${_dns_ip}" -w '%{http_code}|%{time_total}' -o /dev/null "https://${_clean_dom}/" 2>/dev/null)"
    else
        _res="$(curl -4 -sI -m 5 -w '%{http_code}|%{time_total}' -o /dev/null "https://${_clean_dom}/" 2>/dev/null)"
    fi
    [ -z "$_res" ] && _res="000|0"
    _code="${_res%%|*}"
    _time="${_res##*|}"

    _ok="false"
    _reason=""
    if [ "$_code" != "000" ] && [ -n "$_code" ]; then
        _ok="true"
    else
        if [ -z "$_dns_ip" ]; then
            _reason="DNS çözümlemesi başarısız — Keenetic DNS (DoH/DoT) ayarınızı kontrol edin."
        elif printf '%s' "$_dns_ip" | grep -qE '^(195\.175\.|127\.0\.|0\.0\.0\.0)'; then
            _reason="İSS DNS yönlendirmesi tespit edildi — Modemden DoH/DoT (1.1.1.1) aktif edin."
        else
            _reason="DPI veya zaman aşımı engeli — Farklı bir DPI profili (Dengeli veya Agresif) deneyin."
        fi
    fi

    printf '{"ok":%s,"domain":"%s","dns_ip":"%s","http_code":"%s","time_sec":"%s","reason":"%s"}\n' \
        "$_ok" "$_clean_dom" "${_dns_ip:-Bilinmiyor}" "${_code:-000}" "${_time:-0}" "$_reason"
}

auto_blockcheck() {
    # $1 = target domain (default: discord.com), $2 = "json" | "cli"
    _target="$(printf '%s' "${1:-discord.com}" | tr -cd 'a-zA-Z0-9.-')"
    [ -z "$_target" ] && _target="discord.com"
    _fmt="${2:-cli}"

    load_conf
    _lua_args=""
    [ -f "${ZAPRET_DIR}/lua/zapret-lib.lua" ] && _lua_args="--lua-init=@${ZAPRET_DIR}/lua/zapret-lib.lua"
    [ -f "${ZAPRET_DIR}/lua/zapret-antidpi.lua" ] && _lua_args="${_lua_args} --lua-init=@${ZAPRET_DIR}/lua/zapret-antidpi.lua"
    [ -f "${ZAPRET_DIR}/lua/zapret-auto.lua" ] && _lua_args="${_lua_args} --lua-init=@${ZAPRET_DIR}/lua/zapret-auto.lua"

    _best_opt=""
    _best_name=""
    _best_time="999"
    _results_json=""
    _first=1

    load_kmods
    apply_firewall

    _try_strat() {
        _sname="$1"
        _sopt="$2"
        killall nfqws2 2>/dev/null || true
        "$NFQWS_BIN" --daemon --qnum="$NFQ_NUM" --dpi-desync-fwmark="$ZPRO_MARK" $_lua_args $_sopt >/dev/null 2>&1 || \
        "$NFQWS_BIN" --daemon --qnum="$NFQ_NUM" $_lua_args $_sopt >/dev/null 2>&1 || true

        _r="$(curl -sI -m 3 -w '%{http_code}|%{time_total}' -o /dev/null "https://${_target}/" 2>/dev/null || echo "000|9")"
        _c="${_r%%|*}"
        _t="${_r##*|}"
        _ok="false"
        if [ "$_c" != "000" ] && [ -n "$_c" ]; then
            _ok="true"
            _is_faster="$(awk -v a="$_t" -v b="$_best_time" 'BEGIN{print (a+0 < b+0) ? 1 : 0}')"
            if [ "$_is_faster" = "1" ]; then
                _best_time="$_t"
                _best_opt="$_sopt"
                _best_name="$_sname"
            fi
        fi

        if [ "$_fmt" = "cli" ]; then
            if [ "$_ok" = "true" ]; then
                printf "  [OK]   %-32s -> HTTP %s (%s sn)\n" "$_sname" "$_c" "$_t"
            else
                printf "  [YOK]  %-32s -> Yanıt yok\n" "$_sname"
            fi
        else
            _item="{\"name\":\"${_sname}\",\"ok\":${_ok},\"code\":\"${_c}\",\"time\":\"${_t}\"}"
            if [ "$_first" = "1" ]; then
                _results_json="${_item}"
                _first=0
            else
                _results_json="${_results_json},${_item}"
            fi
        fi
    }

    [ "$_fmt" = "cli" ] && echo "[INFO] '${_target}' için en hızlı DPI parametresi aranıyor..."

    _try_strat "Multisplit (Minimum Yük)" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=http_hostcase:spell=hoSt --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=multisplit:pos=1,sniext+1:seqovl=1"
    _try_strat "TTL3 Fake + Multisplit" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=fake:blob=fake_default_http:ip_ttl=3:repeats=1 --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:ip_ttl=3:repeats=1 --lua-desync=multisplit:pos=1,sniext+1"
    _try_strat "TTL2 Fake (Klasik)" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=fake:blob=fake_default_http:ip_ttl=2:repeats=1 --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:ip_ttl=2:repeats=1"
    _try_strat "TTL6 Fake + Multisplit" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=http_hostcase:spell=hoSt --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:ip_ttl=6:repeats=1 --lua-desync=multisplit:pos=1,sniext+1"
    _try_strat "Multidisorder + Seqovl" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=http_unixeol --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=multidisorder:pos=2,sniext+1:seqovl=1"

    if [ -n "$_best_opt" ]; then
        DPI_PROFILE="custom"
        CUSTOM_OPT="$(printf '%s' "$_best_opt" | sed 's|--filter-tcp=80 |--filter-tcp=80 <HOSTLIST> |g; s|--filter-tcp=443 |--filter-tcp=443 <HOSTLIST> |g')"
        save_conf
        stop_nfqws
        start_nfqws
        log_msg "Auto-Blockcheck başarılı: $_best_name (${_best_time}sn) uygulandı."
        if [ "$_fmt" = "cli" ]; then
            echo ""
            echo "[OK] En hızlı strateji bulundu ve uygulandı: $_best_name (${_best_time} sn)"
        else
            _safe_opt="$(printf '%s' "$_best_opt" | sed 's/\\/\\\\/g; s/"/\\"/g')"
            printf '{"ok":true,"best_name":"%s","best_time":"%s","best_opt":"%s","results":[%s]}\n' \
                "$_best_name" "$_best_time" "$_safe_opt" "$_results_json"
        fi
    else
        # Eski profili geri yükle
        stop_nfqws
        start_nfqws
        if [ "$_fmt" = "cli" ]; then
            echo ""
            echo "[HATA] Hiçbir strateji '${_target}' için yanıt alamadı. DNS (DoH) ayarınızı kontrol edin."
        else
            printf '{"ok":false,"error":"Hiçbir strateji yanıt alamadı. DNS (DoH) ayarınızı kontrol edin.","results":[%s]}\n' "$_results_json"
        fi
    fi
}

auto_isp_optimize() {
    # $1 = "json" | "cli"
    _fmt="${1:-cli}"
    load_conf
    _lua_args=""
    [ -f "${ZAPRET_DIR}/lua/zapret-lib.lua" ] && _lua_args="--lua-init=@${ZAPRET_DIR}/lua/zapret-lib.lua"
    [ -f "${ZAPRET_DIR}/lua/zapret-antidpi.lua" ] && _lua_args="${_lua_args} --lua-init=@${ZAPRET_DIR}/lua/zapret-antidpi.lua"
    [ -f "${ZAPRET_DIR}/lua/zapret-auto.lua" ] && _lua_args="${_lua_args} --lua-init=@${ZAPRET_DIR}/lua/zapret-auto.lua"

    _best_opt=""
    _best_name=""
    _best_score="-1"
    _best_avg="999"
    _results_json=""
    _first=1

    load_kmods
    apply_firewall

    _try_isp() {
        _sname="$1"
        _sopt="$2"
        killall nfqws2 2>/dev/null || true
        "$NFQWS_BIN" --daemon --qnum="$NFQ_NUM" --dpi-desync-fwmark="$ZPRO_MARK" $_lua_args $_sopt >/dev/null 2>&1 || \
        "$NFQWS_BIN" --daemon --qnum="$NFQ_NUM" $_lua_args $_sopt >/dev/null 2>&1 || true

        _hits=0
        _sum_t="0"
        for _d in discord.com kick.com twitch.tv roblox.com; do
            _r="$(curl -sI -m 2 -w '%{http_code}|%{time_total}' -o /dev/null "https://${_d}/" 2>/dev/null || echo "000|2")"
            _c="${_r%%|*}"
            _t="${_r##*|}"
            if [ "$_c" != "000" ] && [ -n "$_c" ]; then
                _hits=$((_hits + 1))
                _sum_t="$(awk -v s="$_sum_t" -v t="$_t" 'BEGIN{printf "%.3f", s+t}')"
            fi
        done
        _avg="$(awk -v s="$_sum_t" -v h="$_hits" 'BEGIN{if(h>0) printf "%.2f", s/h; else print "9.99"}')"

        _better="$(awk -v h="$_hits" -v bh="$_best_score" -v a="$_avg" -v ba="$_best_avg" 'BEGIN{
            if (h > bh) print 1;
            else if (h == bh && a+0 < ba+0) print 1;
            else print 0;
        }')"
        if [ "$_better" = "1" ] && [ "$_hits" -gt 0 ]; then
            _best_score="$_hits"
            _best_avg="$_avg"
            _best_opt="$_sopt"
            _best_name="$_sname"
        fi

        if [ "$_fmt" = "cli" ]; then
            printf "  %-30s -> %d/4 site (Ort: %s sn)\n" "$_sname" "$_hits" "$_avg"
        else
            _item="{\"name\":\"${_sname}\",\"hits\":${_hits},\"avg\":\"${_avg}\"}"
            if [ "$_first" = "1" ]; then _results_json="$_item"; _first=0; else _results_json="${_results_json},${_item}"; fi
        fi
    }

    [ "$_fmt" = "cli" ] && echo "[INFO] İnternet hattınız için çoklu platform testi yapılıyor (discord, kick, twitch, roblox)..."

    _try_isp "Multisplit (Minimum Yük)" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=http_hostcase:spell=hoSt --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=multisplit:pos=1,sniext+1:seqovl=1"
    _try_isp "TTL3 Fake + Multisplit" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=fake:blob=fake_default_http:ip_ttl=3:repeats=1 --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:ip_ttl=3:repeats=1 --lua-desync=multisplit:pos=1,sniext+1"
    _try_isp "TTL2 Fake (Klasik)" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=fake:blob=fake_default_http:ip_ttl=2:repeats=1 --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:ip_ttl=2:repeats=1"
    _try_isp "TTL6 Fake + Multisplit" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=http_hostcase:spell=hoSt --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:ip_ttl=6:repeats=1 --lua-desync=multisplit:pos=1,sniext+1"
    _try_isp "Multidisorder + Seqovl" "--filter-tcp=80 --filter-l7=http --payload=http_req --lua-desync=http_unixeol --new --filter-tcp=443 --filter-l7=tls --payload=tls_client_hello --lua-desync=multidisorder:pos=2,sniext+1:seqovl=1"

    if [ -n "$_best_opt" ]; then
        DPI_PROFILE="custom"
        CUSTOM_OPT="$(printf '%s' "$_best_opt" | sed 's|--filter-tcp=80 |--filter-tcp=80 <HOSTLIST> |g; s|--filter-tcp=443 |--filter-tcp=443 <HOSTLIST> |g')"
        save_conf
        stop_nfqws
        start_nfqws
        log_msg "Otomatik İSS Optimizasyonu: $_best_name (${_best_score}/4, ${_best_avg}sn) uygulandı."
        if [ "$_fmt" = "cli" ]; then
            echo ""
            echo "[OK] İnternetiniz için en iyi ayar uygulandı: $_best_name (${_best_score}/4 site, ort. ${_best_avg} sn)"
        else
            printf '{"ok":true,"best_name":"%s","best_score":%d,"best_avg":"%s","results":[%s]}\n' \
                "$_best_name" "$_best_score" "$_best_avg" "$_results_json"
        fi
    else
        stop_nfqws
        start_nfqws
        if [ "$_fmt" = "cli" ]; then
            echo "[HATA] Hiçbir strateji yanıt alamadı. DNS (DoH) ayarınızı kontrol edin."
        else
            printf '{"ok":false,"error":"Hiçbir strateji yanıt alamadı. DNS (DoH) ayarınızı kontrol edin.","results":[%s]}\n' "$_results_json"
        fi
    fi
}

lan_devices_json() {
    printf '{"ok":true,"devices":['
    _first=1
    # /proc/net/arp üzerinden aktif LAN cihazlarını oku (192.168.x.x / 10.x / 172.x, flags != 0x0)
    if [ -r /proc/net/arp ]; then
        awk 'NR>1 && $3!="0x0" && $4!="00:00:00:00:00:00" {print $1 "|" $4 "|" $6}' /proc/net/arp 2>/dev/null | sort -u | while IFS='|' read -r _ip _mac _dev; do
            _host=""
            # Varsa dnsmasq/dhcp lease dosyasından cihaz adını al
            for lf in /tmp/dhcp.leases /var/lib/misc/dnsmasq.leases /opt/var/lib/misc/dnsmasq.leases; do
                if [ -r "$lf" ]; then
                    _host="$(awk -v ip="$_ip" '$3==ip && $4!="*"{print $4; exit}' "$lf" 2>/dev/null)"
                    [ -n "$_host" ] && break
                fi
            done
            _esc_host="$(printf '%s' "${_host:-Cihaz}" | tr -cd 'a-zA-Z0-9._ -')"
            if [ "$_first" = "1" ]; then
                printf '{"ip":"%s","mac":"%s","name":"%s","iface":"%s"}' "$_ip" "$_mac" "$_esc_host" "$_dev"
                _first=0
            else
                printf ',{"ip":"%s","mac":"%s","name":"%s","iface":"%s"}' "$_ip" "$_mac" "$_esc_host" "$_dev"
            fi
        done
    fi
    printf ']}\n'
}

health_check_json() {
    _score=0
    _total=7
    _sum_t="0"
    printf '{"ok":true,"results":['
    _first=1
    for _dom in discord.com kick.com twitch.tv roblox.com pastebin.com wattpad.com youtube.com; do
        _dip="$(resolve_ipv4_doh "$_dom")"
        if [ -n "$_dip" ]; then
            _res="$(curl -4 -sI -m 5 --resolve "${_dom}:443:${_dip}" -w '%{http_code}|%{time_total}' -o /dev/null "https://${_dom}/" 2>/dev/null)"
        else
            _res="$(curl -4 -sI -m 5 -w '%{http_code}|%{time_total}' -o /dev/null "https://${_dom}/" 2>/dev/null)"
        fi
        [ -z "$_res" ] && _res="000|0"
        _code="${_res%%|*}"
        _time="${_res##*|}"
        [ "$_code" = "000" ] && _time="0"
        _ok="false"
        if [ "$_code" != "000" ] && [ -n "$_code" ]; then
            _ok="true"
            _score=$((_score + 1))
            _sum_t="$(awk -v s="$_sum_t" -v t="$_time" 'BEGIN{printf "%.3f", s+t}')"
        fi
        if [ "$_first" = "1" ]; then
            printf '{"domain":"%s","ok":%s,"code":"%s","time":"%s","dns":"%s"}' "$_dom" "$_ok" "$_code" "$_time" "${_dip:-Yok}"
            _first=0
        else
            printf ',{"domain":"%s","ok":%s,"code":"%s","time":"%s","dns":"%s"}' "$_dom" "$_ok" "$_code" "$_time" "${_dip:-Yok}"
        fi
    done
    _avg="$(awk -v s="$_sum_t" -v sc="$_score" 'BEGIN{if(sc>0) printf "%.2f", s/sc; else print "0.00"}')"
    _dns_ok="false"
    _tt_ip="$(resolve_ipv4_doh "discord.com")"
    [ -n "$_tt_ip" ] && _dns_ok="true"
    printf '],"score":%d,"total":%d,"avg_time":"%s","dns_ok":%s,"dns_sample":"%s"}\n' "$_score" "$_total" "$_avg" "$_dns_ok" "${_tt_ip:-Bilinmiyor}"
}

factory_reset() {
    rm -f "$ZPRO_CONF"
    init_defaults
    stop_nfqws
    sleep 1
    start_nfqws
    log_msg "Fabrika varsayılan ayarlarına sıfırlandı."
}

self_update() {
    [ -f "${ZPRO_DIR}/config/repo.conf" ] && . "${ZPRO_DIR}/config/repo.conf"
    ZPRO_REPO="${ZPRO_REPO:-Zaptomark/keenetic-zapret-pro}"
    ZPRO_BRANCH="${ZPRO_BRANCH:-main}"
    RAW_BASE="https://raw.githubusercontent.com/${ZPRO_REPO}/${ZPRO_BRANCH}"

    echo "[INFO] GitHub üzerinden güncelleme alınıyor (${ZPRO_REPO})..."
    log_msg "GitHub üzerinden güncelleme kontrol ediliyor (${ZPRO_REPO})..."
    _cb="$(date +%s 2>/dev/null || echo 1)"
    _stage="/opt/tmp/zpro_upd_${_cb}"
    mkdir -p "$_stage" || return 1

    # 1. Tüm dosyaları önce geçici alana indir ve doğrula (mevcut internet/servis kesilmez)
    for f in scripts/zpro-core.sh scripts/zpro-cli.sh scripts/zpro-plugins.sh scripts/zpro-healthy.sh scripts/000-zpro.sh lists/streaming-cdn.txt lists/exclude-default.txt web/index.html web/style.css web/app.js web/cgi-bin/api.cgi; do
        printf "  -> %s ... " "$f"
        mkdir -p "${_stage}/$(dirname "$f")"
        if curl -fsSL "${RAW_BASE}/${f}?_=${_cb}" -o "${_stage}/${f}" && [ -s "${_stage}/${f}" ]; then
            case "$f" in
                *.sh|*.cgi)
                    if ! sh -n "${_stage}/${f}" 2>/dev/null; then
                        echo "SÖZDİZİMİ HATASI"
                        rm -rf "$_stage"
                        log_msg "Güncelleme iptal: $f sözdizimi doğrulamasından geçemedi."
                        return 1
                    fi
                    ;;
            esac
            echo "OK"
        else
            echo "HATA"
            echo "  [SEBEP] GitHub'a erişilemedi veya dosya bulunamadı ($f). Mevcut ayarlarınız korundu."
            rm -rf "$_stage"
            log_msg "Güncelleme hatası: $f indirilemedi; mevcut kurulum korundu."
            return 1
        fi
    done

    # 2. Doğrulanan dosyaları atomik olarak yerleştir ve yalnızca nfqws2'yi yeniden başlat
    for f in scripts/zpro-core.sh scripts/zpro-cli.sh scripts/zpro-plugins.sh scripts/zpro-healthy.sh scripts/000-zpro.sh lists/streaming-cdn.txt lists/exclude-default.txt web/index.html web/style.css web/app.js web/cgi-bin/api.cgi; do
        mv -f "${_stage}/${f}" "${ZPRO_DIR}/${f}"
    done
    rm -rf "$_stage"

    chmod +x "${ZPRO_DIR}/scripts/"*.sh "${ZPRO_DIR}/web/cgi-bin/api.cgi"
    cp -f "${ZPRO_DIR}/scripts/000-zpro.sh" /opt/etc/ndm/netfilter.d/000-zpro.sh
    chmod +x /opt/etc/ndm/netfilter.d/000-zpro.sh
    log_msg "Güncelleme doğrulandı ve tamamlandı!"
    echo "[OK] Dosyalar doğrulandı, Zapret2 motoru yeniden başlatılıyor..."
    "${ZPRO_DIR}/scripts/zpro-core.sh" restart
    echo "[OK] Güncelleme tamamlandı!"
}

case "${1:-}" in
    init-defaults)  init_defaults ;;
    start)          start_nfqws ;;
    stop)           stop_nfqws ;;
    restart)        stop_nfqws; sleep 1; start_nfqws ;;
    apply-firewall) apply_firewall ;;
    status)
        if pgrep -x nfqws2 >/dev/null 2>&1; then
            echo "ZPro (nfqws2) ÇALIŞIYOR (PID: $(pgrep -x nfqws2 | head -n1))"
            exit 0
        else
            echo "ZPro (nfqws2) DURDU"
            exit 1
        fi
        ;;
    status-json)    status_json ;;
    lan-devices)    lan_devices_json ;;
    health-check)   health_check_json ;;
    factory-reset)  factory_reset ;;
    auto-blockcheck) auto_blockcheck "${2:-discord.com}" "${3:-cli}" ;;
    auto-isp)        auto_isp_optimize "${2:-cli}" ;;
    test-domain)    test_domain "${2:-}" ;;
    update)         self_update ;;
    *)
        echo "Kullanım: $0 {start|stop|restart|status|status-json|apply-firewall|test-domain <dom>|update|init-defaults}"
        exit 1
        ;;
esac
