# Keenetic Zapret Pro (ZPro)

![Platform](https://img.shields.io/badge/Platform-Keenetic%20OS-1f6feb?style=for-the-badge)
![Entware](https://img.shields.io/badge/Environment-Entware%20%2F%20OPKG-orange?style=for-the-badge)
![Engine](https://img.shields.io/badge/Engine-Zapret2%20(nfqws2)-10b981?style=for-the-badge)
![Interface](https://img.shields.io/badge/UI-Web%20Panel%20%2B%20CLI-06b6d4?style=for-the-badge)

Keenetic router/modemler için **Zapret2 (`nfqws2`)** tabanlı; tüm Türkiye İSS'leriyle uyumlu, hafif, kişiselleştirilebilir **Web Arayüzü** ve tam yetkili **PuTTY Terminal Menüsü (`zpro`)** sunan DPI yönetim aracı.

---

## Ekran Görüntüleri

### Modern Dark-Glass Web Arayüzü
<img src="docs/images/webui.jpg" width="820" alt="Keenetic Zapret Pro Web Arayüzü">

### PuTTY Terminal Menüsü (`zpro`)
<img src="docs/images/cli.png" width="600" alt="Keenetic Zapret Pro Terminal Menüsü">

---

## Öne Çıkan Özellikler

| Özellik | Açıklama |
| :--- | :--- |
| **Çoklu İSS Profilleri** | Türk Telekom, Turkcell Superonline, TurkNet, Kablonet ve Vodafone için optimize edilmiş hazır profiller |
| **Esnek Filtreleme** | **Global** (tüm siteler), **Autohostlist** (otomatik öğrenme), **Hostlist** ve **Smart Mod** (cihaz bazlı) |
| **TCP Öncelikli / QUIC** | HTTP/2 (TCP 443) önceliklendirme ile yüksek hızlı fiber hatlarda bağlantı kararlılığı |
| **Çift Yönetim (Web UI İsteğe Bağlı)** | Tarayıcıdan (`http://192.168.1.1:8088`) veya kurulumda Web UI'yı kapatıp tamamen `zpro` terminalinden yönetim |
| **Gizlilik & Güvenlik** | İsteğe bağlı LAN cihaz tarama ve gizlenebilir domain listeleri |
| **Tanılama & Sağlık Skoru** | Tek tıkla 5'li erişim testi, DNS tutarlılık kontrolü ve anlaşılır hata sebepleri |

---

## Sıfırdan Kurulum Rehberi (Adım Adım)

> **Not:** Daha önce başka bir Zapret/KZM betiği kurduysanız, iptables ve servis çakışması olmaması için önce eski kurulumu kaldırın.

### Adım 1: Keenetic Modemde OPKG (Entware) Kurulumu
ZPro'nun çalışabilmesi için modeminizde **Entware / OPKG** ortamının hazır olması gerekir:
1. Tarayıcıdan modem arayüzüne girin (`http://192.168.1.1`).
2. **Yönetim → Sistem Ayarları → Bileşen Seçenekleri** bölümüne girin ve **OPKG desteği** bileşenini seçip kaydedin *(modem yeniden başlayacaktır)*.
3. **Yönetim → OPKG** sayfasına girin:
   - Dahili depolaması yeterli güncel Keenetic modellerinde dahili belleği veya bir USB belleği hedef olarak seçip **Entware** kurulumunu başlatın.
   - Kurulum tamamlandıktan sonra **SSH sunucusu**nun (Port `22`) açık olduğundan emin olun.

### Adım 2: DNS Ayarları (DoH / DoT — Çok Önemli)
Zapret2 yalnızca DPI engellerini aşar; İSS DNS sunucuları engelli siteler için hatalı IP döndürebilir. Bu yüzden şifreli DNS kullanmanız gerekir:
1. Modem arayüzünde **Ağ Kuralları (veya İnternet Güvenliği) → DNS** bölümüne girin.
2. **DNS-over-HTTPS (DoH)** veya **DNS-over-TLS (DoT)** ekleyin:
   - Örnek: **Cloudflare (`1.1.1.1`)**, **Quad9 (`9.9.9.9`)** veya **NextDNS**.
3. Aynı sayfada **İSS'den alınan DNS sunucularını yoksay / devre dışı bırak** seçeneğini işaretleyip kaydedin.

### Adım 3: PuTTY ile Bağlanıp Tek Komutla Kurma
1. Bilgisayarınızdan **PuTTY** programını açın:
   - **Host Name:** `192.168.1.1` *(modem IP'niz farklıysa onu yazın)*
   - **Port:** `22`
2. Kullanıcı adı olarak **`admin`**, şifre olarak modem arayüz şifrenizi girin.
3. `(config)>` satırı geldiğinde Entware kabuğuna geçmek için şunu yazıp **Enter**'a basın:
   ```text
   exec sh
   ```
4. Şimdi tek komutla kurulumu başlatın:
   ```sh
   curl -sL https://raw.githubusercontent.com/Zaptomark/keenetic-zapret-pro/main/install.sh | sh
   ```
5. Kurulum sihirbazı size sırasıyla **İnternet Sağlayıcınızı**, **Filtreleme Modunuzu** ve **Web Arayüzü (`E/h`)** tercihini soracaktır; seçimlerinizi yapıp Enter'a basmanız yeterlidir.

---

## Kullanım, Güncelleme ve Kaldırma

- **Web Arayüzü:** Tarayıcıdan **`http://192.168.1.1:8088`** adresine girin. Sağ üstteki **Güncelle** butonuyla tek tıkla güncelleyebilirsiniz.
- **PuTTY Terminal Menüsü:** `exec sh` sonrası **`zpro`** yazarak tüm profilleri, filtreleri, testleri, güncellemeyi (`[7]`) ve kaldırmayı (`[9]`) yönetebilirsiniz.

---

## Sık Sorulan Sorular
- **Bazı siteler hâlâ açılmıyor:** Keenetic DNS ayarından DoH/DoT (ör. `1.1.1.1`) aktif ettiğinizden ve İSS DNS'ini kapattığınızdan emin olun. Ardından `zpro` veya Web Panelinden başka bir İSS/DPI profili (ör. *Dengeli* veya *Agresif*) deneyin.
- **Yayın/video oynatıcıları yüklenip kalıyor:** Web Panelindeki **QUIC (UDP 443) Davranışı** ayarının **TCP Öncelikli (HTTP/2 Optimize)** seçili olduğundan emin olun.

---

## Güvenlik Notu
Web Arayüzü (`:8088`) yalnızca **ev/ofis içi güvenilir yerel ağda (LAN)** kullanılmak üzere tasarlanmıştır. Modem ayarlarınızdan bu porta dış ağdan (WAN / Port Yönlendirme) erişim açmayın.
