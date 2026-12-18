# Keenetic Zapret Pro (ZPro)

**Türkçe** · [English](README.en.md)

[![Platform](https://img.shields.io/badge/Platform-Keenetic%20OS-1f6feb?style=for-the-badge)](https://keenetic.com.tr)
[![Entware](https://img.shields.io/badge/Environment-Entware%20%2F%20OPKG-orange?style=for-the-badge)](docs/opkg_kurulumu.md)
![Engine](https://img.shields.io/badge/Engine-Zapret2%20(nfqws2)-10b981?style=for-the-badge)
[![Interface](https://img.shields.io/badge/UI-Web%20Panel%20%2B%20CLI-06b6d4?style=for-the-badge)](#görsel-tur)
<br>
[![OPKG Kılavuzu](https://img.shields.io/badge/Kılavuz-OPKG%20Kurulumu-success?style=for-the-badge)](docs/opkg_kurulumu.md)
[![Sıfırdan Kurulum](https://img.shields.io/badge/Rehber-Sıfırdan%20Kurulum-blue?style=for-the-badge)](#kurulum)
[![DNS Rehberi](https://img.shields.io/badge/Keenetic-DoH%20%2F%20DoT%20Rehberi-2CA5E0?style=for-the-badge)](https://help.keenetic.com/hc/tr/articles/360007687159-DNS-over-HTTPS-ve-DNS-over-TLS)
[![Sorun Giderme](https://img.shields.io/badge/Destek-Sorun%20Giderme-8b5cf6?style=for-the-badge)](#sık-karşılaşılan-sorular-sorun-giderme)

Keenetic modemler için hazırlanmış; **tek komutla kurulan**, bilgisayara ekstra program yüklemenize gerek bırakmayan, modem içinden çalışan modern **Web Kontrol Paneli** ve **PuTTY Terminal Menüsü (`zpro`)** sunan ağ yönetim aracıdır.

> **Kurulumdan önce** — [Kurulum betiğini](install.sh) inceleyin ve mevcut ayarlarınızı yedekleyin. Betik çalışan lighttpd ve Zapret2 servislerini durdurabilir. Web panelini seçerseniz mevcut lighttpd yapılandırmasının üzerine yazar.

### Dil seçimi

İlk kurulumda **Enter** ile Türkçe devam edin veya İngilizce için **2** yazın. **PuTTY** üzerinden daha sonra `zpro` ana menüsünde **L** tuşuna basıp **Enter** ile dil menüsünü açabilirsiniz. `1` Türkçe, `2` İngilizce, `0` değişiklik yapmadan geri döner.

**Web panelinde** üst çubuktaki 🌐 **Dil / Language** listesini kullanın. Web tercihi her tarayıcıda ayrı saklanır. Kurulum ve terminal tercihi modemde saklanır. Dil değişikliği servisi yeniden başlatmaz. Mevcut kurulumlarda güncellemeden sonra paneli yenileyin.

### Hızlı Kurulum Komutu (PuTTY — `exec sh` sonrası)
```sh
curl -sL https://raw.githubusercontent.com/Zaptomark/keenetic-zapret-pro/main/install.sh | sh
```

---

## Kurulum Özeti (4 Basit Adım)

```mermaid
flowchart LR
    A["1. Modemden OPKG Aç"] --> B["2. PuTTY ile Bağlan"]
    B --> C["3. Tek Komutu Yapıştır"]
    C --> D["4. Panelden DNS Seç"]
```

---

## Görsel Tur

### Web Kontrol Paneli (`http://192.168.1.1:8088`)
<img src="docs/images/webui-panel.jpg" width="840" alt="Web Arayüzü Üst Panel">

### İSS Profilleri & Otomatik Blockcheck
<img src="docs/images/webui-profiles.jpg" width="840" alt="İSS Profilleri ve Otomatik Blockcheck">

### Healthy — Canlı Modem Sağlığı & Grafikler
<img src="docs/images/healthy-live.jpg" width="840" alt="Healthy Canlı Grafikler">

### 7'li Sistem Check-Up (DoH Destekli)
<img src="docs/images/checkup-7of7.jpg" width="840" alt="7'li Sistem Check-Up">

### Gelişmiş Sistem Logları
<img src="docs/images/logs-rich.jpg" width="840" alt="Sistem Logları">

### PuTTY Terminal Menüsü (`zpro`)
<img src="docs/images/cli-menu.png" width="620" alt="PuTTY zpro Menüsü">

---

## Neler Sunar?

| Özellik | Ne İşe Yarar? (Basit Anlatım) |
| :--- | :--- |
| **Tüm İnternet Sağlayıcılarla Uyumlu** | Türk Telekom, Superonline, TurkNet, Kablonet ve Vodafone için hazır ayarlar içerir |
| **Tek Tıkla En İyi Ayarı Bulma** | *"İnternetime Göre Otomatik Bul"* butonu hattınızı test edip en hızlı çalışan ayarı kendisi seçer |
| **Eklentiler & Gizlilik DNS** | Modem ayarlarına girmeden tek tıkla **Cloudflare (`1.1.1.1`)**, **AdGuard (Reklam Engelleyici)**, **Quad9** veya **Mullvad** şifreli DNS kurar |
| **Healthy (İsteğe Bağlı)** | Modemin işlemci, RAM, disk kullanımını, internet hızını ve pingini canlı grafiklerle gösterir; servis durursa otomatik düzeltir |
| **Koyu / Beyaz Tema & Renkler** | Göz zevkinize göre Açık/Koyu mod ve 5 farklı renk paleti seçebilirsiniz |
| **Telefon ve Bilgisayardan Yönetim** | Evdeki Wi-Fi'ye bağlı herhangi bir telefon veya bilgisayardan `http://192.168.1.1:8088` adresine girerek yönetebilirsiniz |

---

<a name="kurulum"></a>

## Hiç Bilmeyenler İçin Sıfırdan Kurulum Rehberi

### Gerekenler
- **OPKG (Entware) destekli bir Keenetic modem/router** *(Keenetic OS 4.x / 5.x önerilir — yalnızca Keenetic cihazlar içindir; TP-Link, Zyxel vb. diğer markalarda çalışmaz)*:
  - **Dahili Depolamalı Modeller (USB gerekmez):** Hopper, Hopper DSL, Hero, Titan, Peak, Challenger, Giant vb. *(~100 MB+ dahili depolaması olan güncel modeller)*.
  - **USB Portlu Modeller (`ext4` USB bellek ile):** Extra DSL, Viva, Giga, Ultra, Omni DSL vb.
  - **Desteklemeyen Modeller:** USB portu bulunmayan ve dahili belleği yetersiz giriş seviyesi modellerde *(örn. Start, Lite, Air)* OPKG desteği olmadığı için **kurulamaz**.
- Bilgisayarınızda ücretsiz **[PuTTY](https://www.putty.org/)** programı *(sadece kurulum sırasında 1 dakikalığına gerekir)*

---

### Adım 1: Modemden OPKG (Eklenti Altyapısı) Özelliğini Açın
*(Detaylı resimli/ek açıklamalar için: [OPKG Kurulum Rehberi](docs/opkg_kurulumu.md))*

1. Tarayıcınızdan modeminizin yönetim sayfasını açın: **`http://192.168.1.1`**
2. Sol menüden **Yönetim → Sistem Ayarları → Bileşen Seçenekleri** kısmına girin.
3. Listede **OPKG desteği** kutucuğunu işaretleyip **Kaydet** butonuna basın *(modem 1–2 dakika içinde yeniden başlayacaktır)*.
4. Modem açıldıktan sonra **Yönetim → OPKG** sayfasına girin:
   - Güncel bir Keenetic modeminiz varsa depolama olarak **Dahili Bellek** seçip kurulumu başlatın. *(Eski modelde USB bellek takacaksanız belleğin **ext4** formatında olması gerekir.)*
5. **Yönetim → Kullanıcılar ve Erişim** bölümünden `admin` kullanıcısına tıklayıp **SSH** kutucuğunun işaretli olduğundan emin olun.

---

### Adım 2: PuTTY ile Modeme Bağlanın
1. Bilgisayarınızdan **PuTTY** programını açın.
2. **Host Name (or IP address)** kutusuna **`192.168.1.1`** yazın (**Port** kısmı **`22`** olarak kalsın) ve **Open** butonuna basın.
   - *İlk bağlantıda SSH anahtarının modeminize ait olduğunu doğruladıktan sonra **Accept (Evet)** butonuna basın.*
3. Siyah ekranda **`login as:`** yazdığında **`admin`** yazıp **Enter**'a basın.
4. **`password:`** yazdığında **modem arayüzüne giriş şifrenizi** yazıp **Enter**'a basın.
   - *Not: PuTTY'de şifre yazarken ekranda yıldız veya harf görünmez, bu tamamen normaldir. Şifrenizi yazıp Enter'a basmanız yeterlidir.*
5. Ekranda `(config)>` yazısı göründüğünde şu komutu yazıp **Enter**'a basın:
   ```text
   exec sh
   ```

---

### Adım 3: Tek Komutla Kurulumu Başlatın
1. Aşağıdaki satırın tamamını kopyalayın:
   ```sh
   curl -sL https://raw.githubusercontent.com/Zaptomark/keenetic-zapret-pro/main/install.sh | sh
   ```
2. PuTTY siyah ekranının ortasına **farenin sağ tuşuyla bir kez tıklayın** (komut otomatik yapışacaktır) ve **Enter**'a basın.
3. Kurulumdaki seçimleri sırayla yapın.
   - **Dil / Language** — Türkçe için `1`, İngilizce için `2` yazıp Enter’a basın.
   - **İnternet Sağlayıcınız:** Örneğin Türk Telekom kullanıyorsanız `1`, Superonline ise `2` yazıp Enter'a basın.
   - **Filtreleme Modu:** Tüm sitelerde otomatik çalışması için `1` yazıp Enter'a basın.
   - **Web Arayüzü kurulsun mu?:** `E` yazıp Enter'a basın.
4. Ekranda yeşil **"KURULUM TAMAMLANDI!"** yazısını gördüğünüzde PuTTY'yi kapatabilirsiniz.

---

### Adım 4: Şifreli DNS'i Açın (1 Tık — Çok Önemli)
1. Tarayıcınızdan **`http://192.168.1.1:8088`** adresine girin.
2. Üstten **Eklentiler & DNS** sekmesine tıklayın.
3. **Cloudflare DoH (`1.1.1.1`)** veya reklam engelleme de isterseniz **AdGuard DNS** kartındaki **Kur & Aktif Et** butonuna basın.
4. *(İsteğe bağlı)* Modeminizin internet ayarlarında daha önceden açılmış **SafeDNS / SkyDNS / Yandex.DNS** gibi dahili filtreler varsa çakışmaması için onları kapatın.

---

## Sık Karşılaşılan Sorular (Sorun Giderme)

- **PuTTY'de şifre yazıyorum ama ekranda hiçbir şey görünmüyor:**
  Bu bir hata değildir; Linux terminalleri güvenlik için şifre harflerini gizler. Şifrenizi yazıp Enter'a basın.
- **`http://192.168.1.1:8088` sayfası açılmıyor:**
  Evdeki Wi-Fi veya kablolu ağa bağlı olduğunuzdan emin olun (mobil veriyle dışarıdan açılmaz). Modem IP'niz `192.168.1.1` yerine farklıysa (ör. `192.168.2.1`) o IP'yi yazın.
- **Bazı siteler veya yayınlar hâlâ yavaş/açılmıyor:**
  1. **Eklentiler & DNS** sekmesinden **Cloudflare DoH**'un aktif olduğundan emin olun.
  2. **Optimizasyon & Filtreleme** sekmesinin altındaki **İnternetime Göre Otomatik Bul** butonuna basın; sistem hattınız için en hızlı ayarı kendisi bulup uygulayacaktır.
- **Güncelleme nasıl yapılır?**
  Web Panelindeki sağ üst **Güncelle** butonuna basmanız yeterlidir. PuTTY kullanıyorsanız `exec sh` sonrası `zpro` yazıp `9` seçeneğini kullanabilirsiniz.
- **Nasıl tamamen kaldırılır?**
  PuTTY'den `zpro` yazıp **`11`** (Zapret Pro'yu Sistemden Kaldır) seçeneğini onaylamanız yeterlidir.

---

## Destekleyici Keenetic & Teknik Kaynaklar
- [Adım Adım OPKG (Entware) Kurulum Rehberi (Türkçe)](docs/opkg_kurulumu.md)
- [Keenetic Resmi Destek — OPKG / Entware Kurulumu](https://help.keenetic.com/hc/tr/articles/360021214160-Entware)
- [Keenetic Resmi Destek — DNS-over-HTTPS (DoH) ve DNS-over-TLS (DoT)](https://help.keenetic.com/hc/tr/articles/360007687159-DNS-over-HTTPS-ve-DNS-over-TLS)

---

## Güvenlik ve Yasal Kullanım Bildirimi

- **Yalnızca Yerel Ağ (LAN) Kullanımı:** Web Arayüzü (`:8088`) ev/ofis içi güvenilir yerel ağda yönetici işlemleri yapmak üzere tasarlanmıştır. Güvenliğiniz için Keenetic güvenlik duvarından `8088` portuna dış ağdan (WAN / Port Yönlendirme) erişim açmayın ve misafir ağlarından erişimi kısıtlayın.
- **Gizlilik:** Tüm yapılandırma dosyaları, cihaz listeleri ve loglar yalnızca kendi modeminizin `/opt/zapret-pro` dizininde saklanır; dış sunuculara herhangi bir telemetri veya kişisel veri gönderilmez.
- **Yasal Sorumluluk:** Bu yazılım; yerel ağ tanılama, şifreli DNS gizliliği ve yetkili Keenetic router yönetimi amacıyla açık kaynak olarak sunulmuştur. Kullanıcılar, aracı yalnızca kendi sahip oldukları veya yönetmeye yetkili oldukları ağlarda ve bulundukları ülkenin yürürlükteki mevzuatına uygun şekilde kullanmaktan sorumludur.
