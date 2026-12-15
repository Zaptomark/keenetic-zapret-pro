#!/bin/sh
# ==============================================================================
# Keenetic Zapret Pro (ZPro) - PuTTY Terminal Menüsü (`zpro`)
# ==============================================================================

PATH=/opt/sbin:/opt/bin:/usr/sbin:/usr/bin:/sbin:/bin
ZPRO_DIR="/opt/zapret-pro"
ZPRO_CORE="${ZPRO_DIR}/scripts/zpro-core.sh"
ZPRO_PLUGINS="${ZPRO_DIR}/scripts/zpro-plugins.sh"
ZPRO_HEALTHY="${ZPRO_DIR}/scripts/zpro-healthy.sh"
ZPRO_CONF="${ZPRO_DIR}/config/zpro.conf"
IPSET_DIR="/opt/zapret2/ipset"
USER_LIST="${IPSET_DIR}/zapret-hosts-user.txt"
ZPRO_CLIENTS="${ZPRO_DIR}/config/clients.txt"

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;90m'
BOLD='\033[1m'
NC='\033[0m'

pause_key() {
    printf "\n  Devam etmek için Enter'a basın..."
    read -r _
}

confirm_yes() {
    # $1 = soru, $2 = default (e/h)
    _def="${2:-e}"
    if [ "$_def" = "e" ]; then
        printf "  %s [E/h]: " "$1"
    else
        printf "  %s [e/H]: " "$1"
    fi
    read -r _ans
    [ -z "$_ans" ] && _ans="$_def"
    case "$_ans" in
        e|E|y|Y) return 0 ;;
        *) return 1 ;;
    esac
}

set_conf_val() {
    _k="$1" _v="$2"
    [ -f "$ZPRO_CONF" ] || "$ZPRO_CORE" init-defaults >/dev/null 2>&1
    if grep -q "^${_k}=" "$ZPRO_CONF" 2>/dev/null; then
        sed -i "s|^${_k}=.*|${_k}=\"${_v}\"|" "$ZPRO_CONF"
    else
        echo "${_k}=\"${_v}\"" >> "$ZPRO_CONF"
    fi
}

pretty_profile() {
    case "${1:-}" in
        tt_fiber_ttl3)     echo "Türk Telekom (Dengeli AutoTTL + Multisplit)" ;;
        tt_stream_opt)     echo "Türk Telekom (Fiber Akıllı Multisplit)" ;;
        tt_fiber_ttl2)     echo "Klasik TTL2 Fake" ;;
        superonline_fiber) echo "Turkcell Superonline (Hostcase + TTL6)" ;;
        turknet_gigafiber) echo "TurkNet (GigaFiber / VDSL)" ;;
        kablonet)          echo "Kablonet / Türksat (Multidisorder)" ;;
        vodafone)          echo "Vodafone Net (UnixEOL + TTL4)" ;;
        tt_aggressive)     echo "Agresif Mod (Multidisorder + Seqovl)" ;;
        passthrough)       echo "Geçiş Modu (Bypass Kapalı)" ;;
        custom)            echo "Özel NFQWS2 Parametresi" ;;
        *)                 echo "${1:-Bilinmiyor}" ;;
    esac
}

pretty_filter() {
    case "${1:-}" in
        none)         echo "Tüm Siteler (Global)" ;;
        autohostlist) echo "Akıllı Liste (Autohostlist)" ;;
        hostlist)     echo "Sadece Kullanıcı Listesi" ;;
        *)            echo "${1:-Global}" ;;
    esac
}

pretty_quic() {
    case "${1:-}" in
        tcp_force)   echo "TCP Öncelikli (HTTP/2 Optimize)" ;;
        bypass)      echo "Akıllı QUIC Bypass (UDP Fake)" ;;
        passthrough) echo "QUIC Dokunma (Passthrough)" ;;
        *)           echo "${1:-TCP Öncelikli}" ;;
    esac
}

menu_isp() {
    clear 2>/dev/null || true
    printf "${CYAN}${BOLD}--- İSS & DPI Profili Seçimi ---${NC}\n\n"
    echo " [1] Türk Telekom — Dengeli (AutoTTL + Multisplit)"
    echo " [2] Türk Telekom — Fiber Akıllı (Multisplit)"
    echo " [3] Turkcell Superonline — Fiber (Hostcase + TTL6)"
    echo " [4] TurkNet — GigaFiber / VDSL (Multisplit)"
    echo " [5] Kablonet / Türksat — Multidisorder"
    echo " [6] Vodafone Net — UnixEOL + TTL4"
    echo " [7] Agresif Mod (Tüm İSS'ler İçin Sıkı DPI Çözümü)"
    echo " [8] Geçiş Modu (Bypass Geçici Kapalı)"
    echo " [9] Otomatik Blockcheck (Tek Domain İçin En İyi Ayar)"
    echo " [10] İnternetime Göre Otomatik Bul (Çoklu Platform Testi)"
    echo " [0] Ana Menüye Dön"
    printf "\n  Seçiminiz [0-10]: "
    read -r p
    _new=""
    case "$p" in
        1) _new="tt_fiber_ttl3" ;;
        2) _new="tt_stream_opt" ;;
        3) _new="superonline_fiber" ;;
        4) _new="turknet_gigafiber" ;;
        5) _new="kablonet" ;;
        6) _new="vodafone" ;;
        7) _new="tt_aggressive" ;;
        8) _new="passthrough" ;;
        9)
            printf "\n  Test edilecek domain (Enter = discord.com): "
            read -r bdom
            echo ""
            "$ZPRO_CORE" auto-blockcheck "${bdom:-discord.com}" cli
            pause_key
            return 0
            ;;
        10)
            echo ""
            "$ZPRO_CORE" auto-isp cli
            pause_key
            return 0
            ;;
        0) return 0 ;;
        *) printf "\n  ${RED}[HATA]${NC} Geçersiz seçim!\n"; pause_key; return 0 ;;
    esac
    if confirm_yes "Profil '$(pretty_profile "$_new")' olarak değiştirilsin mi?" "e"; then
        set_conf_val DPI_PROFILE "$_new"
        printf "  ${CYAN}[INFO]${NC} Ayar kaydedildi, Zapret servisi (nfqws2) yeniden başlatılıyor...\n"
        "$ZPRO_CORE" restart >/dev/null 2>&1
        printf "  ${GREEN}[OK]${NC} Profil güncellendi ve Zapret servisi yeniden başlatıldı!\n"
    else
        printf "  ${YELLOW}[İPTAL]${NC} Değişiklik yapılmadı.\n"
    fi
    pause_key
}

menu_filter() {
    clear 2>/dev/null || true
    printf "${CYAN}${BOLD}--- Filtreleme, Kapsam & Protokol ---${NC}\n\n"
    echo " [1] Filtre: Tüm Siteler (Global - Önerilen)"
    echo " [2] Filtre: Akıllı Liste (Autohostlist)"
    echo " [3] Filtre: Sadece Kullanıcı Listesi (Hostlist)"
    echo " [4] Ağ Kapsamı: Tüm Ev Ağı / Sadece Seçili Cihazlar"
    echo " [5] QUIC Modu: TCP Öncelikli / Akıllı Bypass / Passthrough"
    echo " [0] Ana Menüye Dön"
    printf "\n  Seçiminiz [0-5]: "
    read -r f
    case "$f" in
        1) set_conf_val FILTER_MODE "none"; _msg="Filtre: Tüm Siteler (Global)" ;;
        2) set_conf_val FILTER_MODE "autohostlist"; _msg="Filtre: Akıllı Liste (Autohostlist)" ;;
        3) set_conf_val FILTER_MODE "hostlist"; _msg="Filtre: Sadece Kullanıcı Listesi" ;;
        4)
            printf "  Kapsam ([1] Tüm Ağ, [2] Sadece Seçili Cihazlar): "
            read -r sc
            if [ "$sc" = "2" ]; then
                set_conf_val SCOPE_MODE "smart"; _msg="Kapsam: Seçili Cihazlar (Smart)"
            else
                set_conf_val SCOPE_MODE "global"; _msg="Kapsam: Tüm Ev Ağı"
            fi
            ;;
        5)
            printf "  QUIC ([1] TCP Öncelikli, [2] Akıllı Bypass, [3] Passthrough): "
            read -r qm
            case "$qm" in
                2) set_conf_val QUIC_MODE "bypass"; _msg="QUIC: Akıllı Bypass" ;;
                3) set_conf_val QUIC_MODE "passthrough"; _msg="QUIC: Passthrough" ;;
                *) set_conf_val QUIC_MODE "tcp_force"; _msg="QUIC: TCP Öncelikli" ;;
            esac
            ;;
        0) return 0 ;;
        *) printf "\n  ${RED}[HATA]${NC} Geçersiz seçim!\n"; pause_key; return 0 ;;
    esac
    printf "  ${CYAN}[INFO]${NC} Ayar kaydediliyor, Zapret servisi (nfqws2) yeniden başlatılıyor...\n"
    "$ZPRO_CORE" restart >/dev/null 2>&1
    printf "  ${GREEN}[OK]${NC} %s uygulandı ve Zapret servisi yeniden başlatıldı!\n" "$_msg"
    pause_key
}

menu_lists() {
    clear 2>/dev/null || true
    printf "${CYAN}${BOLD}--- Domain & Cihaz Yönetimi ---${NC}\n\n"
    echo " [1] Kullanıcı Listesine Domain Ekle"
    echo " [2] Smart Mod İçin Cihaz IP Adresi Ekle"
    echo " [0] Ana Menüye Dön"
    printf "\n  Seçiminiz [0-2]: "
    read -r lc
    case "$lc" in
        1)
            printf "  Domain (örn: discord.com): "
            read -r dom
            dom="$(printf '%s' "$dom" | tr -cd 'a-zA-Z0-9.-' | tr 'A-Z' 'a-z')"
            if [ -n "$dom" ]; then
                touch "$USER_LIST"
                if grep -qxF "$dom" "$USER_LIST" 2>/dev/null; then
                    printf "  ${YELLOW}[BİLGİ]${NC} %s zaten listede mevcut.\n" "$dom"
                else
                    echo "$dom" >> "$USER_LIST"
                    [ -f "$ZPRO_CONF" ] && . "$ZPRO_CONF"
                    if [ "${FILTER_MODE:-none}" != "none" ]; then
                        printf "  ${CYAN}[INFO]${NC} Zapret servisi (nfqws2) yeniden başlatılıyor...\n"
                        "$ZPRO_CORE" restart >/dev/null 2>&1
                        printf "  ${GREEN}[OK]${NC} %s eklendi ve Zapret servisi yeniden başlatıldı.\n" "$dom"
                    else
                        printf "  ${GREEN}[OK]${NC} %s listeye eklendi (Global modda yeniden başlatma gerekmez).\n" "$dom"
                    fi
                fi
            else
                printf "  ${RED}[HATA]${NC} Geçerli bir domain girmediniz.\n"
            fi
            pause_key
            ;;
        2)
            printf "  Cihaz IP (örn: 192.168.1.50): "
            read -r cip
            cip="$(printf '%s' "$cip" | tr -cd '0-9.')"
            if [ -n "$cip" ]; then
                touch "$ZPRO_CLIENTS"
                if grep -qxF "$cip" "$ZPRO_CLIENTS" 2>/dev/null; then
                    printf "  ${YELLOW}[BİLGİ]${NC} %s zaten Smart listede mevcut.\n" "$cip"
                else
                    echo "$cip" >> "$ZPRO_CLIENTS"
                    [ -f "$ZPRO_CONF" ] && . "$ZPRO_CONF"
                    if [ "${SCOPE_MODE:-global}" = "smart" ]; then
                        printf "  ${CYAN}[INFO]${NC} Firewall kuralları güncelleniyor...\n"
                        "$ZPRO_CORE" apply-firewall >/dev/null 2>&1
                        printf "  ${GREEN}[OK]${NC} %s Smart Cihazlara eklendi (kesintisiz uygulandı).\n" "$cip"
                    else
                        printf "  ${GREEN}[OK]${NC} %s Smart listeye eklendi.\n" "$cip"
                    fi
                fi
            else
                printf "  ${RED}[HATA]${NC} Geçerli bir IP girmediniz.\n"
            fi
            pause_key
            ;;
        0) return 0 ;;
    esac
}

run_pretty_tests() {
    printf "\n  Test edilecek domain (5'li Sağlık Testi için Enter): "
    read -r dom
    echo ""
    if [ -z "$dom" ]; then
        printf "  ${CYAN}[INFO]${NC} 7 popüler platform ve DNS test ediliyor, lütfen bekleyin...\n\n"
        for d in discord.com kick.com twitch.tv roblox.com pastebin.com wattpad.com youtube.com; do
            _r="$("$ZPRO_CORE" test-domain "$d")"
            _ok="$(printf '%s' "$_r" | sed -n 's/.*"ok":\([a-z]*\).*/\1/p')"
            _code="$(printf '%s' "$_r" | sed -n 's/.*"http_code":"\([^"]*\)".*/\1/p')"
            _time="$(printf '%s' "$_r" | sed -n 's/.*"time_sec":"\([^"]*\)".*/\1/p')"
            _reason="$(printf '%s' "$_r" | sed -n 's/.*"reason":"\([^"]*\)".*/\1/p')"
            if [ "$_ok" = "true" ]; then
                printf "   ${GREEN}[OK]${NC}   %-16s -> HTTP %-3s (%s sn)\n" "$d" "$_code" "$_time"
            else
                printf "   ${RED}[HATA]${NC} %-16s -> Erişilemedi (HTTP %s)\n" "$d" "${_code:-000}"
                [ -n "$_reason" ] && printf "          ${YELLOW}Sebep:${NC} %s\n" "$_reason"
            fi
        done
    else
        printf "  ${CYAN}[INFO]${NC} %s test ediliyor...\n\n" "$dom"
        _r="$("$ZPRO_CORE" test-domain "$dom")"
        _ok="$(printf '%s' "$_r" | sed -n 's/.*"ok":\([a-z]*\).*/\1/p')"
        _dns="$(printf '%s' "$_r" | sed -n 's/.*"dns_ip":"\([^"]*\)".*/\1/p')"
        _code="$(printf '%s' "$_r" | sed -n 's/.*"http_code":"\([^"]*\)".*/\1/p')"
        _time="$(printf '%s' "$_r" | sed -n 's/.*"time_sec":"\([^"]*\)".*/\1/p')"
        _reason="$(printf '%s' "$_r" | sed -n 's/.*"reason":"\([^"]*\)".*/\1/p')"
        if [ "$_ok" = "true" ]; then
            printf "   ${GREEN}[OK]${NC} %s erişilebilir! (DNS: %s | HTTP %s | %s sn)\n" "$dom" "$_dns" "$_code" "$_time"
        else
            printf "   ${RED}[HATA]${NC} %s yanıt vermedi (DNS: %s | HTTP %s)\n" "$dom" "$_dns" "${_code:-000}"
            [ -n "$_reason" ] && printf "   ${YELLOW}Sebep:${NC} %s\n" "$_reason"
        fi
    fi
    pause_key
}

menu_plugins() {
    clear 2>/dev/null || true
    _st_json="$("$ZPRO_PLUGINS" status-json 2>/dev/null)"
    _sys_dns="$(printf '%s' "$_st_json" | sed -n 's/.*"system_dns":"\([^"]*\)".*/\1/p')"
    _act_dns="$(printf '%s' "$_st_json" | sed -n 's/.*"provider_name":"\([^"]*\)".*/\1/p')"
    _pkg="$(printf '%s' "$_st_json" | sed -n 's/.*"pkg_installed":\([a-z]*\).*/\1/p')"

    printf "${CYAN}${BOLD}--- Eklentiler & Gizlilik DNS Merkezi ---${NC}\n\n"
    printf "  Modem Varsayılan DNS : ${YELLOW}%s${NC}\n" "${_sys_dns:-Bilinmiyor}"
    printf "  Aktif ZPro DNS       : ${GREEN}%s${NC}\n" "${_act_dns:-Yok}"
    printf "  Paket (https-dns)    : %s\n\n" "$([ "$_pkg" = "true" ] && echo "Kurulu" || echo "Kurulu Değil")"
    echo " [1] Cloudflare DoH (1.1.1.1 — Hızlı & Gizli)"
    echo " [2] AdGuard DNS (Reklam & İzleyici Engelleyici)"
    echo " [3] Quad9 DoH (9.9.9.9 — Güvenlik Odaklı)"
    echo " [4] Mullvad DoH (Sıfır Kayıt Gizlilik)"
    echo " [5] Cloudflare Aile (1.1.1.3 — Zararlı/Yetişkin Filtreli)"
    echo " [6] Özel DoH URL (NextDNS / ControlD)"
    echo " [7] Eklentiyi Devre Dışı Bırak (Varsayılana Dön)"
    echo " [8] Paketi Sistemden Tamamen Kaldır"
    echo " [0] Ana Menüye Dön"
    printf "\n  Seçiminiz [0-8]: "
    read -r dp
    case "$dp" in
        1) "$ZPRO_PLUGINS" install cloudflare ;;
        2) "$ZPRO_PLUGINS" install adguard ;;
        3) "$ZPRO_PLUGINS" install quad9 ;;
        4) "$ZPRO_PLUGINS" install mullvad ;;
        5) "$ZPRO_PLUGINS" install cloudflare_family ;;
        6)
            printf "  Özel DoH URL (https://...): "
            read -r curl_url
            [ -n "$curl_url" ] && "$ZPRO_PLUGINS" install custom "$curl_url"
            ;;
        7) "$ZPRO_PLUGINS" remove ;;
        8)
            if confirm_yes "https-dns-proxy paketi sistemden kaldırılsın mı?" "h"; then
                "$ZPRO_PLUGINS" remove purge
            fi
            ;;
        0) return 0 ;;
        *) printf "\n  ${RED}[HATA]${NC} Geçersiz seçim!\n" ;;
    esac
    pause_key
}

menu_healthy() {
    clear 2>/dev/null || true
    _hj="$("$ZPRO_HEALTHY" metrics-json 2>/dev/null)"
    _hen="$(printf '%s' "$_hj" | sed -n 's/.*"enabled":\([a-z]*\).*/\1/p')"
    printf "${CYAN}${BOLD}--- Healthy (Modem Sağlık & Donanım İstatistikleri) ---${NC}\n\n"
    if [ "$_hen" = "true" ]; then
        _l1="$(printf '%s' "$_hj" | sed -n 's/.*"load1":"\([^"]*\)".*/\1/p')"
        _l5="$(printf '%s' "$_hj" | sed -n 's/.*"load5":"\([^"]*\)".*/\1/p')"
        _l15="$(printf '%s' "$_hj" | sed -n 's/.*"load15":"\([^"]*\)".*/\1/p')"
        _cores="$(printf '%s' "$_hj" | sed -n 's/.*"cores":\([0-9]*\).*/\1/p')"
        _mtot="$(printf '%s' "$_hj" | sed -n 's/.*"memory":{"total_mb":\([0-9]*\).*/\1/p')"
        _mused="$(printf '%s' "$_hj" | sed -n 's/.*"used_mb":\([0-9]*\).*/\1/p' | head -n1)"
        _mfree="$(printf '%s' "$_hj" | sed -n 's/.*"free_mb":\([0-9]*\).*/\1/p' | head -n1)"
        _dtot="$(printf '%s' "$_hj" | sed -n 's/.*"disk":{"total_mb":\([0-9]*\).*/\1/p')"
        _dpct="$(printf '%s' "$_hj" | sed -n 's/.*"pct":\([0-9]*\).*/\1/p')"
        _temp="$(printf '%s' "$_hj" | sed -n 's/.*"temp":"\([^"]*\)".*/\1/p')"
        _up="$(printf '%s' "$_hj" | sed -n 's/.*"uptime":"\([^"]*\)".*/\1/p')"
        _wan="$(printf '%s' "$_hj" | sed -n 's/.*"wan":"\([^"]*\)".*/\1/p')"
        _rxmb="$(printf '%s' "$_hj" | sed -n 's/.*"rx_mb":"\([^"]*\)".*/\1/p')"
        _txmb="$(printf '%s' "$_hj" | sed -n 's/.*"tx_mb":"\([^"]*\)".*/\1/p')"
        _ctcur="$(printf '%s' "$_hj" | sed -n 's/.*"conntrack_cur":\([0-9]*\).*/\1/p')"
        _ctmax="$(printf '%s' "$_hj" | sed -n 's/.*"conntrack_max":\([0-9]*\).*/\1/p')"
        _pcf="$(printf '%s' "$_hj" | sed -n 's/.*"cloudflare":"\([^"]*\)".*/\1/p')"
        _pgg="$(printf '%s' "$_hj" | sed -n 's/.*"google":"\([^"]*\)".*/\1/p')"

        printf "  Durum        : ${GREEN}AKTİF (Otomatik Watchdog Açık)${NC}\n"
        printf "  CPU & Yük    : ${YELLOW}%s / %s / %s${NC} (%s Çekirdek)\n" "${_l1:-0}" "${_l5:-0}" "${_l15:-0}" "${_cores:-1}"
        printf "  RAM Durumu   : ${CYAN}%s / %s MB${NC} (Boş: %s MB)\n" "${_mused:-0}" "${_mtot:-0}" "${_mfree:-0}"
        printf "  Disk (/opt)  : ${CYAN}%%%s Kullanımda${NC} (Toplam: %s MB)\n" "${_dpct:-0}" "${_dtot:-0}"
        printf "  Açık Kalma   : %s\n" "${_up:--}"
        printf "  WAN (%s)    : İndirme %s MB / Yükleme %s MB\n" "${_wan:-wan}" "${_rxmb:-0}" "${_txmb:-0}"
        printf "  Oturumlar    : %s / %s (Conntrack)\n" "${_ctcur:-0}" "${_ctmax:-0}"
        printf "  Anlık Ping   : 1.1.1.1 -> ${GREEN}%s${NC} | 8.8.8.8 -> ${GREEN}%s${NC}\n\n" "${_pcf:--}" "${_pgg:--}"
        echo " [1] İstatistikleri Yenile"
        echo " [2] Canlı İzleme Modu (2sn Oto-Yenile — Çıkış: Ctrl+C)"
        echo " [3] Healthy Modülünü Kaldır"
        echo " [0] Geri"
        printf "\n  Seçiminiz: "
        read -r hc
        case "$hc" in
            1) menu_healthy; return 0 ;;
            2)
                trap 'return 0' INT
                while true; do
                    clear 2>/dev/null || true
                    _hj="$("$ZPRO_HEALTHY" metrics-json 2>/dev/null)"
                    _l1="$(printf '%s' "$_hj" | sed -n 's/.*"load1":"\([^"]*\)".*/\1/p')"
                    _mused="$(printf '%s' "$_hj" | sed -n 's/.*"used_mb":\([0-9]*\).*/\1/p' | head -n1)"
                    _mtot="$(printf '%s' "$_hj" | sed -n 's/.*"memory":{"total_mb":\([0-9]*\).*/\1/p')"
                    _dpct="$(printf '%s' "$_hj" | sed -n 's/.*"pct":\([0-9]*\).*/\1/p')"
                    _rxmb="$(printf '%s' "$_hj" | sed -n 's/.*"rx_mb":"\([^"]*\)".*/\1/p')"
                    _txmb="$(printf '%s' "$_hj" | sed -n 's/.*"tx_mb":"\([^"]*\)".*/\1/p')"
                    _pcf="$(printf '%s' "$_hj" | sed -n 's/.*"cloudflare":"\([^"]*\)".*/\1/p')"
                    printf "${CYAN}${BOLD}=== CANLI İZLEME ($(date '+%H:%M:%S')) ===${NC}  ${GRAY}(Çıkış: Ctrl+C)${NC}\n\n"
                    printf "  CPU Yük : ${YELLOW}%s${NC}  |  RAM : ${CYAN}%s / %s MB${NC}  |  Disk : ${CYAN}%%%s${NC}\n" "${_l1:-0}" "${_mused:-0}" "${_mtot:-0}" "${_dpct:-0}"
                    printf "  WAN     : ↓ %s MB / ↑ %s MB  |  Ping : ${GREEN}%s${NC}\n" "${_rxmb:-0}" "${_txmb:-0}" "${_pcf:--}"
                    sleep 2
                done
                ;;
            3)
                if confirm_yes "Healthy modülü kaldırılsın mı?" "h"; then
                    "$ZPRO_HEALTHY" remove
                fi
                ;;
        esac
    else
        printf "  Durum : ${YELLOW}KURULU DEĞİL (İsteğe Bağlı)${NC}\n\n"
        echo " [1] Healthy Modülünü Kur ve Aktif Et"
        echo " [0] Geri"
        printf "\n  Seçiminiz: "
        read -r hc
        [ "$hc" = "1" ] && "$ZPRO_HEALTHY" install
    fi
    pause_key
}

show_menu() {
    clear 2>/dev/null || true
    [ -f "$ZPRO_CONF" ] && . "$ZPRO_CONF"
    _ip="$(ip -4 addr show br0 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1 | head -n1)"
    [ -z "$_ip" ] && _ip="192.168.1.1"
    _pid="$(pgrep -x nfqws2 2>/dev/null | head -n1)"
    if [ -n "$_pid" ]; then
        _st="${GREEN}AKTİF (PID ${_pid})${NC}"
    else
        _st="${RED}DURDU${NC}"
    fi
    _web="$(pgrep -x lighttpd >/dev/null 2>&1 && echo "${GREEN}Açık (http://${_ip}:8088)${NC}" || echo "${YELLOW}Kapalı (Yalnızca Terminal)${NC}")"
    _scope_lbl="Tüm Ev Ağı"
    [ "${SCOPE_MODE:-global}" = "smart" ] && _scope_lbl="Seçili Cihazlar (Smart)"

    # Canlı Modem Yük & RAM & WAN özeti
    _load1="$(awk '{print $1}' /proc/loadavg 2>/dev/null || echo '0.00')"
    _mtot="$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mavail="$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo 2>/dev/null || awk '/MemFree/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mused=$((_mtot - _mavail))
    _mpct=0; [ "$_mtot" -gt 0 ] && _mpct=$((_mused * 100 / _mtot))
    _wan_if="$(ip route show default 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev"){print $(i+1); exit}}')"
    _dns_lbl="Modem Varsayılanı"
    if [ -f "${ZPRO_DIR}/config/dns_plugin.conf" ]; then
        . "${ZPRO_DIR}/config/dns_plugin.conf" 2>/dev/null || true
        [ "${DNS_ENABLED:-0}" = "1" ] && _dns_lbl="DoH (${DNS_PROVIDER})"
    fi
    _hlt_lbl="${GRAY}Kurulu Değil${NC}"
    if [ -f "${ZPRO_DIR}/config/healthy.conf" ]; then
        . "${ZPRO_DIR}/config/healthy.conf" 2>/dev/null || true
        [ "${HEALTHY_ENABLED:-0}" = "1" ] && _hlt_lbl="${GREEN}Aktif (Watchdog)${NC}"
    fi
    _dpct="$(df -m /opt 2>/dev/null | awk 'NR==2{print $5}' | tr -d '%')"
    _duse="$(df -m /opt 2>/dev/null | awk 'NR==2{print $3}')"
    _dtot="$(df -m /opt 2>/dev/null | awk 'NR==2{print $2}')"

    printf "${CYAN}${BOLD}"
    echo "============================================================"
    echo "       KEENETIC ZAPRET PRO (ZPro) - KONTROL MERKEZİ"
    echo "============================================================"
    printf "${NC}"
    printf "  Motor Durumu : %b  |  WAN: ${CYAN}%s${NC}\n" "$_st" "${_wan_if:-eth3}"
    printf "  Modem Yükü   : ${YELLOW}CPU %s${NC} | RAM: ${CYAN}%s/%sMB (%%%s)${NC} | Disk: ${CYAN}%s/%sMB (%%%s)${NC}\n" "$_load1" "$_mused" "$_mtot" "$_mpct" "${_duse:-0}" "${_dtot:-0}" "${_dpct:-0}"
    printf "  DPI Profili  : ${YELLOW}%s${NC}\n" "$(pretty_profile "${DPI_PROFILE:-tt_fiber_ttl3}")"
    printf "  Filtreleme   : ${CYAN}%s${NC} (%s)\n" "$(pretty_filter "${FILTER_MODE:-none}")" "$_scope_lbl"
    printf "  Protokol/DNS : ${CYAN}%s${NC}  |  DNS: ${GREEN}%s${NC}\n" "$(pretty_quic "${QUIC_MODE:-tcp_force}")" "$_dns_lbl"
    printf "  Healthy/Web  : %b  |  %b  |  Saat: ${GRAY}%s${NC}\n" "$_hlt_lbl" "$_web" "$(date '+%H:%M:%S' 2>/dev/null || echo '-')"
    printf "${GRAY}------------------------------------------------------------${NC}\n"
    printf "  ${BOLD}Yönetim & Yapılandırma${NC}\n"
    echo "   [1] İSS & DPI Profilini Değiştir"
    echo "   [2] Filtreleme, Kapsam ve QUIC Ayarları"
    echo "   [3] Listeye Domain veya Cihaz IP'si Ekle"
    echo "   [4] Eklentiler & Gizlilik DNS Merkezi (Cloudflare, AdGuard...)"
    echo "   [5] Healthy (Modem Sağlık & Donanım İstatistikleri)"
    echo ""
    printf "  ${BOLD}Servis & Tanılama${NC}\n"
    echo "   [6] Servisi Yönet (Yeniden Başlat / Başlat / Durdur)"
    echo "   [7] Bağlantı & 7'li Sağlık Testi Yap"
    echo "   [8] Sistem Kayıtlarını (Log) Görüntüle"
    echo ""
    printf "  ${BOLD}Sistem${NC}\n"
    echo "   [9] GitHub Üzerinden Güncelle"
    echo "   [10] Web Arayüzünü Aç / Kapat"
    echo "   [11] Zapret Pro'yu Sistemden Kaldır"
    echo "   [0] Çıkış"
    printf "${GRAY}------------------------------------------------------------${NC}\n"
    printf "  Seçiminiz [0-11]: "
}

while true; do
    show_menu
    read -r choice
    [ -z "$choice" ] && continue
    case "$choice" in
        1) menu_isp ;;
        2) menu_filter ;;
        3) menu_lists ;;
        4) menu_plugins ;;
        5) menu_healthy ;;
        6)
            printf "\n  [1] Yeniden Başlat   [2] Başlat   [3] Durdur   [0] İptal : "
            read -r scmd
            case "$scmd" in
                1)
                    printf "  ${CYAN}[INFO]${NC} Zapret servisi (nfqws2) yeniden başlatılıyor...\n"
                    "$ZPRO_CORE" restart >/dev/null 2>&1
                    printf "  ${GREEN}[OK]${NC} Zapret servisi yeniden başlatıldı.\n"
                    ;;
                2)
                    "$ZPRO_CORE" start >/dev/null 2>&1
                    printf "  ${GREEN}[OK]${NC} Servis başlatıldı.\n"
                    ;;
                3)
                    if confirm_yes "Zapret Pro servisi durdurulsun mı?" "h"; then
                        "$ZPRO_CORE" stop >/dev/null 2>&1
                        printf "  ${YELLOW}[OK]${NC} Servis durduruldu.\n"
                    fi
                    ;;
            esac
            pause_key
            ;;
        7) run_pretty_tests ;;
        8)
            echo ""
            printf "${CYAN}${BOLD}--- Son Sistem Kayıtları ---${NC}\n"
            if [ -s "${ZPRO_DIR}/logs/zpro.log" ]; then
                tail -n 30 "${ZPRO_DIR}/logs/zpro.log"
            else
                echo "  Henüz log kaydı yok."
            fi
            pause_key
            ;;
        9)
            echo ""
            if confirm_yes "GitHub üzerinden güncelleme kontrol edilip uygulansın mı?" "e"; then
                if "$ZPRO_CORE" update; then
                    printf "\n  ${GREEN}[OK]${NC} Yeni menü yükleniyor...\n"
                    sleep 1
                    exec /opt/bin/zpro
                else
                    printf "\n  ${RED}[HATA]${NC} Güncelleme sırasında bir hata oluştu.\n"
                fi
            else
                printf "  ${YELLOW}[İPTAL]${NC} Güncelleme iptal edildi.\n"
            fi
            pause_key
            ;;
        10)
            echo ""
            if pgrep -x lighttpd >/dev/null 2>&1; then
                if confirm_yes "Web Arayüzü kapatılsın mı?" "e"; then
                    /opt/etc/init.d/S80lighttpd stop >/dev/null 2>&1 || true
                    printf "  ${YELLOW}[OK]${NC} Web Arayüzü kapatıldı (yalnızca terminal aktif).\n"
                fi
            else
                if confirm_yes "Web Arayüzü başlatılsın mı?" "e"; then
                    /opt/etc/init.d/S80lighttpd start >/dev/null 2>&1 || true
                    printf "  ${GREEN}[OK]${NC} Web Arayüzü başlatıldı.\n"
                fi
            fi
            pause_key
            ;;
        11)
            echo ""
            if confirm_yes "UYARI: Zapret Pro sistemden tamamen kaldırılsın mı?" "h"; then
                "$ZPRO_CORE" stop >/dev/null 2>&1
                /opt/etc/init.d/S80lighttpd stop >/dev/null 2>&1 || true
                rm -f /opt/etc/init.d/S80lighttpd /opt/etc/init.d/S90zapret-pro /opt/etc/ndm/netfilter.d/000-zpro.sh /opt/bin/zpro /opt/bin/zapret-pro
                rm -rf "$ZPRO_DIR"
                printf "  ${GREEN}[OK]${NC} Zapret Pro sistemden tamamen kaldırıldı.\n"
                exit 0
            else
                printf "  ${YELLOW}[İPTAL]${NC} Kaldırma işlemi iptal edildi.\n"
                pause_key
            fi
            ;;
        0) exit 0 ;;
        *) printf "\n  ${RED}[HATA]${NC} Geçersiz seçim!\n"; pause_key ;;
    esac
done
