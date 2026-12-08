# Keenetic Zapret Pro (ZPro)

![Platform](https://img.shields.io/badge/Platform-Keenetic%20OS-1f6feb?style=for-the-badge)
![Entware](https://img.shields.io/badge/Environment-Entware%20%2F%20OPKG-orange?style=for-the-badge)
![Engine](https://img.shields.io/badge/Engine-Zapret2%20(nfqws2)-10b981?style=for-the-badge)
![Interface](https://img.shields.io/badge/UI-Web%20Panel%20%2B%20CLI-06b6d4?style=for-the-badge)

Keenetic router/modemler için **Zapret2 (`nfqws2`)** tabanlı; düşük CPU yüküyle çalışan, isteğe bağlı modern **Web Arayüzü**, **Gizlilik DNS Merkezi**, **Healthy Donanım İzleme Modülü** ve tam yetkili **PuTTY Terminal Menüsü (`zpro`)** sunan ağ ve paket yönetim aracı.

---

## Ekran Görüntüleri

### Modern Dark / Light Web Arayüzü
<img src="docs/images/webui.jpg" width="820" alt="Keenetic Zapret Pro Web Arayüzü">

### PuTTY Terminal Menüsü (`zpro`)
<img src="docs/images/cli.png" width="600" alt="Keenetic Zapret Pro Terminal Menüsü">

---

## Öne Çıkan Özellikler

| Modül / Özellik | Açıklama |
| :--- | :--- |
| **Çoklu İSS Profilleri** | Türk Telekom, Turkcell Superonline, TurkNet, Kablonet ve Vodafone için optimize edilmiş hazır profiller |
| **Otomatik Blockcheck & İSS Optimizasyonu** | Tek bir domain veya çoklu platform testi (Discord, Kick, Twitch, Roblox) ile hattınız için en hızlı `nfqws2` parametresini otomatik bulur |
| **Eklentiler & Gizlilik DNS (DoH)** | Modem arayüzüne girmeden tek tıkla **Cloudflare (`1.1.1.1`)**, **AdGuard**, **Quad9**, **Mullvad**, **Cloudflare Aile** veya **Özel DoH (NextDNS/ControlD)** kurulumu (`https-dns-proxy`) |
| **Healthy (İsteğe Bağlı)** | 3 canlı SVG halka gösterge (CPU, RAM, Disk `/opt`), 2 saniyede bir akan **WAN Mbps Hızı** & **CPU** grafikleri, **Conntrack**, **Anlık Ping** ve otomatik **Watchdog** koruması |
| **Esnek Filtreleme & Smart Mod** | **Global**, **Autohostlist**, **Hostlist** ve yalnızca seçili LAN cihazlarına uygulanan **Smart Mod** (isteğe bağlı LAN tarayıcı ile) |
| **7'li Sistem Check-Up & Gelişmiş Loglar** | DoH destekli 7 platform erişim skoru, DNS tutarlılığı, arama ve seviye filtreli renkli log görüntüleyici |
| **Kişiselleştirilebilir Arayüz** | **Koyu / Beyaz (Açık)** tema geçişi ve 5 farklı 2 tonlu vurgu renk paleti |
| **Çift Yönetim (Web UI İsteğe Bağlı)** | İster tarayıcıdan (`:8088`), ister kurulumda Web UI'yı kapatıp tamamen PuTTY (`zpro`) üzerinden yönetim |
| **Düşük Router Yükü** | `connbytes` (ilk el sıkışma paketleri) optimizasyonu ile yüksek hızlı fiber hatlarda minimum işlemci tüketimi |

---

## Sıfırdan Kurulum Rehberi (Adım Adım)

> **Not:** Daha önce başka bir Zapret/KZM betiği kurduysanız, iptables ve servis çakışması olmaması için önce eski kurulumu kaldırın.

### Adım 1: Keenetic Modemde OPKG (Entware) Kurulumu
1. Tarayıcıdan modem arayüzüne girin (`http://192.168.1.1`).
2. **Yönetim → Sistem Ayarları → Bileşen Seçenekleri** bölümünden **OPKG desteği** bileşenini seçip kaydedin *(modem yeniden başlayacaktır)*.
3. **Yönetim → OPKG** sayfasından dahili belleği veya bir USB belleği seçerek **Entware** kurulumunu başlatın ve **SSH sunucusunun (Port `22`)** açık olduğundan emin olun.

### Adım 2: DNS Ayarları (Opsiyonel — Eklentiler Sekmesinden de Yapılabilir)
- İsterseniz Keenetic arayüzünden (**Ağ Kuralları → DNS**) **DoH / DoT** (ör. `1.1.1.1`) ekleyebilirsiniz;
- Veya ZPro kurulduktan sonra doğrudan ZPro içindeki **Eklentiler & DNS** sekmesinden (ya da `zpro` → `[4]`) modem arayüzüne girmeden tek tıkla şifreli DNS kurabilirsiniz.

### Adım 3: PuTTY ile Bağlanıp Tek Komutla Kurma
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

---

## Kullanım, Güncelleme ve Kaldırma

- **Web Arayüzü:** Tarayıcıdan **`http://192.168.1.1:8088`** adresine girin. Sağ üstteki **Güncelle** butonuyla önbelleksiz olarak anlık güncelleyebilirsiniz.
- **PuTTY Terminal Menüsü:** `exec sh` sonrası **`zpro`** yazarak tüm profilleri, Eklentiler & DNS merkezini, Healthy modülünü (`[5]` → `[2]` canlı izleme), Otomatik Blockcheck'i, 7'li testi ve güncellemeyi (`[9]`) yönetebilirsiniz.
- **Kaldırma:** PuTTY'de `zpro` → `[11]` seçeneğiyle ZPro sistemden tamamen kaldırılabilir.

---

## Güvenlik ve Yasal Kullanım Bildirimi

- **Yalnızca Yerel Ağ (LAN) Kullanımı:** Web Arayüzü (`:8088`) ev/ofis içi güvenilir yerel ağda yönetici işlemleri yapmak üzere tasarlanmıştır. Güvenliğiniz için Keenetic güvenlik duvarından `8088` portuna dış ağdan (WAN / Port Yönlendirme) kesinlikle erişim açmayın ve misafir ağlarından erişimi kısıtlayın.
- **Gizlilik:** Tüm yapılandırma dosyaları, cihaz listeleri ve loglar yalnızca kendi modeminizin `/opt/zapret-pro` dizininde saklanır; dış sunuculara herhangi bir telemetri veya kişisel veri gönderilmez.
- **Yasal Sorumluluk:** Bu yazılım; yerel ağ tanılama, şifreli DNS gizliliği ve yetkili Keenetic router yönetimi amacıyla açık kaynak olarak sunulmuştur. Kullanıcılar, aracı yalnızca kendi sahip oldukları veya yönetmeye yetkili oldukları ağlarda ve bulundukları ülkenin yürürlükteki mevzuatına uygun şekilde kullanmaktan sorumludur.
