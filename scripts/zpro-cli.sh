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

# Only select presentation strings. Never source the language preference.
ui_text() {
    if [ "$ui_lang" = en ]; then printf '%s' "$2"; else printf '%s' "$1"; fi
}

ui_line() {
    if [ "$ui_lang" = en ]; then printf '%s\n' "$2"; else printf '%s\n' "$1"; fi
}

ui_printf() {
    if [ "$ui_lang" = en ]; then ui_fmt=$2; else ui_fmt=$1; fi
    shift 2
    printf "$ui_fmt" "$@"
}

ui_lang=tr
language_file="$ZPRO_DIR/config/language"
if [ -r "$language_file" ]; then
    read -r saved_lang < "$language_file" || saved_lang=tr
    [ "$saved_lang" = en ] && ui_lang=en
fi

menu_language() {
    printf '\n  Dil / Language\n  [1] Türkçe    [2] English\n'
    ui_printf '  [0] Geri\n  Seçiminiz [0-2]: ' '  [0] Back\n  Your choice [0-2]: '
    read -r language_answer || return 0
    case "$language_answer" in
        1) new_lang=tr ;;
        2) new_lang=en ;;
        0|'') return 0 ;;
        *) ui_line '  Geçersiz seçim!' '  Invalid selection.'; pause_key; return 0 ;;
    esac
    if printf '%s\n' "$new_lang" > "$language_file.tmp.$$" &&
       mv -f "$language_file.tmp.$$" "$language_file"; then
        ui_lang=$new_lang
    else
        rm -f "$language_file.tmp.$$"
        ui_line '  Dil tercihi kaydedilemedi.' '  Could not save the language preference.'
        pause_key
    fi
}

# Translate only human-facing output. Keep the CGI protocol, stored logs,
# service configuration and device identifiers in their original form.
ui_value() {
    if [ "$ui_lang" != en ]; then printf '%s' "$1"; return; fi
    case "$1" in
        'DNS çözümlemesi başarısız — Keenetic DNS (DoH/DoT) ayarınızı kontrol edin.') printf '%s' 'DNS resolution failed. Check your Keenetic DNS settings (DoH/DoT).' ;;
        'İSS DNS yönlendirmesi tespit edildi — Modemden DoH/DoT (1.1.1.1) aktif edin.') printf '%s' 'ISP DNS redirection detected. Enable DoH/DoT (1.1.1.1) on the router.' ;;
        'DPI veya zaman aşımı engeli — Farklı bir DPI profili (Dengeli veya Agresif) deneyin.') printf '%s' 'DPI filtering or timeout. Try a different DPI profile (Balanced or Aggressive).' ;;
        'Zaman aşımı') printf '%s' 'Timeout' ;;
        'Cloudflare Aile Koruması (1.1.1.3)') printf '%s' 'Cloudflare Family (1.1.1.3)' ;;
        'AdGuard DNS (Reklam & İzleyici Engelli)') printf '%s' 'AdGuard DNS (ad and tracker blocking)' ;;
        'Quad9 Güvenlik Odaklı (9.9.9.9)') printf '%s' 'Quad9 Security (9.9.9.9)' ;;
        'Mullvad Sıfır Kayıt (Gizlilik)') printf '%s' 'Mullvad No-Log (privacy)' ;;
        'Özel DoH Sunucusu') printf '%s' 'Custom DoH server' ;;
        'Modem Varsayılanı (Otomatik)') printf '%s' 'Router default (automatic)' ;;
        'Yok (Modem Varsayılanı)') printf '%s' 'None (router default)' ;;
        'Modem Varsayılanı') printf '%s' 'Router default' ;;
        'Bilinmiyor') printf '%s' 'Unknown' ;;
        'Yok') printf '%s' 'None' ;;
        *g\ *s\ *d) printf '%s' "$1" | sed 's/^\([0-9]*\)g \([0-9]*\)s \([0-9]*\)d$/\1d \2h \3m/' ;;
        *) printf '%s' "$1" ;;
    esac
}

ui_run() {
    if [ "$ui_lang" != en ]; then "$@"; return; fi
    if [ "$1" = tail ]; then
        "$@" | sed '
        s~Varsayılan yapılandırma hazırlandı (Profil: ~Default configuration created (profile: ~g
        s~Geçiş modu (passthrough) aktif; nfqws2 başlatılmadı\.~Passthrough enabled. nfqws2 was not started.~g
        s~HATA: nfqws2 bulunamadı~ERROR: nfqws2 not found~g
        s~nfqws2 ilk denemede hata verdi~nfqws2 failed on the first attempt~g
        s~standart parametrelerle deneniyor\.\.\.~retrying with the default parameters...~g
        s~HATA: nfqws2 başlatılamadı (Profil: ~ERROR: Could not start nfqws2 (profile: ~g
        s~İnternetin kesilmemesi için firewall kuralları temizleniyor\.~Clearing firewall rules to keep the connection available.~g
        s~Özel NFQWS2_OPT hatalı olabilir; güvenli TT Dengeli (tt_fiber_ttl3) profiline dönülüyor\.\.\.~Custom NFQWS2_OPT may be invalid. Restoring TT Balanced (tt_fiber_ttl3)...~g
        s~nfqws2 ve firewall kuralları başlatıldı (Profil: ~Started nfqws2 and applied firewall rules (profile: ~g
        s~, Filtre: ~, filter: ~g
        s~nfqws2 ve ZPro firewall kuralları durduruldu\.~Stopped nfqws2 and removed ZPro firewall rules.~g
        s~Auto-Blockcheck başarılı: ~Auto-Blockcheck succeeded: ~g
        s~Otomatik İSS Optimizasyonu: ~Automatic ISP optimization: ~g
        s~sn) uygulandı\.~s) applied.~g
        s~Fabrika varsayılan ayarlarına sıfırlandı\.~Factory defaults restored.~g
        s~GitHub üzerinden güncelleme kontrol ediliyor~Checking for updates on GitHub~g
        s~Güncelleme iptal: ~Update cancelled: ~g
        s~ sözdizimi doğrulamasından geçemedi\.~ failed syntax validation.~g
        s~Güncelleme hatası: ~Update failed: ~g
        s~ indirilemedi; mevcut kurulum korundu\.~ could not be downloaded. Existing installation preserved.~g
        s~Güncelleme doğrulandı ve tamamlandı!~Update verified and completed.~g
        s~nfqws2 durmuş tespit edildi, otomatik yeniden başlatılıyor\.~nfqws2 stopped. Restarting automatically.~g
        s~HATA: https-dns-proxy kurulu değil\.~ERROR: https-dns-proxy is not installed.~g
        s~Gizlilik DNS başlatıldı: ~Encrypted DNS started: ~g
        s~Gizlilik DNS devre dışı bırakıldı\.~Encrypted DNS disabled.~g
        s~Multisplit (Minimum Yük)~Multisplit (minimal load)~g
        s~TTL2 Fake (Klasik)~TTL2 Fake (classic)~g
    '
        return
    fi
    case "$2" in
        auto-blockcheck|auto-isp) printf '  Testing your connection...\n' ;;
        update) printf '  Checking for updates...\n' ;;
        install) printf '  Installing...\n' ;;
    esac
    # Keep the original exit status, notably for the menu reload after update.
    ui_status=0
    ui_output="$("$@")" || ui_status=$?
    printf '%s\n' "$ui_output" | sed '
        s~Hiçbir strateji yanıt alamadı\. DNS (DoH) ayarınızı kontrol edin\.~No strategy received a response. Check your DNS (DoH) settings.~g
        s~Multisplit (Minimum Yük)~Multisplit (minimal load)~g
        s~TTL2 Fake (Klasik)~TTL2 Fake (classic)~g
        s~Cloudflare Aile Koruması (1\.1\.1\.3)~Cloudflare Family (1.1.1.3)~g
        s~AdGuard DNS (Reklam & İzleyici Engelli)~AdGuard DNS (ad and tracker blocking)~g
        s~Quad9 Güvenlik Odaklı (9\.9\.9\.9)~Quad9 Security (9.9.9.9)~g
        s~Mullvad Sıfır Kayıt (Gizlilik)~Mullvad No-Log (privacy)~g
        s~Özel DoH Sunucusu~Custom DoH server~g
        s~\[INFO\] OPKG üzerinden '\''https-dns-proxy'\'' paketi kuruluyor\.\.\.~[INFO] Installing https-dns-proxy via OPKG...~g
        s~\[HATA\] https-dns-proxy kurulamadı! İnternet ve OPKG bağlantısını kontrol edin\.~[ERROR] Could not install https-dns-proxy. Check internet and OPKG access.~g
        s~\[OK\] Gizlilik DNS eklentisi ve https-dns-proxy paketi sistemden kaldırıldı\.~[OK] DNS add-on and https-dns-proxy removed.~g
        s~\[OK\] Gizlilik DNS eklentisi devre dışı bırakıldı, modem varsayılan DNS'\''ine dönüldü\.~[OK] DNS add-on disabled. Router DNS defaults restored.~g
        s~\[OK\] Healthy modem sağlık modülü kuruldu ve aktif edildi!~[OK] Healthy installed and enabled.~g
        s~\[OK\] Healthy modülü devre dışı bırakıldı ve kaldırıldı\.~[OK] Healthy disabled and removed.~g
        s~\[YOK\]~[FAIL]~g
        s~Yanıt yok~No response~g
        s~\[HATA\]~[ERROR]~g
        s~\[SEBEP\]~[REASON]~g
        s~SÖZDİZİMİ HATASI~SYNTAX ERROR~g
        s~HATA~ERROR~g
        s~GitHub üzerinden güncelleme alınıyor~Fetching update from GitHub~g
        s~GitHub'\''a erişilemedi veya dosya bulunamadı~GitHub unavailable or file not found~g
        s~Mevcut ayarlarınız korundu\.~Existing settings preserved.~g
        s~Dosyalar doğrulandı, Zapret2 motoru yeniden başlatılıyor\.\.\.~Files verified. Restarting Zapret2...~g
        s~Güncelleme tamamlandı!~Update complete.~g
        s~için en hızlı DPI parametresi aranıyor\.\.\.~— testing DPI strategies...~g
        s~En hızlı strateji bulundu ve uygulandı:~Fastest strategy applied:~g
        s~ sn)~ s)~g
        s~Hiçbir strateji '\''~No response for '\''~g
        s~'\'' için yanıt alamadı\. DNS (DoH) ayarınızı kontrol edin\.~'\''. Check your DNS (DoH) settings.~g
        s~İnternet hattınız için çoklu platform testi yapılıyor~Testing multiple services on your connection~g
        s~/4 site (Ort:~/4 sites (avg:~g
        s~/4 site, ort\.~/4 sites, avg.~g
        s~İnternetiniz için en iyi ayar uygulandı:~Best strategy applied:~g
        s~ kuruldu ve aktif edildi!~ installed and enabled!~g
    '
    return "$ui_status"
}

pause_key() {
    ui_printf "\n  Devam etmek için Enter'a basın..." "\n  Press Enter to continue..."
    read -r _
}

confirm_yes() {
    # $1 = soru, $2 = default (e/h)
    _def="${2:-e}"
    if [ "$_def" = "e" ]; then
        ui_printf "  %s [E/h]: " "  %s [Y/n]: " "$1"
    else
        ui_printf "  %s [e/H]: " "  %s [y/N]: " "$1"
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
        tt_fiber_ttl3)     ui_line "Türk Telekom (Dengeli TTL3 + Multisplit)" "Türk Telekom (Balanced TTL3 + Multisplit)" ;;
        tt_stream_opt)     ui_line "Türk Telekom (Fiber Akıllı Multisplit)" "Türk Telekom (Smart Fiber Multisplit)" ;;
        tt_fiber_ttl2)     ui_line "Klasik TTL2 Fake" "Classic TTL2 Fake" ;;
        superonline_fiber) echo "Turkcell Superonline (Hostcase + TTL6)" ;;
        turknet_gigafiber) echo "TurkNet (GigaFiber / VDSL)" ;;
        kablonet)          echo "Kablonet / Türksat (Multidisorder)" ;;
        vodafone)          echo "Vodafone Net (UnixEOL + TTL4)" ;;
        tt_aggressive)     ui_line "Agresif Mod (Multidisorder + Seqovl)" "Aggressive mode (Multidisorder + Seqovl)" ;;
        passthrough)       ui_line "Geçiş Modu (Bypass Kapalı)" "Passthrough (bypass off)" ;;
        custom)            ui_line "Özel NFQWS2 Parametresi" "Custom NFQWS2 parameters" ;;
        *)                 ui_line "${1:-Bilinmiyor}" "${1:-Unknown}" ;;
    esac
}

pretty_filter() {
    case "${1:-}" in
        none)         ui_line "Tüm Siteler (Global)" "All sites (Global)" ;;
        autohostlist) ui_line "Akıllı Liste (Autohostlist)" "Smart list (Autohostlist)" ;;
        hostlist)     ui_line "Sadece Kullanıcı Listesi" "User list only" ;;
        *)            echo "${1:-Global}" ;;
    esac
}

pretty_quic() {
    case "${1:-}" in
        tcp_force)   ui_line "TCP Öncelikli (HTTP/2 Optimize)" "Prefer TCP (optimized for HTTP/2)" ;;
        bypass)      ui_line "Akıllı QUIC Bypass (UDP Fake)" "Smart QUIC bypass (UDP Fake)" ;;
        passthrough) ui_line "QUIC Dokunma (Passthrough)" "Leave QUIC unchanged (passthrough)" ;;
        *)           ui_line "${1:-TCP Öncelikli}" "${1:-Prefer TCP}" ;;
    esac
}

menu_isp() {
    clear 2>/dev/null || true
    ui_printf "${CYAN}${BOLD}--- İSS & DPI Profili Seçimi ---${NC}\n\n" "${CYAN}${BOLD}--- Select ISP and DPI profile ---${NC}\n\n"
    ui_line " [1] Türk Telekom — Dengeli (TTL3 Fake + Multisplit)" " [1] Türk Telekom — Balanced (TTL3 Fake + Multisplit)"
    ui_line " [2] Türk Telekom — Fiber Akıllı (Multisplit)" " [2] Türk Telekom — Smart Fiber (Multisplit)"
    echo " [3] Turkcell Superonline — Fiber (Hostcase + TTL6)"
    echo " [4] TurkNet — GigaFiber / VDSL (Multisplit)"
    echo " [5] Kablonet / Türksat — Multidisorder"
    echo " [6] Vodafone Net — UnixEOL + TTL4"
    ui_line " [7] Agresif Mod (Tüm İSS'ler İçin Sıkı DPI Çözümü)" " [7] Aggressive mode (strict DPI filtering, all ISPs)"
    ui_line " [8] Geçiş Modu (Bypass Geçici Kapalı)" " [8] Passthrough (bypass temporarily off)"
    ui_line " [9] Otomatik Blockcheck (Tek Domain İçin En İyi Ayar)" " [9] Automatic Blockcheck (best settings for one domain)"
    ui_line " [10] İnternetime Göre Otomatik Bul (Çoklu Platform Testi)" " [10] Find settings for my connection (multiple services)"
    ui_line " [0] Ana Menüye Dön" " [0] Back to main menu"
    ui_printf "\n  Seçiminiz [0-10]: " "\n  Your choice [0-10]: "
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
            ui_printf "\n  Test edilecek domain (Enter = discord.com): " "\n  Domain to test (Enter = discord.com): "
            read -r bdom
            echo ""
            ui_run "$ZPRO_CORE" auto-blockcheck "${bdom:-discord.com}" cli
            pause_key
            return 0
            ;;
        10)
            echo ""
            ui_run "$ZPRO_CORE" auto-isp cli
            pause_key
            return 0
            ;;
        0) return 0 ;;
        *) ui_printf "\n  ${RED}[HATA]${NC} Geçersiz seçim!\n" "\n  ${RED}[ERROR]${NC} Invalid selection.\n"; pause_key; return 0 ;;
    esac
    _profile_name="$(pretty_profile "$_new")"
    if confirm_yes "$(ui_text "Profil '$_profile_name' olarak değiştirilsin mi?" "Switch to '$_profile_name'?")" "e"; then
        set_conf_val DPI_PROFILE "$_new"
        ui_printf "  ${CYAN}[INFO]${NC} Ayar kaydedildi, Zapret servisi (nfqws2) yeniden başlatılıyor...\n" "  ${CYAN}[INFO]${NC} Setting saved. Restarting Zapret (nfqws2)...\n"
        "$ZPRO_CORE" restart >/dev/null 2>&1
        ui_printf "  ${GREEN}[OK]${NC} Profil güncellendi ve Zapret servisi yeniden başlatıldı!\n" "  ${GREEN}[OK]${NC} Profile updated and Zapret restarted.\n"
    else
        ui_printf "  ${YELLOW}[İPTAL]${NC} Değişiklik yapılmadı.\n" "  ${YELLOW}[CANCELLED]${NC} No changes made.\n"
    fi
    pause_key
}

menu_filter() {
    clear 2>/dev/null || true
    ui_printf "${CYAN}${BOLD}--- Filtreleme, Kapsam & Protokol ---${NC}\n\n" "${CYAN}${BOLD}--- Filtering, scope and protocol ---${NC}\n\n"
    ui_line " [1] Filtre: Tüm Siteler (Global)" " [1] Filter: All sites (Global)"
    ui_line " [2] Filtre: Akıllı Liste (Autohostlist - Önerilen)" " [2] Filter: Smart list (Autohostlist - recommended)"
    ui_line " [3] Filtre: Sadece Kullanıcı Listesi (Hostlist)" " [3] Filter: User list only (Hostlist)"
    ui_line " [4] Ağ Kapsamı: Tüm Ev Ağı / Sadece Seçili Cihazlar" " [4] Scope: Entire network / Selected devices only"
    ui_line " [5] QUIC Modu: TCP Öncelikli / Akıllı Bypass / Passthrough" " [5] QUIC mode: Prefer TCP / Smart bypass / Passthrough"
    ui_line " [0] Ana Menüye Dön" " [0] Back to main menu"
    ui_printf "\n  Seçiminiz [0-5]: " "\n  Your choice [0-5]: "
    read -r f
    case "$f" in
        1) set_conf_val FILTER_MODE "none"; _msg="$(ui_text "Filtre: Tüm Siteler (Global)" "Filter: All sites (Global)")" ;;
        2) set_conf_val FILTER_MODE "autohostlist"; _msg="$(ui_text "Filtre: Akıllı Liste (Autohostlist)" "Filter: Smart list (Autohostlist)")" ;;
        3) set_conf_val FILTER_MODE "hostlist"; _msg="$(ui_text "Filtre: Sadece Kullanıcı Listesi" "Filter: User list only")" ;;
        4)
            ui_printf "  Kapsam ([1] Tüm Ağ, [2] Sadece Seçili Cihazlar): " "  Scope ([1] Entire network, [2] Selected devices only): "
            read -r sc
            if [ "$sc" = "2" ]; then
                set_conf_val SCOPE_MODE "smart"; _msg="$(ui_text "Kapsam: Seçili Cihazlar (Smart)" "Scope: Selected devices (Smart)")"
            else
                set_conf_val SCOPE_MODE "global"; _msg="$(ui_text "Kapsam: Tüm Ev Ağı" "Scope: Entire home network")"
            fi
            ;;
        5)
            ui_printf "  QUIC ([1] TCP Öncelikli, [2] Akıllı Bypass, [3] Passthrough): " "  QUIC ([1] Prefer TCP, [2] Smart bypass, [3] Passthrough): "
            read -r qm
            case "$qm" in
                2) set_conf_val QUIC_MODE "bypass"; _msg="$(ui_text "QUIC: Akıllı Bypass" "QUIC: Smart bypass")" ;;
                3) set_conf_val QUIC_MODE "passthrough"; _msg="QUIC: Passthrough" ;;
                *) set_conf_val QUIC_MODE "tcp_force"; _msg="$(ui_text "QUIC: TCP Öncelikli" "QUIC: Prefer TCP")" ;;
            esac
            ;;
        0) return 0 ;;
        *) ui_printf "\n  ${RED}[HATA]${NC} Geçersiz seçim!\n" "\n  ${RED}[ERROR]${NC} Invalid selection.\n"; pause_key; return 0 ;;
    esac
    ui_printf "  ${CYAN}[INFO]${NC} Ayar kaydediliyor, Zapret servisi (nfqws2) yeniden başlatılıyor...\n" "  ${CYAN}[INFO]${NC} Saving settings and restarting Zapret (nfqws2)...\n"
    "$ZPRO_CORE" restart >/dev/null 2>&1
    ui_printf "  ${GREEN}[OK]${NC} %s uygulandı ve Zapret servisi yeniden başlatıldı!\n" "  ${GREEN}[OK]${NC} %s applied and Zapret restarted.\n" "$_msg"
    pause_key
}

menu_lists() {
    clear 2>/dev/null || true
    ui_printf "${CYAN}${BOLD}--- Domain & Cihaz Yönetimi ---${NC}\n\n" "${CYAN}${BOLD}--- Domains and devices ---${NC}\n\n"
    ui_line " [1] Kullanıcı Listesine Domain Ekle" " [1] Add a domain to the user list"
    ui_line " [2] Smart Mod İçin Cihaz IP Adresi Ekle" " [2] Add a device IP for Smart mode"
    ui_line " [0] Ana Menüye Dön" " [0] Back to main menu"
    ui_printf "\n  Seçiminiz [0-2]: " "\n  Your choice [0-2]: "
    read -r lc
    case "$lc" in
        1)
            ui_printf "  Domain (örn: discord.com): " "  Domain (e.g. discord.com): "
            read -r dom
            dom="$(printf '%s' "$dom" | tr -cd 'a-zA-Z0-9.-' | tr 'A-Z' 'a-z')"
            if [ -n "$dom" ]; then
                touch "$USER_LIST"
                if grep -qxF "$dom" "$USER_LIST" 2>/dev/null; then
                    ui_printf "  ${YELLOW}[BİLGİ]${NC} %s zaten listede mevcut.\n" "  ${YELLOW}[INFO]${NC} %s is already on the list.\n" "$dom"
                else
                    echo "$dom" >> "$USER_LIST"
                    [ -f "$ZPRO_CONF" ] && . "$ZPRO_CONF"
                    if [ "${FILTER_MODE:-none}" != "none" ]; then
                        ui_printf "  ${CYAN}[INFO]${NC} Zapret servisi (nfqws2) yeniden başlatılıyor...\n" "  ${CYAN}[INFO]${NC} Restarting Zapret (nfqws2)...\n"
                        "$ZPRO_CORE" restart >/dev/null 2>&1
                        ui_printf "  ${GREEN}[OK]${NC} %s eklendi ve Zapret servisi yeniden başlatıldı.\n" "  ${GREEN}[OK]${NC} %s added and Zapret restarted.\n" "$dom"
                    else
                        ui_printf "  ${GREEN}[OK]${NC} %s listeye eklendi (Global modda yeniden başlatma gerekmez).\n" "  ${GREEN}[OK]${NC} %s added to the list (no restart needed in Global mode).\n" "$dom"
                    fi
                fi
            else
                ui_printf "  ${RED}[HATA]${NC} Geçerli bir domain girmediniz.\n" "  ${RED}[ERROR]${NC} Enter a valid domain.\n"
            fi
            pause_key
            ;;
        2)
            ui_printf "  Cihaz IP (örn: 192.168.1.50): " "  Device IP (e.g. 192.168.1.50): "
            read -r cip
            cip="$(printf '%s' "$cip" | tr -cd '0-9.')"
            if [ -n "$cip" ]; then
                touch "$ZPRO_CLIENTS"
                if grep -qxF "$cip" "$ZPRO_CLIENTS" 2>/dev/null; then
                    ui_printf "  ${YELLOW}[BİLGİ]${NC} %s zaten Smart listede mevcut.\n" "  ${YELLOW}[INFO]${NC} %s is already on the Smart list.\n" "$cip"
                else
                    echo "$cip" >> "$ZPRO_CLIENTS"
                    [ -f "$ZPRO_CONF" ] && . "$ZPRO_CONF"
                    if [ "${SCOPE_MODE:-global}" = "smart" ]; then
                        ui_printf "  ${CYAN}[INFO]${NC} Firewall kuralları güncelleniyor...\n" "  ${CYAN}[INFO]${NC} Updating firewall rules...\n"
                        "$ZPRO_CORE" apply-firewall >/dev/null 2>&1
                        ui_printf "  ${GREEN}[OK]${NC} %s Smart Cihazlara eklendi (kesintisiz uygulandı).\n" "  ${GREEN}[OK]${NC} %s added to Smart devices without interrupting the service.\n" "$cip"
                    else
                        ui_printf "  ${GREEN}[OK]${NC} %s Smart listeye eklendi.\n" "  ${GREEN}[OK]${NC} %s added to the Smart list.\n" "$cip"
                    fi
                fi
            else
                ui_printf "  ${RED}[HATA]${NC} Geçerli bir IP girmediniz.\n" "  ${RED}[ERROR]${NC} Enter a valid IP address.\n"
            fi
            pause_key
            ;;
        0) return 0 ;;
    esac
}

run_pretty_tests() {
    ui_printf "\n  Test edilecek domain (7'li Sağlık Testi için Enter): " "\n  Domain to test (press Enter for all seven checks): "
    read -r dom
    echo ""
    if [ -z "$dom" ]; then
        ui_printf "  ${CYAN}[INFO]${NC} 7 popüler platform ve DNS test ediliyor, lütfen bekleyin...\n\n" "  ${CYAN}[INFO]${NC} Testing seven services and DNS. Please wait...\n\n"
        for d in discord.com kick.com twitch.tv roblox.com pastebin.com wattpad.com youtube.com; do
            _r="$("$ZPRO_CORE" test-domain "$d")"
            _ok="$(printf '%s' "$_r" | sed -n 's/.*"ok":\([a-z]*\).*/\1/p')"
            _code="$(printf '%s' "$_r" | sed -n 's/.*"http_code":"\([^"]*\)".*/\1/p')"
            _time="$(printf '%s' "$_r" | sed -n 's/.*"time_sec":"\([^"]*\)".*/\1/p')"
            _reason="$(printf '%s' "$_r" | sed -n 's/.*"reason":"\([^"]*\)".*/\1/p')"
            if [ "$_ok" = "true" ]; then
                ui_printf "   ${GREEN}[OK]${NC}   %-16s -> HTTP %-3s (%s sn)\n" "   ${GREEN}[OK]${NC}   %-16s -> HTTP %-3s (%s s)\n" "$d" "$_code" "$_time"
            else
                ui_printf "   ${RED}[HATA]${NC} %-16s -> Erişilemedi (HTTP %s)\n" "   ${RED}[ERROR]${NC} %-16s -> Unreachable (HTTP %s)\n" "$d" "${_code:-000}"
                [ -n "$_reason" ] && ui_printf "          ${YELLOW}Sebep:${NC} %s\n" "          ${YELLOW}Reason:${NC} %s\n" "$(ui_value "$_reason")"
            fi
        done
    else
        ui_printf "  ${CYAN}[INFO]${NC} %s test ediliyor...\n\n" "  ${CYAN}[INFO]${NC} Testing %s...\n\n" "$dom"
        _r="$("$ZPRO_CORE" test-domain "$dom")"
        _ok="$(printf '%s' "$_r" | sed -n 's/.*"ok":\([a-z]*\).*/\1/p')"
        _dns="$(printf '%s' "$_r" | sed -n 's/.*"dns_ip":"\([^"]*\)".*/\1/p')"
        _code="$(printf '%s' "$_r" | sed -n 's/.*"http_code":"\([^"]*\)".*/\1/p')"
        _time="$(printf '%s' "$_r" | sed -n 's/.*"time_sec":"\([^"]*\)".*/\1/p')"
        _reason="$(printf '%s' "$_r" | sed -n 's/.*"reason":"\([^"]*\)".*/\1/p')"
        if [ "$_ok" = "true" ]; then
            ui_printf "   ${GREEN}[OK]${NC} %s erişilebilir! (DNS: %s | HTTP %s | %s sn)\n" "   ${GREEN}[OK]${NC} %s is reachable! (DNS: %s | HTTP %s | %s s)\n" "$dom" "$_dns" "$_code" "$_time"
        else
            ui_printf "   ${RED}[HATA]${NC} %s yanıt vermedi (DNS: %s | HTTP %s)\n" "   ${RED}[ERROR]${NC} %s did not respond (DNS: %s | HTTP %s)\n" "$dom" "$_dns" "${_code:-000}"
            [ -n "$_reason" ] && ui_printf "   ${YELLOW}Sebep:${NC} %s\n" "   ${YELLOW}Reason:${NC} %s\n" "$(ui_value "$_reason")"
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

    ui_printf "${CYAN}${BOLD}--- Eklentiler & Gizlilik DNS Merkezi ---${NC}\n\n" "${CYAN}${BOLD}--- Add-ons and encrypted DNS ---${NC}\n\n"
    ui_printf "  Modem Varsayılan DNS : ${YELLOW}%s${NC}\n" "  Router default DNS   : ${YELLOW}%s${NC}\n" "$(ui_value "${_sys_dns:-Bilinmiyor}")"
    ui_printf "  Aktif ZPro DNS       : ${GREEN}%s${NC}\n" "  Active ZPro DNS      : ${GREEN}%s${NC}\n" "$(ui_value "${_act_dns:-Yok}")"
    ui_printf "  Paket (https-dns)    : %s\n\n" "  Package (https-dns)    : %s\n\n" "$([ "$_pkg" = "true" ] && ui_text "Kurulu" "Installed" || ui_text "Kurulu Değil" "Not installed")"
    ui_line " [1] Cloudflare DoH (1.1.1.1 — Hızlı & Gizli)" " [1] Cloudflare DoH (1.1.1.1 — Fast and private)"
    ui_line " [2] AdGuard DNS (Reklam & İzleyici Engelleyici)" " [2] AdGuard DNS (Ad and tracker blocking)"
    ui_line " [3] Quad9 DoH (9.9.9.9 — Güvenlik Odaklı)" " [3] Quad9 DoH (9.9.9.9 — Security)"
    ui_line " [4] Mullvad DoH (Sıfır Kayıt Gizlilik)" " [4] Mullvad DoH (No logs)"
    ui_line " [5] Cloudflare Aile (1.1.1.3 — Zararlı/Yetişkin Filtreli)" " [5] Cloudflare Family (1.1.1.3 — malware and adult content filter)"
    ui_line " [6] Özel DoH URL (NextDNS / ControlD)" " [6] Custom DoH URL (NextDNS / ControlD)"
    ui_line " [7] Eklentiyi Devre Dışı Bırak (Varsayılana Dön)" " [7] Disable add-on (restore default DNS)"
    ui_line " [8] Paketi Sistemden Tamamen Kaldır" " [8] Remove package completely"
    ui_line " [0] Ana Menüye Dön" " [0] Back to main menu"
    ui_printf "\n  Seçiminiz [0-8]: " "\n  Your choice [0-8]: "
    read -r dp
    case "$dp" in
        1) ui_run "$ZPRO_PLUGINS" install cloudflare ;;
        2) ui_run "$ZPRO_PLUGINS" install adguard ;;
        3) ui_run "$ZPRO_PLUGINS" install quad9 ;;
        4) ui_run "$ZPRO_PLUGINS" install mullvad ;;
        5) ui_run "$ZPRO_PLUGINS" install cloudflare_family ;;
        6)
            ui_printf "  Özel DoH URL (https://...): " "  Custom DoH URL (https://...): "
            read -r curl_url
            [ -n "$curl_url" ] && ui_run "$ZPRO_PLUGINS" install custom "$curl_url"
            ;;
        7) ui_run "$ZPRO_PLUGINS" remove ;;
        8)
            if confirm_yes "$(ui_text "https-dns-proxy paketi sistemden kaldırılsın mı?" "Remove the https-dns-proxy package?")" "h"; then
                ui_run "$ZPRO_PLUGINS" remove purge
            fi
            ;;
        0) return 0 ;;
        *) ui_printf "\n  ${RED}[HATA]${NC} Geçersiz seçim!\n" "\n  ${RED}[ERROR]${NC} Invalid selection.\n" ;;
    esac
    pause_key
}

menu_healthy() {
    clear 2>/dev/null || true
    _hj="$("$ZPRO_HEALTHY" metrics-json 2>/dev/null)"
    _hen="$(printf '%s' "$_hj" | sed -n 's/.*"enabled":\([a-z]*\).*/\1/p')"
    ui_printf "${CYAN}${BOLD}--- Healthy (Modem Sağlık & Donanım İstatistikleri) ---${NC}\n\n" "${CYAN}${BOLD}--- Healthy (Router health and hardware statistics) ---${NC}\n\n"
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

        ui_printf "  Durum        : ${GREEN}AKTİF (Otomatik Watchdog Açık)${NC}\n" "  Status       : ${GREEN}ACTIVE (automatic watchdog enabled)${NC}\n"
        ui_printf "  CPU & Yük    : ${YELLOW}%s / %s / %s${NC} (%s Çekirdek)\n" "  CPU load     : ${YELLOW}%s / %s / %s${NC} (%s cores)\n" "${_l1:-0}" "${_l5:-0}" "${_l15:-0}" "${_cores:-1}"
        ui_printf "  RAM Durumu   : ${CYAN}%s / %s MB${NC} (Boş: %s MB)\n" "  Memory       : ${CYAN}%s / %s MB${NC} (Free: %s MB)\n" "${_mused:-0}" "${_mtot:-0}" "${_mfree:-0}"
        ui_printf "  Disk (/opt)  : ${CYAN}%%%s Kullanımda${NC} (Toplam: %s MB)\n" "  Disk (/opt)  : ${CYAN}%s%% used${NC} (Total: %s MB)\n" "${_dpct:-0}" "${_dtot:-0}"
        ui_printf "  Açık Kalma   : %s\n" "  Uptime       : %s\n" "$(ui_value "${_up:--}")"
        ui_printf "  WAN (%s)    : İndirme %s MB / Yükleme %s MB\n" "  WAN (%s)    : Download %s MB / Upload %s MB\n" "${_wan:-wan}" "${_rxmb:-0}" "${_txmb:-0}"
        ui_printf "  Oturumlar    : %s / %s (Conntrack)\n" "  Sessions     : %s / %s (Conntrack)\n" "${_ctcur:-0}" "${_ctmax:-0}"
        ui_printf "  Anlık Ping   : 1.1.1.1 -> ${GREEN}%s${NC} | 8.8.8.8 -> ${GREEN}%s${NC}\n\n" "  Live ping    : 1.1.1.1 -> ${GREEN}%s${NC} | 8.8.8.8 -> ${GREEN}%s${NC}\n\n" "$(ui_value "${_pcf:--}")" "$(ui_value "${_pgg:--}")"
        ui_line " [1] İstatistikleri Yenile" " [1] Refresh statistics"
        ui_line " [2] Canlı İzleme Modu (2sn Oto-Yenile — Çıkış: Ctrl+C)" " [2] Live view (refresh every 2s — Ctrl+C to exit)"
        ui_line " [3] Healthy Modülünü Kaldır" " [3] Remove Healthy"
        ui_line " [0] Geri" " [0] Back"
        ui_printf "\n  Seçiminiz: " "\n  Your choice: "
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
                    ui_printf "${CYAN}${BOLD}=== CANLI İZLEME ($(date '+%H:%M:%S')) ===${NC}  ${GRAY}(Çıkış: Ctrl+C)${NC}\n\n" "${CYAN}${BOLD}=== LIVE VIEW ($(date '+%H:%M:%S')) ===${NC}  ${GRAY}(Exit: Ctrl+C)${NC}\n\n"
                    ui_printf "  CPU Yük : ${YELLOW}%s${NC}  |  RAM : ${CYAN}%s / %s MB${NC}  |  Disk : ${CYAN}%%%s${NC}\n" "  CPU load : ${YELLOW}%s${NC}  |  RAM : ${CYAN}%s / %s MB${NC}  |  Disk : ${CYAN}%s%%${NC}\n" "${_l1:-0}" "${_mused:-0}" "${_mtot:-0}" "${_dpct:-0}"
                    printf "  WAN     : ↓ %s MB / ↑ %s MB  |  Ping : ${GREEN}%s${NC}\n" "${_rxmb:-0}" "${_txmb:-0}" "$(ui_value "${_pcf:--}")"
                    sleep 2
                done
                ;;
            3)
                if confirm_yes "$(ui_text "Healthy modülü kaldırılsın mı?" "Remove the Healthy module?")" "h"; then
                    ui_run "$ZPRO_HEALTHY" remove
                fi
                ;;
        esac
    else
        ui_printf "  Durum : ${YELLOW}KURULU DEĞİL (İsteğe Bağlı)${NC}\n\n" "  Status : ${YELLOW}NOT INSTALLED (optional)${NC}\n\n"
        ui_line " [1] Healthy Modülünü Kur ve Aktif Et" " [1] Install and enable Healthy"
        ui_line " [0] Geri" " [0] Back"
        ui_printf "\n  Seçiminiz: " "\n  Your choice: "
        read -r hc
        [ "$hc" = "1" ] && ui_run "$ZPRO_HEALTHY" install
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
        _st="$(ui_text "${GREEN}AKTİF (PID ${_pid})${NC}" "${GREEN}ACTIVE (PID ${_pid})${NC}")"
    else
        _st="$(ui_text "${RED}DURDU${NC}" "${RED}STOPPED${NC}")"
    fi
    if pgrep -x lighttpd >/dev/null 2>&1; then
        _web="$(ui_text "${GREEN}Açık (http://${_ip}:8088)${NC}" "${GREEN}On (http://${_ip}:8088)${NC}")"
    else
        _web="$(ui_text "${YELLOW}Kapalı (Yalnızca Terminal)${NC}" "${YELLOW}Off (terminal only)${NC}")"
    fi
    _scope_lbl="$(ui_text "Tüm Ev Ağı" "Entire home network")"
    [ "${SCOPE_MODE:-global}" = "smart" ] && _scope_lbl="$(ui_text "Seçili Cihazlar (Smart)" "Selected devices (Smart)")"

    # Canlı Modem Yük & RAM & WAN özeti
    _load1="$(awk '{print $1}' /proc/loadavg 2>/dev/null || echo '0.00')"
    _mtot="$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mavail="$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo 2>/dev/null || awk '/MemFree/{print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 0)"
    _mused=$((_mtot - _mavail))
    _mpct=0; [ "$_mtot" -gt 0 ] && _mpct=$((_mused * 100 / _mtot))
    _wan_if="$(ip route show default 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev"){print $(i+1); exit}}')"
    _dns_lbl="$(ui_text "Modem Varsayılanı" "Router default")"
    if [ -f "${ZPRO_DIR}/config/dns_plugin.conf" ]; then
        . "${ZPRO_DIR}/config/dns_plugin.conf" 2>/dev/null || true
        [ "${DNS_ENABLED:-0}" = "1" ] && _dns_lbl="DoH (${DNS_PROVIDER})"
    fi
    _hlt_lbl="$(ui_text "${GRAY}Kurulu Değil${NC}" "${GRAY}Not installed${NC}")"
    if [ -f "${ZPRO_DIR}/config/healthy.conf" ]; then
        . "${ZPRO_DIR}/config/healthy.conf" 2>/dev/null || true
        [ "${HEALTHY_ENABLED:-0}" = "1" ] && _hlt_lbl="$(ui_text "${GREEN}Aktif (Watchdog)${NC}" "${GREEN}Active (Watchdog)${NC}")"
    fi
    _dpct="$(df -m /opt 2>/dev/null | awk 'NR==2{print $5}' | tr -d '%')"
    _duse="$(df -m /opt 2>/dev/null | awk 'NR==2{print $3}')"
    _dtot="$(df -m /opt 2>/dev/null | awk 'NR==2{print $2}')"

    printf "${CYAN}${BOLD}"
    echo "============================================================"
    ui_line "       KEENETIC ZAPRET PRO (ZPro) - KONTROL MERKEZİ" "       KEENETIC ZAPRET PRO (ZPro) - CONTROL CENTER"
    echo "============================================================"
    printf "${NC}"
    ui_printf "  Motor Durumu : %b  |  WAN: ${CYAN}%s${NC}\n" "  Engine       : %b  |  WAN: ${CYAN}%s${NC}\n" "$_st" "${_wan_if:-eth3}"
    ui_printf "  Modem Yükü   : ${YELLOW}CPU %s${NC} | RAM: ${CYAN}%s/%sMB (%%%s)${NC} | Disk: ${CYAN}%s/%sMB (%%%s)${NC}\n" "  Router load   : ${YELLOW}CPU %s${NC} | RAM: ${CYAN}%s/%sMB (%s%%)${NC} | Disk: ${CYAN}%s/%sMB (%s%%)${NC}\n" "$_load1" "$_mused" "$_mtot" "$_mpct" "${_duse:-0}" "${_dtot:-0}" "${_dpct:-0}"
    ui_printf "  DPI Profili  : ${YELLOW}%s${NC}\n" "  DPI profile  : ${YELLOW}%s${NC}\n" "$(pretty_profile "${DPI_PROFILE:-tt_fiber_ttl3}")"
    ui_printf "  Filtreleme   : ${CYAN}%s${NC} (%s)\n" "  Filtering    : ${CYAN}%s${NC} (%s)\n" "$(pretty_filter "${FILTER_MODE:-none}")" "$_scope_lbl"
    ui_printf "  Protokol/DNS : ${CYAN}%s${NC}  |  DNS: ${GREEN}%s${NC}\n" "  Protocol/DNS : ${CYAN}%s${NC}  |  DNS: ${GREEN}%s${NC}\n" "$(pretty_quic "${QUIC_MODE:-tcp_force}")" "$_dns_lbl"
    ui_printf "  Healthy/Web  : %b  |  %b  |  Saat: ${GRAY}%s${NC}\n" "  Healthy/Web  : %b  |  %b  |  Time: ${GRAY}%s${NC}\n" "$_hlt_lbl" "$_web" "$(date '+%H:%M:%S' 2>/dev/null || echo '-')"
    printf "${GRAY}------------------------------------------------------------${NC}\n"
    ui_printf "  ${BOLD}Yönetim & Yapılandırma${NC}\n" "  ${BOLD}Management and settings${NC}\n"
    ui_line "   [1] İSS & DPI Profilini Değiştir" "   [1] Change ISP and DPI profile"
    ui_line "   [2] Filtreleme, Kapsam ve QUIC Ayarları" "   [2] Filtering, scope and QUIC settings"
    ui_line "   [3] Listeye Domain veya Cihaz IP'si Ekle" "   [3] Add a domain or device IP to a list"
    ui_line "   [4] Eklentiler & Gizlilik DNS Merkezi (Cloudflare, AdGuard...)" "   [4] Add-ons and encrypted DNS (Cloudflare, AdGuard...)"
    ui_line "   [5] Healthy (Modem Sağlık & Donanım İstatistikleri)" "   [5] Healthy (Router health and hardware statistics)"
    echo ""
    ui_printf "  ${BOLD}Servis & Tanılama${NC}\n" "  ${BOLD}Service and diagnostics${NC}\n"
    ui_line "   [6] Servisi Yönet (Yeniden Başlat / Başlat / Durdur)" "   [6] Manage service (restart / start / stop)"
    ui_line "   [7] Bağlantı & 7'li Sağlık Testi Yap" "   [7] Test connectivity and run seven health checks"
    ui_line "   [8] Sistem Kayıtlarını (Log) Görüntüle" "   [8] View system logs"
    echo ""
    ui_printf "  ${BOLD}Sistem${NC}\n" "  ${BOLD}System${NC}\n"
    ui_line "   [9] GitHub Üzerinden Güncelle" "   [9] Update from GitHub"
    ui_line "   [10] Web Arayüzünü Aç / Kapat" "   [10] Enable / disable web panel"
    ui_line "   [11] Zapret Pro'yu Sistemden Kaldır" "   [11] Uninstall Zapret Pro"
    ui_line "   [L] Dil / Language (Türkçe)" "   [L] Dil / Language (English)"
    ui_line "   [0] Çıkış" "   [0] Exit"
    printf "${GRAY}------------------------------------------------------------${NC}\n"
    ui_printf "  Seçiminiz [0-11, L]: " "  Your choice [0-11, L]: "
}

while true; do
    show_menu
    read -r choice || break
    [ -z "$choice" ] && continue
    case "$choice" in
        l|L) menu_language ;;
        1) menu_isp ;;
        2) menu_filter ;;
        3) menu_lists ;;
        4) menu_plugins ;;
        5) menu_healthy ;;
        6)
            ui_printf "\n  [1] Yeniden Başlat   [2] Başlat   [3] Durdur   [0] İptal : " "\n  [1] Restart   [2] Start   [3] Stop   [0] Cancel : "
            read -r scmd
            case "$scmd" in
                1)
                    ui_printf "  ${CYAN}[INFO]${NC} Zapret servisi (nfqws2) yeniden başlatılıyor...\n" "  ${CYAN}[INFO]${NC} Restarting Zapret (nfqws2)...\n"
                    "$ZPRO_CORE" restart >/dev/null 2>&1
                    ui_printf "  ${GREEN}[OK]${NC} Zapret servisi yeniden başlatıldı.\n" "  ${GREEN}[OK]${NC} Zapret restarted.\n"
                    ;;
                2)
                    "$ZPRO_CORE" start >/dev/null 2>&1
                    ui_printf "  ${GREEN}[OK]${NC} Servis başlatıldı.\n" "  ${GREEN}[OK]${NC} Service started.\n"
                    ;;
                3)
                    if confirm_yes "$(ui_text "Zapret Pro servisi durdurulsun mı?" "Stop the Zapret Pro service?")" "h"; then
                        "$ZPRO_CORE" stop >/dev/null 2>&1
                        ui_printf "  ${YELLOW}[OK]${NC} Servis durduruldu.\n" "  ${YELLOW}[OK]${NC} Service stopped.\n"
                    fi
                    ;;
            esac
            pause_key
            ;;
        7) run_pretty_tests ;;
        8)
            echo ""
            ui_printf "${CYAN}${BOLD}--- Son Sistem Kayıtları ---${NC}\n" "${CYAN}${BOLD}--- Recent system logs ---${NC}\n"
            if [ -s "${ZPRO_DIR}/logs/zpro.log" ]; then
                ui_run tail -n 30 "${ZPRO_DIR}/logs/zpro.log"
            else
                ui_line "  Henüz log kaydı yok." "  No logs yet."
            fi
            pause_key
            ;;
        9)
            echo ""
            if confirm_yes "$(ui_text "GitHub üzerinden güncelleme kontrol edilip uygulansın mı?" "Check GitHub for updates and install them?")" "e"; then
                if ui_run "$ZPRO_CORE" update; then
                    ui_printf "\n  ${GREEN}[OK]${NC} Yeni menü yükleniyor...\n" "\n  ${GREEN}[OK]${NC} Loading the updated menu...\n"
                    sleep 1
                    exec /opt/bin/zpro
                else
                    ui_printf "\n  ${RED}[HATA]${NC} Güncelleme sırasında bir hata oluştu.\n" "\n  ${RED}[ERROR]${NC} Update failed.\n"
                fi
            else
                ui_printf "  ${YELLOW}[İPTAL]${NC} Güncelleme iptal edildi.\n" "  ${YELLOW}[CANCELLED]${NC} Update cancelled.\n"
            fi
            pause_key
            ;;
        10)
            echo ""
            if pgrep -x lighttpd >/dev/null 2>&1; then
                if confirm_yes "$(ui_text "Web Arayüzü kapatılsın mı?" "Disable the web panel?")" "e"; then
                    /opt/etc/init.d/S80lighttpd stop >/dev/null 2>&1 || true
                    ui_printf "  ${YELLOW}[OK]${NC} Web Arayüzü kapatıldı (yalnızca terminal aktif).\n" "  ${YELLOW}[OK]${NC} Web panel disabled (terminal only).\n"
                fi
            else
                if confirm_yes "$(ui_text "Web Arayüzü başlatılsın mı?" "Start the web panel?")" "e"; then
                    /opt/etc/init.d/S80lighttpd start >/dev/null 2>&1 || true
                    ui_printf "  ${GREEN}[OK]${NC} Web Arayüzü başlatıldı.\n" "  ${GREEN}[OK]${NC} Web panel started.\n"
                fi
            fi
            pause_key
            ;;
        11)
            echo ""
            if confirm_yes "$(ui_text "UYARI: Zapret Pro sistemden tamamen kaldırılsın mı?" "WARNING: Remove Zapret Pro completely?")" "h"; then
                "$ZPRO_CORE" stop >/dev/null 2>&1
                /opt/etc/init.d/S80lighttpd stop >/dev/null 2>&1 || true
                rm -f /opt/etc/init.d/S80lighttpd /opt/etc/init.d/S90zapret-pro /opt/etc/ndm/netfilter.d/000-zpro.sh /opt/bin/zpro /opt/bin/zapret-pro
                rm -rf "$ZPRO_DIR"
                ui_printf "  ${GREEN}[OK]${NC} Zapret Pro sistemden tamamen kaldırıldı.\n" "  ${GREEN}[OK]${NC} Zapret Pro removed.\n"
                exit 0
            else
                ui_printf "  ${YELLOW}[İPTAL]${NC} Kaldırma işlemi iptal edildi.\n" "  ${YELLOW}[CANCELLED]${NC} Removal cancelled.\n"
                pause_key
            fi
            ;;
        0) exit 0 ;;
        *) ui_printf "\n  ${RED}[HATA]${NC} Geçersiz seçim!\n" "\n  ${RED}[ERROR]${NC} Invalid selection.\n"; pause_key ;;
    esac
done
