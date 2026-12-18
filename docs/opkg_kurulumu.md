# Keenetic Modemde OPKG (Entware) Kurulum Rehberi

**Türkçe** · [English](opkg_setup.en.md) · [ZPro kurulumuna dön](../README.md#kurulum)

Keenetic Zapret Pro (ZPro) ve diğer Entware paketlerinin çalışabilmesi için modeminizde `/opt` (OPKG) ortamının aktif olması gerekir.

## 1. Depolama Seçimi (Dahili Bellek vs USB)
- **Dahili Depolama (~100 MB+ boş alanı olan güncel Keenetic modelleri):** Sadece ZPro + `https-dns-proxy` için dahili bellek genellikle yeterlidir.
- **Eski veya düşük bellekli modeller:** En az 1–2 GB boş alanı olan, **ext4** biçimlendirilmiş bir USB bellek takmanız önerilir.

## 2. Keenetic Arayüzünden OPKG Bileşenini Açma
1. Tarayıcıdan modem arayüzüne girin (`http://192.168.1.1`).
2. **Yönetim → Sistem Ayarları → Bileşen Seçenekleri** bölümüne tıklayın.
3. Listeden **OPKG desteği** (ve varsa **OpenWrt / Entware** paket yöneticisi) kutucuğunu işaretleyip **Kaydet** butonuna basın.
4. Modem bileşeni indirip kendini yeniden başlatacaktır (1–2 dakika sürer).

## 3. Entware Ortamını Başlatma
1. Modem açıldıktan sonra **Yönetim → OPKG** sayfasına girin.
2. **Sürücü / Depolama** olarak dahili belleği veya taktığınız USB diski seçin ve **Entware** kurulumunu başlatın.
3. Kurulum bittiğinde **Sistem Günlüğü**nde `Entware kurulumu tamamlandı` mesajını göreceksiniz.

## 4. SSH Erişimini Doğrulama
1. **Yönetim → Kullanıcılar ve Erişim** sayfasından `admin` kullanıcısına tıklayın.
2. **SSH** erişiminin açık olduğundan emin olun (varsayılan port: `22`).
3. PuTTY ile `192.168.1.1` Port `22` üzerinden `admin` ile giriş yapıp `exec sh` yazdığınızda `#` satırına düşüyorsanız OPKG/Entware tamamen hazırdır.

## 5. Sorunsuz Çalışma İçin Modem Ayarları Kontrol Listesi
- **USB Formatı:** USB bellek kullanıyorsanız mutlaka **ext4** biçiminde formatlayın (FAT32/NTFS üzerinde Linux dosya izinleri çalışmaz).
- **Dahili DNS Filtrelerini Kapatın:** Keenetic **İnternet Güvenliği** altındaki **SafeDNS, SkyDNS, Yandex.DNS** gibi dahili filtreleri kapalı konuma getirin; şifreli DNS olarak yalnızca Keenetic **DoH/DoT** veya **ZPro → Eklentiler & DNS** kullanın.
- **IPv6:** İSS'nizden aktif IPv6 almıyorsanız ZPro içinde **IPv6 Desteği** kapalı kalsın.
- **OPKG Otomatik Başlatma:** **Yönetim → OPKG** sayfasında başlangıç betiğinin (`/opt/etc/init.d/rc.unslung`) etkin olduğundan emin olun; böylece modem elektrik kesintisinden sonra yeniden açıldığında ZPro otomatik başlar.
