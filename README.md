# Keenetic Zapret Pro (ZPro)

![Platform](https://img.shields.io/badge/Platform-Keenetic%20OS-1f6feb?style=for-the-badge)
![Entware](https://img.shields.io/badge/Environment-Entware%20%2F%20OPKG-orange?style=for-the-badge)
![Engine](https://img.shields.io/badge/Engine-Zapret2%20(nfqws2)-10b981?style=for-the-badge)
![Interface](https://img.shields.io/badge/UI-Web%20Panel%20%2B%20CLI-06b6d4?style=for-the-badge)

Keenetic router/modemler için **Zapret2 (`nfqws2`)** tabanlı; düşük işlemci yüküyle çalışan, **Koyu / Açık Web Arayüzü**, **Gizlilik DNS Merkezi**, **Healthy Donanım İzleme Modülü** ve tam yetkili **PuTTY Terminal Menüsü (`zpro`)** sunan modern ağ yönetim aracı.

---

## Görsel Tur

### 1. Web Arayüzü — Optimizasyon, İSS Profilleri & Tema Paletleri
<img src="docs/images/webui.jpg" width="840" alt="Web Arayüzü Optimizasyon">

### 2. Healthy — Modem Sağlığı, Donanım İstatistikleri & Watchdog
<img src="docs/images/healthy.jpg" width="840" alt="Healthy Modülü">

### 3. Bağlantı & 7'li Sistem Check-Up (DoH Destekli)
<img src="docs/images/checkup.jpg" width="840" alt="Bağlantı ve Sağlık Testi">

### 4. PuTTY Terminal Menüsü (`zpro`)
<img src="docs/images/cli.png" width="620" alt="PuTTY zpro Menüsü">

---

## Öne Çıkan Özellikler

| Modül / Özellik | Açıklama |
| :--- | :--- |
| **Çoklu İSS Profilleri** | Türk Telekom, Turkcell Superonline, TurkNet, Kablonet ve Vodafone için optimize edilmiş hazır profiller |
| **Otomatik Blockcheck & İSS Optimizasyonu** | Tek domain veya çoklu platform testi ile hattınız için en hızlı çalışan `nfqws2` parametresini otomatik bulur |
| **Eklentiler & Gizlilik DNS (DoH)** | Modem arayüzüne girmeden tek tıkla **Cloudflare (`1.1.1.1`)**, **AdGuard**, **Quad9**, **Mullvad**, **Cloudflare Aile** veya **Özel DoH** kurulumu (`https-dns-proxy`) |
| **Healthy (İsteğe Bağlı)** | Canlı halka göstergeler, 2sn'de bir akan WAN hızı / CPU grafikleri, Conntrack, Anlık Ping ve otomatik **Watchdog** koruması |
| **Esnek Filtreleme & Smart Mod** | **Global**, **Autohostlist**, **Hostlist** ve yalnızca seçili LAN cihazlarına uygulanan **Smart Mod** (isteğe bağlı LAN tarayıcı ile) |
| **Güvenli Atomik Güncelleme** | İndirilen dosyalar önce `sh -n` sözdizimi doğrulamasından geçer; hatalı özel parametre durumunda otomatik güvenli profile döner |
| **Kişiselleştirilebilir Arayüz** | **Koyu / Beyaz (Açık)** tema geçişi ve 5 farklı 2 tonlu vurgu renk paleti |
| **Çift Yönetim (Web UI İsteğe Bağlı)** | İster tarayıcıdan (`:8088`), ister kurulumda Web UI'yı kapatıp tamamen PuTTY (`zpro`) üzerinden yönetim |

---

## Sıfırdan Kurulum Rehberi (Adım Adım)

> **Not:** Daha önce başka bir Zapret/KZM betiği kurduysanız, iptables ve servis çakışması olmaması için önce eski kurulumu kaldırın.

### Adım 1: Keenetic Modemde OPKG (Entware) Kurulumu
Detaylı anlatım için **[Adım Adım OPKG Kurulum Rehberi](docs/opkg_kurulumu.md)** sayfasını inceleyebilirsiniz:
1. Modem arayüzünde (`http://192.168.1.1`) **Yönetim → Sistem Ayarları → Bileşen Seçenekleri** altından **OPKG desteği**ni aktif edin.
2. **Yönetim → OPKG** sayfasından dahili bellek veya USB diski seçerek **Entware** kurulumunu tamamlayın.
3. **Kullanıcılar ve Erişim** kısmından `admin` için **SSH (Port 22)** erişiminin açık olduğundan emin olun.

### Adım 2: PuTTY ile Bağlanıp Tek Komutla Kurma
1. **PuTTY** ile `192.168.1.1` (Port `22`) adresine **`admin`** kullanıcı adı ve modem şifrenizle bağlanın.
2. `(config)>` ekranında Entware kabuğuna geçin:
   ```text
   exec sh
   ```
3. Tek komutla kurulumu başlatın:
   ```sh
   curl -sL https://raw.githubusercontent.com/Zaptomark/keenetic-zapret-pro/main/install.sh | sh
   ```
4. Sihirbazda **İSS**, **Filtreleme Modu** ve **Web Arayüzü (`E/h`)** tercihlerinizi seçin.

### Adım 3: Şifreli DNS (DoH) ve Modem Çakışma Kontrolü
Kurulum sonrası sistemin **%100 sorunsuz** çalışması için şu 3 ayarı mutlaka doğrulayın:
- **Şifreli DNS (Zorunlu):** ZPro Web Panelindeki **Eklentiler & DNS** sekmesinden (veya `zpro` → `[4]`) tek tıkla **Cloudflare (`1.1.1.1`)** / **AdGuard** / **Quad9** kurun *(veya Keenetic **Ağ Kuralları → DNS** altından DoH/DoT ekleyip İSS DNS'ini kapatın)*.
- **Dahili Filtreleri Kapatın:** Keenetic arayüzündeki **SafeDNS, SkyDNS, Yandex.DNS** gibi dahili DNS filtreleri açıksa kapatın (ZPro DNS eklentisiyle çakışmaması için).
- **USB Bellek Kullanıyorsanız:** Diskin **ext4** formatında olduğundan emin olun (FAT32/NTFS üzerinde OPKG izinleri çalışmaz). Dahili depolama kullanıyorsanız ek işleme gerek yoktur.

---

## Kullanım, Güncelleme ve Kaldırma

- **Web Arayüzü:** Tarayıcıdan **`http://192.168.1.1:8088`** adresine girin. Sağ üstteki **Güncelle** butonuyla önbelleksiz güncelleyebilirsiniz.
- **PuTTY Terminal Menüsü:** `exec sh` sonrası **`zpro`** yazarak tüm profilleri, Eklentiler & DNS merkezini, Healthy modülünü, Otomatik Blockcheck'i ve güncellemeyi (`[9]`) yönetebilirsiniz.
- **Kaldırma:** PuTTY'de `zpro` → `[11]` seçeneğiyle ZPro sistemden tamamen kaldırılabilir.

---

## Destekleyici Keenetic & Teknik Kaynaklar
- [Adım Adım OPKG (Entware) Kurulum Rehberi (Türkçe)](docs/opkg_kurulumu.md)
- [Keenetic Resmi Destek — OPKG / Entware Kurulumu](https://help.keenetic.com/hc/tr/articles/360021214160-Entware)
- [Keenetic Resmi Destek — DNS-over-HTTPS (DoH) ve DNS-over-TLS (DoT)](https://help.keenetic.com/hc/tr/articles/360007687159-DNS-over-HTTPS-ve-DNS-over-TLS)
- [Zapret2 Resmi Çekirdek Deposu (bol-van/zapret2)](https://github.com/bol-van/zapret2)

---

## Güvenlik ve Yasal Kullanım Bildirimi

- **Yalnızca Yerel Ağ (LAN) Kullanımı:** Web Arayüzü (`:8088`) ev/ofis içi güvenilir yerel ağda yönetici işlemleri yapmak üzere tasarlanmıştır. Güvenliğiniz için Keenetic güvenlik duvarından `8088` portuna dış ağdan (WAN / Port Yönlendirme) kesinlikle erişim açmayın ve misafir ağlarından erişimi kısıtlayın.
- **Gizlilik:** Tüm yapılandırma dosyaları, cihaz listeleri ve loglar yalnızca kendi modeminizin `/opt/zapret-pro` dizininde saklanır; dış sunuculara herhangi bir telemetri veya kişisel veri gönderilmez.
- **Yasal Sorumluluk:** Bu yazılım; yerel ağ tanılama, şifreli DNS gizliliği ve yetkili Keenetic router yönetimi amacıyla açık kaynak olarak sunulmuştur. Kullanıcılar, aracı yalnızca kendi sahip oldukları veya yönetmeye yetkili oldukları ağlarda ve bulundukları ülkenin yürürlükteki mevzuatına uygun şekilde kullanmaktan sorumludur.
