#!/bin/sh
# Keenetic NDM Netfilter Kancası
# Firewall veya WAN arayüzü her yenilendiğinde ZPro iptables kurallarını korur

[ "$type" = "ip6tables" ] && exit 0
[ "$table" = "mangle" ] || [ "$table" = "filter" ] || [ "$table" = "nat" ] || exit 0

ZPRO_CORE="/opt/zapret-pro/scripts/zpro-core.sh"
ZPRO_PLUGINS="/opt/zapret-pro/scripts/zpro-plugins.sh"
if [ -x "$ZPRO_CORE" ]; then
    "$ZPRO_CORE" apply-firewall >/dev/null 2>&1 &
fi
if [ -x "$ZPRO_PLUGINS" ]; then
    "$ZPRO_PLUGINS" apply-firewall >/dev/null 2>&1 &
fi
exit 0
