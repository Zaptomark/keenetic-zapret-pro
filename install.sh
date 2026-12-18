#!/bin/sh
# ==============================================================================
# Keenetic Zapret Pro (ZPro) - Tek Komutla Kurulum Betiği
# Türk Telekom 1000 Mbps Fiber & Yayın Stabilitesi İçin Optimize Edilmiştir
# ==============================================================================

set -u

# GitHub depo veya yerel sunucu bilgisi
ZPRO_REPO="${ZPRO_REPO:-Zaptomark/keenetic-zapret-pro}"
ZPRO_BRANCH="${ZPRO_BRANCH:-main}"
RAW_BASE="${ZPRO_BASE_URL:-https://raw.githubusercontent.com/${ZPRO_REPO}/${ZPRO_BRANCH}}"

INSTALL_DIR="/opt/zapret-pro"
ZAPRET_DIR="/opt/zapret2"
WEB_PORT="${ZPRO_WEB_PORT:-8088}"

# Renkler
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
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
choose_language() {
    case "${ZPRO_LANG:-}" in
        tr|en) ui_lang=$ZPRO_LANG; return ;;
    esac
    if [ -r "$INSTALL_DIR/config/language" ]; then
        read -r saved_lang < "$INSTALL_DIR/config/language" || saved_lang=tr
        [ "$saved_lang" = en ] && ui_lang=en
    fi
    ( : </dev/tty ) 2>/dev/null || return 0
    while :; do
        printf '\n  Dil / Language\n  [1] Türkçe    [2] English\n'
        ui_printf '  Seçiminiz / Your choice [1-2] (Enter=1): ' '  Your choice / Seçiminiz [1-2] (Enter=2): '
        read -r language_answer </dev/tty || return 0
        case "$language_answer" in
            1|tr|TR) ui_lang=tr; break ;;
            2|en|EN) ui_lang=en; break ;;
            '') break ;;
            *) printf '  1 veya 2 / Enter 1 or 2\n' ;;
        esac
    done
}

log_info()  { printf "${CYAN}[INFO]${NC} %s\n" "$(ui_text "$1" "$2")"; }
log_ok()    { printf "${GREEN}[OK]${NC}   %s\n" "$(ui_text "$1" "$2")"; }
log_warn()  { printf "${YELLOW}[$(ui_text UYARI WARN)]${NC} %s\n" "$(ui_text "$1" "$2")"; }
log_err()   { printf "${RED}[$(ui_text HATA ERROR)]${NC} %s\n" "$(ui_text "$1" "$2")"; }

banner() {
    clear 2>/dev/null || true
    printf "${CYAN}${BOLD}"
    echo "============================================================"
    ui_line "   KEENETIC ZAPRET PRO (ZPro) - KURULUM SIHIRBAZI" "   KEENETIC ZAPRET PRO (ZPro) - SETUP WIZARD"
    ui_line "   Keenetic Router Akıllı DPI Yönetim Sistemi" "   DPI management for Keenetic routers"
    echo "============================================================"
    printf "${NC}\n"
}

check_entware() {
    if [ ! -d "/opt" ] || ! command -v opkg >/dev/null 2>&1; then
        log_err "Entware / OPKG bulunamadı! Lütfen önce Keenetic arayüzünden OPKG/Entware kurun." "Entware / OPKG not found. Install Entware in the Keenetic settings first."
        exit 1
    fi
    log_ok "Entware/OPKG doğrulandı." "Entware/OPKG detected."
}

install_packages() {
    log_info "OPKG paket listesi güncelleniyor ve gerekli paketler kuruluyor..." "Updating the OPKG package list and installing dependencies..."
    opkg update >/dev/null 2>&1 || log_warn "opkg update uyarı verdi, devam ediliyor..." "opkg update returned a warning. Continuing..."
    
    PKGS="curl wget-ssl ipset iptables kmod_ndms xtables-addons_legacy lighttpd lighttpd-mod-cgi ca-bundle grep gzip coreutils-sort"
    for pkg in $PKGS; do
        if ! opkg list-installed | grep -q "^${pkg} "; then
            log_info "Kuruluyor: $pkg" "Installing: $pkg"
            opkg install "$pkg" >/dev/null 2>&1 || log_warn "$pkg kurulamadı (zaten yerleşik olabilir)." "$pkg could not be installed (it may already be built in)."
        fi
    done
    log_ok "Gerekli sistem paketleri hazır." "Required packages are ready."
}

cleanup_old_kzm() {
    # Eski KZM2 servisleri veya lighttpd çakışmalarını temizle
    if pgrep lighttpd >/dev/null 2>&1; then
        log_info "Mevcut lighttpd durduruluyor..." "Stopping the running lighttpd service..."
        /opt/etc/init.d/S80lighttpd stop >/dev/null 2>&1 || killall lighttpd 2>/dev/null || true
    fi
    if [ -f /opt/etc/init.d/S90-zapret2 ] || [ -f /opt/etc/init.d/S90zapret2 ]; then
        log_info "Eski zapret2 servisi durduruluyor..." "Stopping the previous zapret2 service..."
        /opt/etc/init.d/S90-zapret2 stop >/dev/null 2>&1 || true
        /opt/etc/init.d/S90zapret2 stop >/dev/null 2>&1 || true
    fi
}

install_zapret2_core() {
    if [ -x "${ZAPRET_DIR}/nfq2/nfqws2" ]; then
        log_ok "Zapret2 çekirdeği zaten kurulu (${ZAPRET_DIR})." "Zapret2 is already installed (${ZAPRET_DIR})."
        return 0
    fi

    log_info "GitHub'dan en güncel bol-van/zapret2 sürümü alınıyor..." "Fetching the latest bol-van/zapret2 release from GitHub..."
    mkdir -p /opt/tmp
    ZAP_JSON="$(curl -sL "https://api.github.com/repos/bol-van/zapret2/releases/latest")"
    ZAP_URL="$(printf '%s\n' "$ZAP_JSON" | grep '"browser_download_url".*tar\.gz"' | grep -v 'openwrt-embedded\|mipsel\|mips\|aarch64\|armv7\|x86_64\|lexra\|openwrt' | head -n1 | sed 's/.*"browser_download_url": *"\([^"]*\)".*/\1/')"
    [ -z "$ZAP_URL" ] && ZAP_URL="$(printf '%s\n' "$ZAP_JSON" | grep '"browser_download_url".*tar\.gz"' | grep -v 'openwrt-embedded' | head -n1 | sed 's/.*"browser_download_url": *"\([^"]*\)".*/\1/')"
    ZAP_VER="$(printf '%s\n' "$ZAP_JSON" | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n1)"

    if [ -z "$ZAP_URL" ]; then
        log_err "Zapret2 indirme bağlantısı alınamadı. İnternet/GitHub erişiminizi kontrol edin." "Cannot get the Zapret2 download URL. Check your internet connection and GitHub access."
        exit 1
    fi

    log_info "İndiriliyor: zapret2 (${ZAP_VER})..." "Downloading: zapret2 (${ZAP_VER})..."
    curl -sL -o /opt/tmp/zapret2.tar.gz "$ZAP_URL" || { log_err "Zapret2 indirilemedi!" "Could not download Zapret2."; exit 1; }
    
    rm -rf "$ZAPRET_DIR"
    tar -xzf /opt/tmp/zapret2.tar.gz -C /opt/tmp || { log_err "Arşiv açılamadı!" "Could not extract the archive."; exit 1; }
    EXT_DIR="$(tar -tzf /opt/tmp/zapret2.tar.gz | head -1 | cut -f1 -d"/")"
    mv "/opt/tmp/${EXT_DIR}" "$ZAPRET_DIR" || { log_err "Dizin taşınamadı!" "Could not move the directory."; exit 1; }
    echo "${ZAP_VER:-unknown}" > "${ZAPRET_DIR}/version"
    rm -f /opt/tmp/zapret2.tar.gz

    log_info "Zapret2 ikili dosyası ve temel yapılandırma hazırlanıyor..." "Preparing the Zapret2 binary and base configuration..."
    (
        cd "$ZAPRET_DIR" || exit 1
        chmod +x ./install_bin.sh ./install_easy.sh 2>/dev/null || true
        sh ./install_bin.sh >/tmp/zpro_install_easy.log 2>&1 || true
        if [ ! -x "${ZAPRET_DIR}/nfq2/nfqws2" ]; then
            printf "y\n1\nn\n1\ny\nn\n\n\n" | sh ./install_easy.sh >>/tmp/zpro_install_easy.log 2>&1 || true
        fi
    )

    if [ ! -x "${ZAPRET_DIR}/nfq2/nfqws2" ]; then
        log_err "nfqws2 ikili dosyası oluşturulamadı! Log:" "Could not build the nfqws2 binary. Log:"
        tail -n 20 /tmp/zpro_install_easy.log 2>/dev/null || true
        exit 1
    fi
    log_ok "Zapret2 çekirdeği başarıyla kuruldu." "Zapret2 installed."
}

download_file() {
    _rel="$1"
    _dest="$2"
    mkdir -p "$(dirname "$_dest")"
    if curl -fsSL "${RAW_BASE}/${_rel}" -o "$_dest"; then
        chmod +x "$_dest" 2>/dev/null || true
        return 0
    else
        log_err "İndirilemedi: ${RAW_BASE}/${_rel}" "Download failed: ${RAW_BASE}/${_rel}"
        return 1
    fi
}

install_zpro_files() {
    log_info "Keenetic Zapret Pro dosyaları indiriliyor (${ZPRO_REPO})..." "Downloading Keenetic Zapret Pro files (${ZPRO_REPO})..."
    mkdir -p "${INSTALL_DIR}/scripts" "${INSTALL_DIR}/lists" "${INSTALL_DIR}/web/cgi-bin" "${INSTALL_DIR}/config" "${INSTALL_DIR}/logs"

    # Eğer yerel bir dizinden kuruluyorsa (test/geliştirme için) veya GitHub'dan
    if [ -n "${ZPRO_LOCAL_DIR:-}" ] && [ -d "${ZPRO_LOCAL_DIR}" ]; then
        cp -rf "${ZPRO_LOCAL_DIR}/scripts/"* "${INSTALL_DIR}/scripts/"
        cp -rf "${ZPRO_LOCAL_DIR}/lists/"* "${INSTALL_DIR}/lists/"
        cp -rf "${ZPRO_LOCAL_DIR}/web/"* "${INSTALL_DIR}/web/"
    else
        download_file "scripts/zpro-core.sh" "${INSTALL_DIR}/scripts/zpro-core.sh" || exit 1
        download_file "scripts/zpro-cli.sh" "${INSTALL_DIR}/scripts/zpro-cli.sh" || exit 1
        download_file "scripts/zpro-plugins.sh" "${INSTALL_DIR}/scripts/zpro-plugins.sh" || exit 1
        download_file "scripts/zpro-healthy.sh" "${INSTALL_DIR}/scripts/zpro-healthy.sh" || exit 1
        download_file "scripts/000-zpro.sh" "${INSTALL_DIR}/scripts/000-zpro.sh" || exit 1
        download_file "lists/streaming-cdn.txt" "${INSTALL_DIR}/lists/streaming-cdn.txt" || exit 1
        download_file "lists/exclude-default.txt" "${INSTALL_DIR}/lists/exclude-default.txt" || exit 1
        download_file "web/index.html" "${INSTALL_DIR}/web/index.html" || exit 1
        download_file "web/style.css" "${INSTALL_DIR}/web/style.css" || exit 1
        download_file "web/app.js" "${INSTALL_DIR}/web/app.js" || exit 1
        download_file "web/cgi-bin/api.cgi" "${INSTALL_DIR}/web/cgi-bin/api.cgi" || exit 1
    fi

    chmod +x "${INSTALL_DIR}/scripts/"*.sh "${INSTALL_DIR}/web/cgi-bin/api.cgi"
    chmod -R a+rX "${ZAPRET_DIR}/lua" "${ZAPRET_DIR}/ipset" "${INSTALL_DIR}/lists" 2>/dev/null || true
    ln -sf "${INSTALL_DIR}/scripts/zpro-cli.sh" /opt/bin/zpro
    ln -sf "${INSTALL_DIR}/scripts/zpro-cli.sh" /opt/bin/zapret-pro

    # Repo bilgisini kaydet (Web UI üzerinden tek tıkla güncelleme için)
    cat > "${INSTALL_DIR}/config/repo.conf" <<EOF
ZPRO_REPO="${ZPRO_REPO}"
ZPRO_BRANCH="${ZPRO_BRANCH}"
WEB_PORT="${WEB_PORT}"
EOF

    log_ok "ZPro dosyaları ve 'zpro' CLI komutu kuruldu." "ZPro files and the 'zpro' command are installed."
}

setup_lighttpd() {
    log_info "Modern Web Arayüzü (lighttpd :${WEB_PORT}) yapılandırılıyor..." "Setting up the web panel (lighttpd :${WEB_PORT})..."
    mkdir -p /opt/etc/lighttpd /opt/var/log/lighttpd /opt/var/run

    cat > /opt/etc/lighttpd/lighttpd.conf <<EOF
server.document-root        = "${INSTALL_DIR}/web"
server.port                 = ${WEB_PORT}
server.bind                 = "0.0.0.0"
server.pid-file             = "/opt/var/run/lighttpd.pid"
server.errorlog             = "/opt/var/log/lighttpd/error.log"

server.modules = (
    "mod_cgi",
    "mod_setenv"
)

index-file.names            = ( "index.html" )
cgi.assign                  = ( ".cgi" => "/bin/sh" )

mimetype.assign = (
    ".html" => "text/html; charset=utf-8",
    ".css"  => "text/css; charset=utf-8",
    ".js"   => "application/javascript; charset=utf-8",
    ".json" => "application/json; charset=utf-8",
    ".svg"  => "image/svg+xml",
    ".png"  => "image/png"
)
EOF

    cat > /opt/etc/init.d/S80lighttpd <<'EOF'
#!/bin/sh
PATH=/opt/sbin:/opt/bin:/usr/sbin:/usr/bin:/sbin:/bin
DESC="lighttpd web server for Zapret Pro"
NAME=lighttpd
DAEMON=/opt/sbin/lighttpd
DAEMON_OPTS="-f /opt/etc/lighttpd/lighttpd.conf"

case "$1" in
    start)
        if pgrep -f "$DAEMON" >/dev/null 2>&1; then
            echo "$NAME zaten çalışıyor."
            exit 0
        fi
        $DAEMON $DAEMON_OPTS
        ;;
    stop)
        killall $NAME 2>/dev/null || true
        rm -f /opt/var/run/lighttpd.pid
        ;;
    restart)
        $0 stop
        sleep 1
        $0 start
        ;;
    *)
        echo "Kullanım: $0 {start|stop|restart}"
        exit 1
        ;;
esac
EOF
    chmod +x /opt/etc/init.d/S80lighttpd
    /opt/etc/init.d/S80lighttpd restart >/dev/null 2>&1
    log_ok "Web Arayüzü başlatıldı." "Web panel started."
}

setup_hooks_and_start() {
    log_info "Keenetic Netfilter kancası ve başlangıç servisi kuruluyor..." "Installing the Keenetic Netfilter hook and startup service..."
    mkdir -p /opt/etc/ndm/netfilter.d /opt/etc/init.d
    cp -f "${INSTALL_DIR}/scripts/000-zpro.sh" /opt/etc/ndm/netfilter.d/000-zpro.sh
    chmod +x /opt/etc/ndm/netfilter.d/000-zpro.sh

    cat > /opt/etc/init.d/S90zapret-pro <<EOF
#!/bin/sh
PATH=/opt/sbin:/opt/bin:/usr/sbin:/usr/bin:/sbin:/bin
case "\$1" in
    start)
        sh ${INSTALL_DIR}/scripts/zpro-core.sh start
        ;;
    stop)
        sh ${INSTALL_DIR}/scripts/zpro-core.sh stop
        ;;
    restart)
        sh ${INSTALL_DIR}/scripts/zpro-core.sh restart
        ;;
    status)
        sh ${INSTALL_DIR}/scripts/zpro-core.sh status
        ;;
    *)
        echo "Kullanım: \$0 {start|stop|restart|status}"
        exit 1
        ;;
esac
EOF
    chmod +x /opt/etc/init.d/S90zapret-pro

    # Kullanıcı İSS ve Filtreleme seçimi (PuTTY etkileşimli menü)
    SEL_PROFILE="tt_fiber_ttl3"
    SEL_FILTER="none"
    if ( : </dev/tty ) 2>/dev/null; then
        ui_printf "\n${CYAN}${BOLD}İnternet Servis Sağlayıcınızı Seçin:${NC}\n" "\n${CYAN}${BOLD}Select your internet provider:${NC}\n"
        ui_line "  [1] Türk Telekom (Varsayılan - Dengeli TTL3 + Multisplit)" "  [1] Türk Telekom (Default - Balanced TTL3 + Multisplit)"
        echo "  [2] Turkcell Superonline Fiber (Hostcase + TTL6)"
        echo "  [3] TurkNet GigaFiber / VDSL (Multisplit)"
        echo "  [4] Kablonet / Türksat (Multidisorder)"
        echo "  [5] Vodafone Net (UnixEOL + TTL4)"
        ui_printf "Seçiminiz [1-5] (Enter=1): " "Your choice [1-5] (Enter=1): "
        read -r isp_ans </dev/tty || isp_ans="1"
        case "$isp_ans" in
            2) SEL_PROFILE="superonline_fiber" ;;
            3) SEL_PROFILE="turknet_gigafiber" ;;
            4) SEL_PROFILE="kablonet" ;;
            5) SEL_PROFILE="vodafone" ;;
            *) SEL_PROFILE="tt_fiber_ttl3" ;;
        esac

        ui_printf "\n${CYAN}${BOLD}Filtreleme Modu Seçin:${NC}\n" "\n${CYAN}${BOLD}Select filtering mode:${NC}\n"
        ui_line "  [1] Global — Tüm sitelerde otomatik çalışır (Varsayılan)" "  [1] Global — Apply to all sites (default)"
        ui_line "  [2] Autohostlist — Engelli siteleri otomatik öğrenir" "  [2] Autohostlist — Automatically learn blocked sites"
        ui_line "  [3] Hostlist — Sadece kullanıcı listesindeki siteler" "  [3] Hostlist — Only sites on the user list"
        ui_printf "Seçiminiz [1-3] (Enter=1): " "Your choice [1-3] (Enter=1): "
        read -r flt_ans </dev/tty || flt_ans="1"
        case "$flt_ans" in
            2) SEL_FILTER="autohostlist" ;;
            3) SEL_FILTER="hostlist" ;;
            *) SEL_FILTER="none" ;;
        esac
        ui_printf "\n${CYAN}${BOLD}Modern Web Arayüzü (Port ${WEB_PORT}) kurulsun mu?${NC}\n" "\n${CYAN}${BOLD}Install the web panel (port ${WEB_PORT})?${NC}\n"
        ui_printf "Seçiminiz [E/h] (Enter=Evet): " "Your choice [Y/n] (Enter=Yes): "
        read -r web_ans </dev/tty || web_ans="e"
        case "$web_ans" in
            h|H|n|N) SEL_WEB="0" ;;
            *)       SEL_WEB="1" ;;
        esac
    else
        SEL_WEB="1"
    fi

    if [ "$SEL_WEB" = "1" ]; then
        setup_lighttpd
    else
        log_info "Web Arayüzü atlandı (yalnızca 'zpro' terminal menüsü aktif)." "Skipped the web panel. Use the 'zpro' terminal menu."
    fi

    # Varsayılan ayarları yaz ve seçilen İSS profiliyle başlat
    if ! printf '%s\n' "$ui_lang" > "$INSTALL_DIR/config/language"; then
        log_warn "Dil tercihi kaydedilemedi." "Could not save the language preference."
    fi
    sh "${INSTALL_DIR}/scripts/zpro-core.sh" init-defaults
    sed -i "s/^DPI_PROFILE=.*/DPI_PROFILE=\"${SEL_PROFILE}\"/" "${INSTALL_DIR}/config/zpro.conf" 2>/dev/null || true
    sed -i "s/^FILTER_MODE=.*/FILTER_MODE=\"${SEL_FILTER}\"/" "${INSTALL_DIR}/config/zpro.conf" 2>/dev/null || true
    sh "${INSTALL_DIR}/scripts/zpro-core.sh" restart
}

main() {
    choose_language
    banner
    check_entware
    install_packages
    cleanup_old_kzm
    install_zapret2_core
    install_zpro_files
    setup_hooks_and_start

    ROUTER_IP="$(ip -4 addr show br0 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1 | head -n1)"
    [ -z "$ROUTER_IP" ] && ROUTER_IP="192.168.1.1"

    printf "\n${GREEN}${BOLD}============================================================${NC}\n"
    ui_printf "${GREEN}${BOLD}  KURULUM TAMAMLANDI!${NC}\n" "${GREEN}${BOLD}  INSTALLATION COMPLETE!${NC}\n"
    if [ "${SEL_WEB:-1}" = "1" ]; then
        ui_printf "  Web Arayüzü : ${CYAN}http://${ROUTER_IP}:${WEB_PORT}${NC}\n" "  Web panel   : ${CYAN}http://${ROUTER_IP}:${WEB_PORT}${NC}\n"
    else
        ui_printf "  Web Arayüzü : ${YELLOW}Devre dışı (zpro içinden açılabilir)${NC}\n" "  Web panel   : ${YELLOW}Disabled (can be enabled from zpro)${NC}\n"
    fi
    ui_printf "  Terminal Menü: ${YELLOW}zpro${NC}\n" "  Terminal menu: ${YELLOW}zpro${NC}\n"
    ui_printf "  Aktif Profil : ${GREEN}${SEL_PROFILE}${NC}\n" "  Active profile : ${GREEN}${SEL_PROFILE}${NC}\n"
    ui_printf "  Filtre Modu  : ${GREEN}${SEL_FILTER}${NC}\n" "  Filter mode  : ${GREEN}${SEL_FILTER}${NC}\n"
    ui_printf "  Protokol     : ${GREEN}TCP Öncelikli (HTTP/2 Optimize)${NC}\n" "  Protocol     : ${GREEN}Prefer TCP (optimized for HTTP/2)${NC}\n"
    printf "${GREEN}${BOLD}============================================================${NC}\n\n"
}

main "$@"
