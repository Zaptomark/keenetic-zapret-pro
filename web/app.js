// Keep both languages in app.js so existing routers can update in one pass.
// The static pass only collects our markup, never user input or server data.
const ENGLISH = {
  "Keenetic Zapret Pro // Kontrol Merkezi": "Keenetic Zapret Pro // Control Center",
  "Keenetic Akıllı DPI & Ağ Kontrol Merkezi": "Keenetic DPI & Network Control Center",
  "Koyu / Açık Tema": "Dark / light mode",
  "☀️ Açık": "☀️ Light",
  "Vurgu Rengi": "Accent color",
  "Bağlanıyor...": "Connecting...",
  "Yeniden Başlat": "Restart",
  "Durdur": "Stop",
  "Varsayılan Ayarlara Sıfırla": "Reset to defaults",
  "Sıfırla": "Reset",
  "GitHub'dan Güncelle": "Update from GitHub",
  "Güncelle": "Update",
  "DPI Motoru (nfqws2)": "DPI engine (nfqws2)",
  "Sürüm: -": "Version: -",
  "Protokol & QUIC Modu": "Protocol & QUIC mode",
  "Profil: -": "Profile: -",
  "Router RAM / Yük": "Router RAM / load",
  "Ağ & Bağlantılar": "Network & connections",
  "Paket Kaybı: -": "Packet loss: -",
  "⚡ Optimizasyon & Filtreleme": "⚡ Optimization & filtering",
  "🧩 Eklentiler & DNS": "🧩 Add-ons & DNS",
  "📋 Cihazlar & Listeler": "📋 Devices & lists",
  "🔍 Bağlantı & Sağlık Testi": "🔍 Connectivity & health",
  "📜 Sistem Logları": "📜 System logs",
  "Hızlı Filtreleme Modu": "Quick filter settings",
  "Global Mod": "Global mode",
  "Tüm Siteler (Global)": "All sites (Global)",
  "Liste beklemeden Türkiye'deki tüm yasaklı sitelerde otomatik çalışır.": "Applies automatically to all blocked sites in Türkiye without waiting for a list.",
  "Akıllı Liste (Autohostlist)": "Smart list (Autohostlist)",
  "Önerilen": "Recommended",
  "Yerli/mobil uygulamalara dokunmaz; sadece engelli siteleri anında öğrenip açar.": "Learns blocked sites automatically and leaves local and mobile apps alone.",
  "Sadece Liste (Hostlist)": "List only (Hostlist)",
  "Yalnızca kullanıcı listesindeki sitelere müdahale eder.": "Applies only to sites on your own list.",
  "DPI Bypass Profili & İSS Seçimi": "DPI bypass profile & ISP",
  "Tüm İSS'ler": "All ISPs",
  "İnternet sağlayıcını seçerek en uyumlu profili tek tıkla işaretleyebilirsin:": "Select your internet provider to choose a matching profile.",
  "Türk Telekom — Dengeli (TTL3 Fake + Multisplit)": "Türk Telekom — Balanced (TTL3 Fake + Multisplit)",
  "Hem TTL=3 sahte paket hem de SNI bölme uygular.": "Sends a fake packet with TTL 3 and splits the SNI.",
  "Türk Telekom — Fiber Akıllı (Multisplit)": "Türk Telekom — Smart Fiber (Multisplit)",
  "Sahte TTL paketi atmaz, 1000 Mbps hızda minimum gecikme sağlar.": "Skips fake TTL packets to minimize latency on gigabit connections.",
  "Superonline fiber altyapısı için TTL=6 ve HTTP hostcase stratejisi.": "Uses TTL 6 and HTTP hostcase for Superonline fiber.",
  "TurkNet hatları için temiz SNI bölme stratejisi.": "Splits the SNI on TurkNet connections.",
  "Türksat Kablonet altyapısı için paket sırası bozma.": "Reorders packets for Türksat Kablonet connections.",
  "Vodafone sabit/fiber hatlar için uyumlu strateji.": "For Vodafone fixed-line and fiber connections.",
  "Klasik TTL2 Fake": "Classic TTL2 Fake",
  "Standart Zapret2 TTL=2 fake stratejisi.": "Uses the standard Zapret2 fake packet strategy with TTL 2.",
  "Agresif Mod (Multidisorder + Seqovl)": "Aggressive mode (Multidisorder + Seqovl)",
  "Sıkı DPI engelleri için evrensel agresif strateji.": "A more aggressive strategy for strict DPI filtering.",
  "Geçiş Modu (Bypass Kapalı)": "Passthrough (bypass off)",
  "DPI müdahalesini geçici olarak durdurur.": "Temporarily suspends DPI processing.",
  "Özel NFQWS2_OPT": "Custom NFQWS2_OPT",
  "Kendi nfqws2 parametrelerinizi girin.": "Enter your own nfqws2 parameters.",
  "Özel NFQWS2 Parametreleri": "Custom NFQWS2 parameters",
  "Otomatik Blockcheck & İSS Optimizasyonu": "Automatic Blockcheck & ISP optimization",
  "İsterseniz belirli bir domain için, isterseniz internet hattınıza göre tüm platformları (Discord, Kick, Twitch, Roblox) test edip en iyi ayarı otomatik bulur.": "Test a single domain or compare settings across Discord, Kick, Twitch and Roblox to find the best fit for your connection.",
  "Test domaini (örn: discord.com)": "Test domain (e.g. discord.com)",
  "Domain'e Göre Bul": "Test a domain",
  "İnternetime Göre Otomatik Bul": "Find settings for my connection",
  "Akıllı Bağlantı & Kapsam": "Connection & scope",
  "QUIC (UDP 443) Davranışı": "QUIC (UDP 443) behavior",
  "TCP Öncelikli — HTTP/2 Optimize (Önerilen)": "Prefer TCP — optimized for HTTP/2 (recommended)",
  "Akıllı QUIC Bypass (nfqws2 UDP fake)": "Smart QUIC bypass (nfqws2 UDP fake)",
  "QUIC Dokunma (Passthrough)": "Leave QUIC unchanged (passthrough)",
  "Bağlantı kararlılığı için tarayıcıları hızlı TCP HTTP/2 protokolüne yönlendirir.": "Encourages browsers to use HTTP/2 over TCP for a more stable connection.",
  "Ağ Kapsamı (Cihaz Seçimi)": "Network scope (device selection)",
  "Tüm Ağ (Evdeki Her Cihaz)": "Entire network (all devices)",
  "Smart Mod (Sadece Seçili Cihaz IP'leri)": "Smart mode (selected device IPs only)",
  "Yayın & Medya CDN Paketi": "Streaming & media CDN pack",
  "Canlı yayın ve medya CDN alan adlarını otomatik hazır tutar.": "Keeps streaming and media CDN domains ready for use.",
  "IPv6 Desteği": "IPv6 support",
  "İSS bağlantınızda IPv6 aktifse açın.": "Enable if your ISP provides IPv6.",
  "TCP Zorla": "Force TCP",
  "Ayarları Kaydet ve Uygula": "Save and apply settings",
  "Mevcut DNS & Eklenti Durumu": "DNS & add-on status",
  "Kontrol ediliyor...": "Checking...",
  "MODEM VARSAYILAN DNS": "ROUTER DEFAULT DNS",
  "AKTİF GİZLİLİK DNS EKLENTİSİ": "ACTIVE ENCRYPTED DNS ADD-ON",
  "Eklentiyi Devre Dışı Bırak (Varsayılana Dön)": "Disable add-on (restore defaults)",
  "Paketi Tamamen Kaldır": "Remove package completely",
  "Gizlilik Odaklı DNS Paketleri (Tek Tıkla Kurulum)": "Encrypted DNS providers",
  "DoH Şifreli DNS": "DNS over HTTPS",
  "Modem arayüzüne girmenize gerek kalmadan doğrudan buradan şifreli DNS paketlerini kurup yönetebilirsiniz.": "Install and manage encrypted DNS packages here without opening the router settings.",
  "Aktif": "Active",
  "Düşük gecikmeli, kayıt tutmayan şifreli DNS çözümleyici.": "A low-latency encrypted DNS resolver.",
  "Kur & Aktif Et": "Install and activate",
  "Filtreli": "Filtered",
  "Reklam, izleyici ve zararlı alan adlarını ağ seviyesinde engeller.": "Blocks ads, trackers and malicious domains across the network.",
  "Kimlik avı ve zararlı yazılım alan adlarına karşı güvenlik korumalı DoH.": "DoH with protection against phishing and malware domains.",
  "Sıfır kayıt politikası ve bağımsız gizlilik altyapısı sunan DoH.": "A privacy-focused DoH service with a no-logging policy.",
  "Cloudflare Aile": "Cloudflare Family",
  "Zararlı yazılımları ve yetişkin içerikli siteleri otomatik filtreler.": "Automatically filters malware and adult content.",
  "Özel DoH Sunucusu": "Custom DoH server",
  "Kendi NextDNS veya ControlD DoH adresinizi girerek kurun.": "Enter your own NextDNS or Control D endpoint.",
  "Özel URL ile Kur": "Install from custom URL",
  "Evdeki Ağ Cihazları (İsteğe Bağlı Tarama)": "Devices on your home network (optional scan)",
  "🔍 Cihazları Tara": "🔍 Scan devices",
  "🙈 Gizle": "🙈 Hide",
  "Smart Mod açıkken yalnızca seçtiğin cihazlara DPI bypass uygulanır. Gizlilik için cihazlar yalnızca sen \"Cihazları Tara\" dediğinde listelenir.": "Smart mode applies DPI bypass only to selected devices. Devices appear here only when you choose “Scan devices”.",
  "Smart Cihazlar (": "Smart devices (",
  "Hariç Tutulanlar (": "Exclusions (",
  "Otomatik Öğrenilen (": "Automatically learned (",
  "Kullanıcı Listesi (": "User list (",
  "👁️ Domainleri Göster": "👁️ Show domains",
  "Autohostlist Temizle": "Clear autohostlist",
  "Yeni IP veya domain ekle (örn: 192.168.1.50 veya site.com)": "Add an IP or domain (e.g. 192.168.1.50 or example.com)",
  "Ekle": "Add",
  "Listede ara...": "Search list...",
  "🔒 Gizlilik modu aktif: Yasaklı site isimleri gizlendi.": "🔒 Privacy mode is on. Blocked domain names are hidden.",
  "Listeyi Göster": "Show list",
  "Healthy — Modem Sağlık & İstatistik Modülü": "Healthy — Router health & statistics",
  "İsteğe Bağlı": "Optional",
  "Modeminizin işlemci yükünü, RAM/önbellek dağılımını,": "Monitor CPU load, RAM and cache usage,",
  "disk kullanımını, WAN trafik istatistiklerini, bağlantı tablosunu ve otomatik servis korumasını (Watchdog) canlı olarak takip etmek için kurabilirsiniz.": "disk usage, WAN traffic, connection tracking and automatic service recovery (watchdog) in real time.",
  "Healthy Modülünü Kur ve Aktif Et": "Install and enable Healthy",
  "Canlı Modem Sağlığı & Donanım İstatistikleri": "Live router health & hardware statistics",
  "Canlı (2sn)": "Live (2s)",
  "⏸ Duraklat": "⏸ Pause",
  "Yenile": "Refresh",
  "Modülü Kaldır": "Remove module",
  "Canlı WAN Hızı": "Live WAN speed",
  "Canlı CPU Yükü & Oturumlar": "Live CPU load & sessions",
  "0 / 0 Oturum": "0 / 0 sessions",
  "Çalışma Süresi": "Uptime",
  "Kesintisiz Açık Kalma": "Time since last restart",
  "Anlık Gecikme (Ping)": "Current latency (ping)",
  "Sistem & Çekirdek": "System & kernel",
  "Servis & Watchdog Durumu": "Service & watchdog status",
  "Otomatik Koruma Aktif": "Automatic recovery enabled",
  "Web Panel (lighttpd :8088)": "Web panel (lighttpd :8088)",
  "Gizlilik DNS (DoH)": "Encrypted DNS (DoH)",
  "Tekli Bağlantı & DPI Testi": "Single-site connectivity & DPI test",
  "Modemin kendisinden hedef siteye doğrudan TLS/HTTPS isteği atarak DNS ve erişim durumunu ölçün.": "Check DNS and reachability by sending a TLS/HTTPS request directly from the router to the site.",
  "Test edilecek domain (örn: discord.com)": "Domain to test (e.g. discord.com)",
  "Test Et": "Run test",
  "Hızlı Test:": "Quick test:",
  "Yukarıdan bir site seçip": "Choose a site above and click",
  "butonuna bastığınızda DNS IP, HTTP durumu ve yanıt süresi burada gösterilir.": "to see the DNS IP address, HTTP status and response time here.",
  "7'li Sistem Check-Up (DPI Sağlık Skoru)": "Seven system checks (DPI health score)",
  "🚀 Testi Başlat": "🚀 Start test",
  "Popüler platformları ve DNS tutarlılığını tek tıkla ölçüp bağlantı skorunu hesaplar.": "Check popular services and DNS consistency to calculate your connection score.",
  "Sistem & nfqws2 Logları": "System & nfqws2 logs",
  "Temizle": "Clear",
  "Loglarda ara (ör: HATA, DNS, nfqws2)...": "Search logs (e.g. ERROR, DNS, nfqws2)...",
  "Tümü": "All",
  "Hatalar": "Errors",
  "Loglar yükleniyor...": "Loading logs...",
  "Terminal Erişimi:": "Terminal access:",
  "TT Fiber Akıllı Mod": "TT Smart Fiber",
  "TT Fiber Dengeli (TTL3)": "TT Balanced Fiber (TTL3)",
  "Agresif Mod (Disorder)": "Aggressive mode (Disorder)",
  "Geçiş Modu (Kapalı)": "Passthrough (Off)",
  "TCP Öncelikli (HTTP/2)": "Prefer TCP (HTTP/2)",
  "Akıllı QUIC Bypass": "Smart QUIC bypass",
  "Akıllı Liste (Auto)": "Smart list (Auto)",
  "Sadece Liste": "List only",
  "Durdu": "Stopped",
  "Kapalı": "Off",
  "Durum Alınamadı": "Status unavailable",
  "Modem Varsayılanı": "Router default",
  "Ayarlar kaydediliyor, Zapret servisi (nfqws2) yeniden başlatılıyor...": "Saving settings and restarting Zapret (nfqws2)...",
  "Ayarlar kaydedildi ve Zapret servisi yeniden başlatıldı!": "Settings saved and Zapret restarted.",
  "Hata oluştu!": "Something went wrong.",
  "Zapret servisi (nfqws2) yeniden başlatılıyor...": "Restarting Zapret (nfqws2)...",
  "Zapret servisi yeniden başlatıldı!": "Zapret restarted.",
  "Zapret Pro durduruldu.": "Zapret Pro stopped.",
  "Tüm ayarlar TT 1000M varsayılanlarına sıfırlansın mı?": "Reset all settings to the TT 1000M defaults?",
  "Varsayılan ayarlara sıfırlanıyor...": "Restoring default settings...",
  "GitHub üzerinden güncelleniyor...": "Updating from GitHub...",
  "Güncelleme tamamlandı! Sayfa yenileniyor...": "Update complete. Reloading the page...",
  "Güncelleme başarısız.": "Update failed.",
  "Ağ taranıyor...": "Scanning the network...",
  "Aktif cihaz bulunamadı.": "No active devices found.",
  "Tarama başarısız.": "Scan failed.",
  "+ Ekle": "+ Add",
  "🙈 Domainleri Gizle": "🙈 Hide domains",
  "Kayıt bulunamadı.": "No entries found.",
  "Autohostlist temizlendi.": "Autohostlist cleared.",
  "Bağlantı kurulamadı.": "Connection failed.",
  "⏳ 7 platform ve DNS tutarlılığı test ediliyor (yaklaşık 5-7 sn)...": "⏳ Checking seven services and DNS consistency (about 5–7 seconds)...",
  "Erişilemedi": "Unreachable",
  "DNS Çözümleme Hatası": "DNS resolution failed",
  "❌ Sağlık testi çalıştırılırken hata oluştu.": "❌ The health check failed.",
  "Eşleşen log kaydı bulunamadı.": "No matching log entries.",
  "Loglar okunurken hata oluştu.": "Unable to read logs.",
  "Tüm sistem logları temizlensin mi?": "Clear all system logs?",
  "Loglar temizlendi.": "Logs cleared.",
  "🌙 Koyu": "🌙 Dark",
  "Kapalı (Modem Varsayılanı)": "Off (router default)",
  "https-dns-proxy Kurulu": "https-dns-proxy installed",
  "Paket Kurulu Değil": "Package not installed",
  "Geçerli bir https:// DoH adresi girin!": "Enter a valid DoH URL starting with https://",
  "DNS eklentisi kuruluyor ve etkinleştiriliyor...": "Installing and enabling the DNS add-on...",
  "DNS eklentisi kuruldu!": "DNS add-on installed.",
  "Kurulum başarısız!": "Installation failed.",
  "DNS eklentisi kapatılıyor...": "Disabling the DNS add-on...",
  "https-dns-proxy paketi sistemden tamamen kaldırılsın mı?": "Remove the https-dns-proxy package completely?",
  "Paket kaldırılıyor...": "Removing package...",
  "Aktif & Koruyor": "Active and protecting",
  "Çalışıyor (:8088)": "Running (:8088)",
  "Şifreli DoH Aktif": "Encrypted DNS active",
  "Varsayılan DNS": "Default DNS",
  "▶ Canlı": "▶ Live",
  "Duraklatıldı": "Paused",
  "Healthy modülü kuruluyor...": "Installing Healthy...",
  "Healthy aktif edildi!": "Healthy enabled.",
  "Healthy modülü devre dışı bırakılsın mı?": "Disable Healthy?",
  "Healthy kaldırıldı.": "Healthy removed.",
  "Uygun parametre bulunamadı.": "No suitable settings found.",
  "❌ Blockcheck çalıştırılırken bağlantı hatası oluştu.": "❌ Connection error during Blockcheck.",
  "⏳ İnternet hattınız için çoklu platform testi yapılıyor (Discord, Kick, Twitch, Roblox — ~15 sn)...": "⏳ Testing Discord, Kick, Twitch and Roblox on your connection (about 15 seconds)...",
  "Uygun strateji bulunamadı.": "No suitable strategy found.",
  "❌ Test sırasında bağlantı hatası oluştu.": "❌ Connection error during the test.",
  "Geçersiz komut": "Invalid command",
  "Geçersiz veri": "Invalid data",
  "Bulunamadı": "Not found",
  "Eklenti Modülü Eksik": "Add-on module missing",
  "zpro-healthy.sh modülü bulunamadı, Güncelle butonuna basın.": "zpro-healthy.sh is missing. Select Update.",
  "zpro-healthy.sh indirilemedi! Lütfen önce üstten Güncelle butonuna basın.": "Could not download zpro-healthy.sh. Select Update first.",
  "Modül bulunamadı.": "Module not found.",
  "Güncelleme başarısız, logları kontrol edin.": "Update failed. Check the logs.",
  "Bilinmeyen API isteği": "Unknown API request",
  "Geçersiz domain": "Invalid domain",
  "DNS çözümlemesi başarısız — Keenetic DNS (DoH/DoT) ayarınızı kontrol edin.": "DNS resolution failed. Check your Keenetic DNS settings (DoH/DoT).",
  "İSS DNS yönlendirmesi tespit edildi — Modemden DoH/DoT (1.1.1.1) aktif edin.": "ISP DNS redirection detected. Enable DoH/DoT (1.1.1.1) on the router.",
  "DPI veya zaman aşımı engeli — Farklı bir DPI profili (Dengeli veya Agresif) deneyin.": "DPI filtering or timeout. Try a different DPI profile (Balanced or Aggressive).",
  "Hiçbir strateji yanıt alamadı. DNS (DoH) ayarınızı kontrol edin.": "No strategy received a response. Check your DNS (DoH) settings.",
  "Multisplit (Minimum Yük)": "Multisplit (minimal load)",
  "TTL2 Fake (Klasik)": "TTL2 Fake (classic)",
  "Cihaz": "Device",
  "Zaman aşımı": "Timeout",
  "Cloudflare Aile Koruması (1.1.1.3)": "Cloudflare Family (1.1.1.3)",
  "AdGuard DNS (Reklam & İzleyici Engelli)": "AdGuard DNS (ad and tracker blocking)",
  "Quad9 Güvenlik Odaklı (9.9.9.9)": "Quad9 Security (9.9.9.9)",
  "Mullvad Sıfır Kayıt (Gizlilik)": "Mullvad No-Log (privacy)",
  "Modem Varsayılanı (Otomatik)": "Router default (automatic)",
  "Yok (Modem Varsayılanı)": "None (router default)",
  "[INFO] OPKG üzerinden 'https-dns-proxy' paketi kuruluyor...": "[INFO] Installing https-dns-proxy via OPKG...",
  "[HATA] https-dns-proxy kurulamadı! İnternet ve OPKG bağlantısını kontrol edin.": "[ERROR] Could not install https-dns-proxy. Check internet and OPKG access.",
  "[OK] Gizlilik DNS eklentisi ve https-dns-proxy paketi sistemden kaldırıldı.": "[OK] DNS add-on and https-dns-proxy removed.",
  "[OK] Gizlilik DNS eklentisi devre dışı bırakıldı, modem varsayılan DNS'ine dönüldü.": "[OK] DNS add-on disabled. Router DNS defaults restored.",
  "[OK] Healthy modem sağlık modülü kuruldu ve aktif edildi!": "[OK] Healthy installed and enabled.",
  "[OK] Healthy modülü devre dışı bırakıldı ve kaldırıldı.": "[OK] Healthy disabled and removed.",
  "Çalışıyor": "Running",
  "Profil": "Profile",
  "Yük": "Load",
  "Bağlantı": "Connections",
  "Kayıp": "Drops",
  "Çekirdek • 1d / 5d / 15d": "cores • 1m / 5m / 15m",
  "Boş": "Free",
  "Önbellek": "Cached",
  "Boş Alan": "Free space",
  "Oturum": "sessions",
  "Smart Cihazlara eklendi!": "added to Smart devices.",
  "eklendi!": "added.",
  "silindi.": "removed.",
  "uygulandı!": "applied.",
  "router üzerinden test ediliyor...": "is being tested from the router...",
  "erişilebilir!": "is reachable!",
  "HTTP Kodu": "HTTP status",
  "Yanıt Süresi": "Response time",
  "sn": "s",
  "yanıt vermedi": "did not respond",
  "Sebep": "Reason",
  "Yönlendirme": "Redirect",
  "Skor": "Score",
  "Ort": "Avg",
  "DNS Durumu": "DNS status",
  "için 5 farklı DPI stratejisi test ediliyor (yaklaşık 10-15 sn)...": "— testing five DPI strategies (about 10–15 seconds)...",
  "En Hızlı": "Fastest",
  "Otomatik Uygulandı!": "Applied automatically.",
  "Site • Ort": "sites • Avg",
  "İnternetiniz İçin En İyi": "Best for your connection",
  "Uygulandı!": "Applied.",
  "Sağlıklı (": "Healthy ("
};
const LOG_TEXT = [
  ["Varsayılan yapılandırma hazırlandı (Profil: ", "Default configuration created (profile: "],
  ["Geçiş modu (passthrough) aktif; nfqws2 başlatılmadı.", "Passthrough enabled. nfqws2 was not started."],
  ["HATA: nfqws2 bulunamadı", "ERROR: nfqws2 not found"],
  ["nfqws2 ilk denemede hata verdi", "nfqws2 failed on the first attempt"],
  ["standart parametrelerle deneniyor...", "retrying with the default parameters..."],
  ["HATA: nfqws2 başlatılamadı (Profil: ", "ERROR: Could not start nfqws2 (profile: "],
  ["İnternetin kesilmemesi için firewall kuralları temizleniyor.", "Clearing firewall rules to keep the connection available."],
  ["Özel NFQWS2_OPT hatalı olabilir; güvenli TT Dengeli (tt_fiber_ttl3) profiline dönülüyor...", "Custom NFQWS2_OPT may be invalid. Restoring TT Balanced (tt_fiber_ttl3)..."],
  ["nfqws2 ve firewall kuralları başlatıldı (Profil: ", "Started nfqws2 and applied firewall rules (profile: "],
  [", Filtre: ", ", filter: "],
  ["nfqws2 ve ZPro firewall kuralları durduruldu.", "Stopped nfqws2 and removed ZPro firewall rules."],
  ["Auto-Blockcheck başarılı: ", "Auto-Blockcheck succeeded: "],
  ["Otomatik İSS Optimizasyonu: ", "Automatic ISP optimization: "],
  ["sn) uygulandı.", "s) applied."],
  ["Fabrika varsayılan ayarlarına sıfırlandı.", "Factory defaults restored."],
  ["GitHub üzerinden güncelleme kontrol ediliyor", "Checking for updates on GitHub"],
  ["Güncelleme iptal: ", "Update cancelled: "],
  [" sözdizimi doğrulamasından geçemedi.", " failed syntax validation."],
  ["Güncelleme hatası: ", "Update failed: "],
  [" indirilemedi; mevcut kurulum korundu.", " could not be downloaded. Existing installation preserved."],
  ["Güncelleme doğrulandı ve tamamlandı!", "Update verified and completed."],
  ["nfqws2 durmuş tespit edildi, otomatik yeniden başlatılıyor.", "nfqws2 stopped. Restarting automatically."],
  ["HATA: https-dns-proxy kurulu değil.", "ERROR: https-dns-proxy is not installed."],
  ["Gizlilik DNS başlatıldı: ", "Encrypted DNS started: "],
  ["Gizlilik DNS devre dışı bırakıldı.", "Encrypted DNS disabled."],
  ["Multisplit (Minimum Yük)", "Multisplit (minimal load)"],
  ["TTL2 Fake (Klasik)", "TTL2 Fake (classic)"]
];
// Settings also work for the current page if the browser blocks storage.
const sessionPreferences = new Map();
function readPreference(key) {
  if (sessionPreferences.has(key)) return sessionPreferences.get(key);
  try { return localStorage.getItem(key); } catch { return null; }
}
function savePreference(key, value) {
  sessionPreferences.set(key, value);
  try { localStorage.setItem(key, value); } catch { /* Session only. */ }
}
let language = readPreference('zpro_lang') === 'en' ? 'en' : 'tr';

function t(text) {
  return language === 'en' && Object.prototype.hasOwnProperty.call(ENGLISH, text)
    ? ENGLISH[text] : text;
}

// Values interpolated into translated result markup must stay plain text.
function escapeText(value) {
  return String(value ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

function uptimeText(value) {
  return language === 'en' && value
    ? value.replace(/^(\d+)g (\d+)s (\d+)d$/, '$1d $2h $3m') : value;
}

function serverMessage(text) {
  if (!text || language === 'tr') return text;
  return text.split(/(?=\[(?:INFO|HATA|OK)\] )/).map(line => {
    const msg = line.trim();
    const installed = msg.match(/^\[OK\] (.+) kuruldu ve aktif edildi!$/);
    if (installed && t(msg) === msg) return '[OK] ' + t(installed[1]) + ' installed and enabled.';
    return t(msg).replace(/^\[HATA\] Geçersiz DNS paketi:/, '[ERROR] Invalid DNS package:');
  }).join(' ');
}

function logText(line) {
  if (language === 'tr') return line;
  for (const [source, replacement] of LOG_TEXT) line = line.replace(source, replacement);
  return line;
}

const staticLabels = [];
function collectLabels() {
  const walker = document.createTreeWalker(document.documentElement, NodeFilter.SHOW_TEXT);
  for (let node = walker.nextNode(); node; node = walker.nextNode()) {
    const original = node.data;
    const key = original.trim();
    if (Object.prototype.hasOwnProperty.call(ENGLISH, key)) {
      staticLabels.push(() => { if (node.isConnected) node.data = original.replace(key, t(key)); });
    }
  }
  for (const attribute of ['placeholder', 'title', 'aria-label']) {
    document.querySelectorAll('[' + attribute + ']').forEach(el => {
      const original = el.getAttribute(attribute);
      staticLabels.push(() => el.setAttribute(attribute, t(original)));
    });
  }
}

// Keep the last displayed values. Switching languages must not submit a form,
// rerun a diagnostic, start another timer or overwrite unsaved settings.
const dynamicLabels = new Map();
function bindLabel(el, render, property = 'textContent') {
  const update = () => { el[property] = render(); };
  dynamicLabels.set(el, update);
  update();
}

function applyLanguage() {
  document.documentElement.lang = language;
  const picker = document.getElementById('ui-language');
  if (picker) picker.value = language;
  staticLabels.forEach(update => update());
  dynamicLabels.forEach(update => update());
}

collectLabels();
applyLanguage();
document.getElementById('ui-language')?.addEventListener('change', event => {
  language = event.target.value === 'en' ? 'en' : 'tr';
  savePreference('zpro_lang', language);
  applyLanguage();
  document.getElementById('toast').classList.add('hidden');
  if (logsLoaded) renderLogs();
});

const API = '/cgi-bin/api.cgi';

let currentListType = 'clients';
let currentListItems = [];
let privacyHidden = true;

const PROFILE_NAMES = {
  tt_stream_opt: 'TT Fiber Akıllı Mod',
  tt_fiber_ttl3: 'TT Fiber Dengeli (TTL3)',
  tt_fiber_ttl2: 'Klasik TTL2 Fake',
  tt_aggressive: 'Agresif Mod (Disorder)',
  superonline_fiber: 'Superonline Fiber (TTL6)',
  turknet_gigafiber: 'TurkNet GigaFiber',
  kablonet: 'Kablonet / Türksat',
  vodafone: 'Vodafone Net',
  passthrough: 'Geçiş Modu (Kapalı)',
  custom: 'Özel NFQWS2_OPT'
};

const QUIC_NAMES = {
  tcp_force: 'TCP Öncelikli (HTTP/2)',
  bypass: 'Akıllı QUIC Bypass',
  passthrough: 'Passthrough'
};

const FILTER_NAMES = {
  none: 'Tüm Siteler (Global)',
  autohostlist: 'Akıllı Liste (Auto)',
  hostlist: 'Sadece Liste'
};

function showToast(msg, isErr = false) {
  const t = document.getElementById('toast');
  t.textContent = serverMessage(msg);
  t.style.borderColor = isErr ? '#ef4444' : '#10b981';
  t.classList.remove('hidden');
  setTimeout(() => t.classList.add('hidden'), 3200);
}

async function apiGet(params) {
  const qs = new URLSearchParams({ ...params, _t: Date.now() }).toString();
  const res = await fetch(`${API}?${qs}`, { cache: 'no-store' });
  return res.json();
}

async function apiPost(action, data = {}) {
  const body = new URLSearchParams({ action, ...data }).toString();
  const res = await fetch(`${API}?action=${encodeURIComponent(action)}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body
  });
  return res.json();
}

async function refreshStatus(syncForm = false) {
  try {
    const s = await apiGet({ action: 'status' });
    const pill = document.getElementById('status-pill');
    const stText = document.getElementById('status-text');

    if (s.running) {
      pill.className = 'status-pill online';
      bindLabel(stText, () => `${t('Çalışıyor')} (PID ${s.pid})`);
      bindLabel(document.getElementById('stat-engine'), () => t('Aktif'));
    } else {
      pill.className = 'status-pill offline';
      bindLabel(stText, () => t('Durdu'));
      bindLabel(document.getElementById('stat-engine'), () => t('Durdu'));
    }

    const rssMb = s.nfqws_rss_kb ? `${(s.nfqws_rss_kb / 1024).toFixed(1)} MB` : '-';
    document.getElementById('stat-ver').textContent = `Zapret2 ${s.zapret_version} • RAM: ${rssMb}`;
    document.getElementById('ver-badge').textContent = s.zapret_version || 'v2';
    bindLabel(document.getElementById('stat-quic'), () => t(QUIC_NAMES[s.quic_mode] || s.quic_mode));
    bindLabel(document.getElementById('stat-profile'), () => `${t('Profil')}: ${t(PROFILE_NAMES[s.dpi_profile] || s.dpi_profile)}`);

    const memPct = s.mem_total_mb ? Math.min(100, Math.round((s.mem_used_mb / s.mem_total_mb) * 100)) : 0;
    document.getElementById('stat-mem').textContent = `${s.mem_used_mb} / ${s.mem_total_mb} MB`;
    document.getElementById('mem-bar').style.width = `${memPct}%`;
    bindLabel(document.getElementById('stat-uptime'), () => `${t('Yük')}: ${s.load_avg} • ${uptimeText(s.uptime)}`);

    document.getElementById('stat-wan-big').textContent = s.wan_iface || '-';
    bindLabel(document.getElementById('stat-drops'), () => `${t('Bağlantı')}: ${s.conntrack_count || 0} • ${t('Kayıp')}: ${s.queue_drops}`);

    bindLabel(document.getElementById('active-filter-badge'), () => t(FILTER_NAMES[s.filter_mode] || s.filter_mode));
    bindLabel(document.getElementById('pp-quic'), () => t(s.quic_mode === 'tcp_force' ? 'TCP Zorla' : (s.quic_mode === 'bypass' ? 'UDP Fake' : 'Kapalı')));

    if (s.counts) {
      document.getElementById('cnt-user').textContent = s.counts.user;
      document.getElementById('cnt-auto').textContent = s.counts.auto;
      document.getElementById('cnt-exclude').textContent = s.counts.exclude;
      document.getElementById('cnt-clients').textContent = s.counts.clients;
    }

    if (syncForm) {
      const radio = document.querySelector(`input[name="dpi_profile"][value="${s.dpi_profile}"]`);
      if (radio) radio.checked = true;
      const fRadio = document.querySelector(`input[name="filter_mode_radio"][value="${s.filter_mode || 'none'}"]`);
      if (fRadio) fRadio.checked = true;
      document.getElementById('quic_mode').value = s.quic_mode || 'tcp_force';
      document.getElementById('scope_mode').value = s.scope_mode || 'global';
      document.getElementById('stream_pack').checked = s.stream_pack === '1';
      document.getElementById('ipv6_enabled').checked = s.ipv6_enabled === '1';
      document.getElementById('custom_opt').value = s.custom_opt || '';
      toggleCustomBox();
    }
  } catch (e) {
    bindLabel(document.getElementById('dns-pkg-badge'), () => t('Durum Alınamadı'));
    bindLabel(document.getElementById('dns-sys-val'), () => t('Modem Varsayılanı'));
    bindLabel(document.getElementById('dns-active-val'), () => t('Kapalı'));
    console.error(e);
  }
}

function toggleCustomBox() {
  const checked = document.querySelector('input[name="dpi_profile"]:checked');
  const box = document.getElementById('custom-opt-wrap');
  if (checked && checked.value === 'custom') box.classList.remove('hidden');
  else box.classList.add('hidden');
}

// Tabs
document.querySelectorAll('.tab-btn').forEach(btn => {
  btn.addEventListener('click', () => {
    document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
    document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
    btn.classList.add('active');
    document.getElementById(`tab-${btn.dataset.tab}`).classList.add('active');
    if (btn.dataset.tab === 'plugins') {
      loadDnsStatus();
    }
    if (btn.dataset.tab === 'lists') {
      loadList(currentListType);
    }
    if (btn.dataset.tab === 'healthy') {
      loadHealthy();
    }
    if (btn.dataset.tab === 'logs') loadLogs();
  });
});

document.querySelectorAll('input[name="dpi_profile"]').forEach(r => {
  r.addEventListener('change', toggleCustomBox);
});

async function saveSettings() {
  const prof = document.querySelector('input[name="dpi_profile"]:checked')?.value || 'tt_fiber_ttl3';
  const fmode = document.querySelector('input[name="filter_mode_radio"]:checked')?.value || 'none';
  const payload = {
    dpi_profile: prof,
    quic_mode: document.getElementById('quic_mode').value,
    filter_mode: fmode,
    scope_mode: document.getElementById('scope_mode').value,
    stream_pack: document.getElementById('stream_pack').checked ? '1' : '0',
    ipv6_enabled: document.getElementById('ipv6_enabled').checked ? '1' : '0',
    has_custom: '1',
    custom_opt: document.getElementById('custom_opt').value
  };
  showToast('Ayarlar kaydediliyor, Zapret servisi (nfqws2) yeniden başlatılıyor...');
  const res = await apiPost('save_settings', payload);
  if (res.ok) {
    showToast('Ayarlar kaydedildi ve Zapret servisi yeniden başlatıldı!');
    refreshStatus(false);
  } else {
    showToast('Hata oluştu!', true);
  }
}

document.getElementById('btn-save-settings').addEventListener('click', saveSettings);
document.querySelectorAll('input[name="filter_mode_radio"]').forEach(r => r.addEventListener('change', saveSettings));

// Topbar Actions
document.getElementById('btn-restart').addEventListener('click', async () => {
  showToast('Zapret servisi (nfqws2) yeniden başlatılıyor...');
  await apiPost('service', { cmd: 'restart' });
  setTimeout(() => { showToast('Zapret servisi yeniden başlatıldı!'); refreshStatus(false); }, 1200);
});

document.getElementById('btn-stop').addEventListener('click', async () => {
  await apiPost('service', { cmd: 'stop' });
  showToast('Zapret Pro durduruldu.');
  refreshStatus(false);
});

document.getElementById('btn-reset').addEventListener('click', async () => {
  if (!confirm(t('Tüm ayarlar TT 1000M varsayılanlarına sıfırlansın mı?'))) return;
  showToast('Varsayılan ayarlara sıfırlanıyor...');
  await apiPost('factory_reset');
  setTimeout(() => refreshStatus(true), 1200);
});

document.getElementById('btn-update').addEventListener('click', async () => {
  showToast('GitHub üzerinden güncelleniyor...');
  const res = await apiPost('update');
  if (res.ok) {
    showToast('Güncelleme tamamlandı! Sayfa yenileniyor...');
    setTimeout(() => location.reload(), 1500);
  } else {
    showToast(res.error || 'Güncelleme başarısız.', true);
  }
});

// LAN Device Scanner (On-demand only for privacy)
async function scanLanDevices() {
  const grid = document.getElementById('lan-devices-grid');
  const hideBtn = document.getElementById('btn-hide-lan');
  grid.classList.remove('hidden');
  hideBtn.classList.remove('hidden');
  bindLabel(grid, () => `<div style="color:var(--muted);padding:10px;">${t('Ağ taranıyor...')}</div>`, 'innerHTML');
  try {
    const res = await apiGet({ action: 'lan_devices' });
    const devs = res.devices || [];
    if (!devs.length) {
      bindLabel(grid, () => `<div style="color:var(--muted);padding:10px;">${t('Aktif cihaz bulunamadı.')}</div>`, 'innerHTML');
      return;
    }
    bindLabel(grid, () => devs.map(d => `
      <div class="domain-item">
        <div class="dev-meta">
          <span class="dev-name">${escapeText(d.name === 'Cihaz' ? t('Cihaz') : d.name)}</span>
          <span class="dev-ip">${d.ip} • ${d.mac}</span>
        </div>
        <button class="btn btn-primary-soft btn-xs" onclick="addClientIp('${d.ip}')">${t('+ Ekle')}</button>
      </div>
    `).join(''), 'innerHTML');
  } catch (e) {
    bindLabel(grid, () => `<div style="color:var(--muted);padding:10px;">${t('Tarama başarısız.')}</div>`, 'innerHTML');
  }
}

document.getElementById('btn-hide-lan').addEventListener('click', () => {
  document.getElementById('lan-devices-grid').classList.add('hidden');
  document.getElementById('btn-hide-lan').classList.add('hidden');
});

window.addClientIp = async function(ip) {
  const res = await apiPost('add_list', { type: 'clients', item: ip });
  if (res.ok) {
    showToast(`${ip} ${t('Smart Cihazlara eklendi!')}`);
    if (currentListType === 'clients') loadList('clients');
    refreshStatus(false);
  }
};
document.getElementById('btn-scan-lan').addEventListener('click', scanLanDevices);

// Lists & Privacy
document.querySelectorAll('.subtab-btn').forEach(btn => {
  btn.addEventListener('click', () => {
    document.querySelectorAll('.subtab-btn').forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
    loadList(btn.dataset.list);
  });
});

function updatePrivacyUI() {
  const isSensitive = (currentListType === 'user' || currentListType === 'auto');
  const notice = document.getElementById('list-privacy-notice');
  const container = document.getElementById('list-container');
  const privBtn = document.getElementById('btn-privacy-toggle');

  bindLabel(privBtn, () => t(privacyHidden ? '👁️ Domainleri Göster' : '🙈 Domainleri Gizle'));

  if (isSensitive && privacyHidden) {
    notice.classList.remove('hidden');
    container.classList.add('hidden');
  } else {
    notice.classList.add('hidden');
    container.classList.remove('hidden');
  }
}

document.getElementById('btn-privacy-toggle').addEventListener('click', () => {
  privacyHidden = !privacyHidden;
  updatePrivacyUI();
});
document.getElementById('btn-reveal-list').addEventListener('click', () => {
  privacyHidden = false;
  updatePrivacyUI();
});

async function loadList(type) {
  currentListType = type;
  document.getElementById('btn-clear-auto').classList.toggle('hidden', type !== 'auto');
  updatePrivacyUI();
  const res = await apiGet({ action: 'get_list', type });
  currentListItems = res.items || [];
  renderList();
}

function renderList() {
  const q = document.getElementById('list-search').value.trim().toLowerCase();
  const container = document.getElementById('list-container');
  const filtered = currentListItems.filter(x => x.toLowerCase().includes(q));
  if (!filtered.length) {
    bindLabel(container, () => `<div style="color:var(--muted);padding:12px;">${t('Kayıt bulunamadı.')}</div>`, 'innerHTML');
    return;
  }
  dynamicLabels.delete(container);
  container.innerHTML = filtered.map(item => `
    <div class="domain-item" title="${item.replace(/"/g, '&quot;')}">
      <span>${item}</span>
      <button class="domain-del" onclick="deleteListItem('${item.replace(/'/g, "\\'")}')">&times;</button>
    </div>
  `).join('');
}

document.getElementById('list-search').addEventListener('input', renderList);

document.getElementById('btn-list-add').addEventListener('click', async () => {
  const inp = document.getElementById('list-add-input');
  let item = inp.value.trim();
  if (!item) return;
  // Tam URL yapıştırılırsa sadece domain/IP kısmını temiz şekilde çıkar
  item = item.replace(/^https?:\/\//i, '').split('/')[0].split('?')[0].split(':')[0].trim().toLowerCase();
  if (!item) return;
  const target = currentListType === 'auto' ? 'user' : currentListType;
  const res = await apiPost('add_list', { type: target, item });
  if (res.ok) {
    inp.value = '';
    showToast(`${item} ${t('eklendi!')}`);
    loadList(target);
    refreshStatus(false);
  }
});

window.deleteListItem = async function(item) {
  const res = await apiPost('del_list', { type: currentListType, item });
  if (res.ok) {
    showToast(`${item} ${t('silindi.')}`);
    loadList(currentListType);
    refreshStatus(false);
  }
};

document.getElementById('btn-clear-auto').addEventListener('click', async () => {
  await apiPost('clear_auto');
  showToast('Autohostlist temizlendi.');
  loadList('auto');
  refreshStatus(false);
});

// Live Domain Test & 5-Point Health Check
async function runDomainTest(dom) {
  const out = document.getElementById('test-result');
  out.classList.remove('hidden');
  bindLabel(out, () => `⏳ <strong>${escapeText(dom)}</strong> ${t('router üzerinden test ediliyor...')}`, 'innerHTML');
  const res = await apiGet({ action: 'test_domain', domain: dom });
  if (res.ok) {
    bindLabel(out, () => `✅ <strong>${escapeText(res.domain)}</strong> ${t('erişilebilir!')} <br>
      <span style="color:var(--muted)">DNS IP: ${escapeText(res.dns_ip)} &bull; ${t('HTTP Kodu')}: <b>${res.http_code}</b> &bull; ${t('Yanıt Süresi')}: <b>${res.time_sec} ${t('sn')}</b></span>`, 'innerHTML');
  } else {
    bindLabel(out, () => `❌ <strong>${escapeText(res.domain || dom)}</strong> ${t('yanıt vermedi')} (HTTP ${res.http_code || '000'}). <br>
      <span style="color:#fbbf24">${t('Sebep')}: ${escapeText(t(res.reason || 'Bağlantı kurulamadı.'))}</span><br>
      <span style="color:var(--muted)">DNS IP: ${escapeText(res.dns_ip || '-')}</span>`, 'innerHTML');
  }
}

document.getElementById('btn-run-test').addEventListener('click', () => {
  const dom = document.getElementById('test-domain-input').value.trim();
  if (dom) runDomainTest(dom);
});

document.querySelectorAll('.chip').forEach(c => {
  c.addEventListener('click', () => {
    document.getElementById('test-domain-input').value = c.dataset.dom;
    runDomainTest(c.dataset.dom);
  });
});

document.getElementById('btn-health-check').addEventListener('click', async () => {
  const box = document.getElementById('health-result');
  box.classList.remove('hidden');
  bindLabel(box, () => t('⏳ 7 platform ve DNS tutarlılığı test ediliyor (yaklaşık 5-7 sn)...'), 'innerHTML');
  try {
    const res = await apiGet({ action: 'health_check' });
    const rows = () => (res.results || []).map(r => {
      const codeNum = parseInt(r.code || '0', 10);
      const statusTxt = r.ok ? (codeNum >= 300 && codeNum < 400 ? `${r.code} ${t('Yönlendirme')}` : `${r.code} OK`) : t('Erişilemedi');
      return `
        <div class="health-row">
          <span>${r.ok ? '✅' : '❌'} <strong>${escapeText(r.domain)}</strong> <small style="color:var(--muted)">(${escapeText(r.dns || '-')})</small></span>
          <span style="color:${r.ok ? 'var(--accent)' : '#f87171'};font-weight:600;">${statusTxt} • ${r.time}s</span>
        </div>
      `;
    }).join('');
    bindLabel(box, () => `
      <div class="health-score">${t('Skor')}: ${res.score} / ${res.total} &bull; ${t('Ort')}: ${res.avg_time || '0'}s</div>
      <div style="font-size:0.8rem;color:var(--muted);margin-bottom:10px;">
        ${t('DNS Durumu')}: <strong style="color:${res.dns_ok ? 'var(--accent)' : '#f87171'}">${res.dns_ok ? t('Sağlıklı (') + escapeText(res.dns_sample) + ')' : t('DNS Çözümleme Hatası')}</strong>
      </div>
      ${rows()}
    `, 'innerHTML');
  } catch (e) {
    bindLabel(box, () => t('❌ Sağlık testi çalıştırılırken hata oluştu.'), 'innerHTML');
  }
});

// Logs (Searchable & Color-Coded)
let logsLoaded = false;
let rawLogLines = [];
let logFilter = 'all';

function renderLogs() {
  logsLoaded = true;
  const box = document.getElementById('log-box');
  dynamicLabels.delete(box);
  const q = (document.getElementById('log-search')?.value || '').trim().toLowerCase();
  const filtered = rawLogLines.map(logText).filter(line => {
    const low = line.toLowerCase();
    if (logFilter === 'err' && !low.includes('hata') && !low.includes('error') && !low.includes('fail')) return false;
    if (logFilter === 'dns' && !low.includes('dns')) return false;
    if (logFilter === 'wd' && !low.includes('watchdog')) return false;
    if (q && !low.includes(q)) return false;
    return true;
  });
  if (!filtered.length) {
    box.innerHTML = `<div style="padding:12px;color:var(--muted);">${t('Eşleşen log kaydı bulunamadı.')}</div>`;
    return;
  }
  box.innerHTML = filtered.map(line => {
    const m = line.match(/^\[([^\]]+)\]\s*(.*)$/);
    const ts = m ? m[1] : '';
    const msg = m ? m[2] : line;
    const low = msg.toLowerCase();
    let cls = '';
    if (low.includes('hata') || low.includes('error') || low.includes('fail')) cls = 'log-err';
    else if (low.includes('dns')) cls = 'log-dns';
    else if (low.includes('başlatıldı') || low.includes('tamamlandı') || low.includes('started') || low.includes('completed') || low.includes('ok')) cls = 'log-ok';
    return `<div class="log-row ${cls}">${ts ? `<span class="log-ts">${escapeText(ts)}</span>` : ''}<span class="log-msg">${escapeText(msg)}</span></div>`;
  }).join('');
  box.scrollTop = box.scrollHeight;
}

async function loadLogs() {
  const box = document.getElementById('log-box');
  try {
    const res = await apiGet({ action: 'logs' });
    rawLogLines = res.lines || [];
    renderLogs();
  } catch (e) {
    logsLoaded = false;
    bindLabel(box, () => t('Loglar okunurken hata oluştu.'));
  }
}

document.getElementById('btn-refresh-logs').addEventListener('click', loadLogs);
document.getElementById('log-search').addEventListener('input', renderLogs);
document.querySelectorAll('#log-filters .subtab-btn').forEach(b => {
  b.addEventListener('click', () => {
    document.querySelectorAll('#log-filters .subtab-btn').forEach(x => x.classList.remove('active'));
    b.classList.add('active');
    logFilter = b.dataset.lflt;
    renderLogs();
  });
});
document.getElementById('btn-clear-logs').addEventListener('click', async () => {
  if (!confirm(t('Tüm sistem logları temizlensin mi?'))) return;
  await apiPost('clear_logs');
  rawLogLines = [];
  renderLogs();
  showToast('Loglar temizlendi.');
});

// Theme & Dark/Light Mode Customizer
const THEMES = {
  emerald: { accent: '#10b981', a2: '#06b6d4', soft: 'rgba(16,185,129,0.16)', border: 'rgba(16,185,129,0.55)', glow: 'rgba(16,185,129,0.35)', btnText: '#022c22' },
  ocean:   { accent: '#3b82f6', a2: '#6366f1', soft: 'rgba(59,130,246,0.16)', border: 'rgba(59,130,246,0.55)', glow: 'rgba(59,130,246,0.35)', btnText: '#ffffff' },
  violet:  { accent: '#8b5cf6', a2: '#ec4899', soft: 'rgba(139,92,246,0.16)', border: 'rgba(139,92,246,0.55)', glow: 'rgba(139,92,246,0.38)', btnText: '#ffffff' },
  crimson: { accent: '#f43f5e', a2: '#f97316', soft: 'rgba(244,63,94,0.16)',  border: 'rgba(244,63,94,0.55)',  glow: 'rgba(244,63,94,0.35)',  btnText: '#ffffff' },
  amber:   { accent: '#f59e0b', a2: '#eab308', soft: 'rgba(245,158,11,0.16)', border: 'rgba(245,158,11,0.55)', glow: 'rgba(245,158,11,0.35)', btnText: '#271a00' }
};

function applyTheme(name) {
  const t = THEMES[name] || THEMES.emerald;
  const r = document.documentElement.style;
  r.setProperty('--accent', t.accent);
  r.setProperty('--accent-2', t.a2);
  r.setProperty('--accent-soft', t.soft);
  r.setProperty('--accent-border', t.border);
  r.setProperty('--accent-glow', t.glow);
  r.setProperty('--btn-text', t.btnText);
  document.querySelectorAll('.tdot').forEach(d => d.classList.toggle('active', d.dataset.theme === name));
  savePreference('zpro_theme', name);
}

function applyMode(mode) {
  const isLight = mode === 'light';
  document.documentElement.setAttribute('data-mode', isLight ? 'light' : 'dark');
  const btn = document.getElementById('btn-mode-toggle');
  if (btn) bindLabel(btn, () => t(isLight ? '🌙 Koyu' : '☀️ Açık'));
  savePreference('zpro_mode', isLight ? 'light' : 'dark');
}

document.getElementById('btn-mode-toggle').addEventListener('click', () => {
  const cur = readPreference('zpro_mode') || 'dark';
  applyMode(cur === 'dark' ? 'light' : 'dark');
});

document.querySelectorAll('.tdot').forEach(d => {
  d.addEventListener('click', () => applyTheme(d.dataset.theme));
});
applyMode(readPreference('zpro_mode') || 'dark');
applyTheme(readPreference('zpro_theme') || 'emerald');

// ISP Quick Chips
document.querySelectorAll('.isp-chip').forEach(btn => {
  btn.addEventListener('click', () => {
    const r = document.querySelector(`input[name="dpi_profile"][value="${btn.dataset.prof}"]`);
    if (r) {
      r.checked = true;
      toggleCustomBox();
    showToast(language === 'en' ? `${btn.textContent} selected. Click Save and apply settings to use this profile.` : `${btn.textContent} profili seçildi — Kaydet'e basarak uygulayabilirsiniz.`);
    }
  });
});

// Plugins & Privacy DNS
async function loadDnsStatus() {
  try {
    const s = await apiGet({ action: 'dns_status' });
    bindLabel(document.getElementById('dns-sys-val'), () => t(s.system_dns || 'Modem Varsayılanı'));
    bindLabel(document.getElementById('dns-active-val'), () => t((s.enabled === '1' && s.running) ? s.provider_name : 'Kapalı (Modem Varsayılanı)'));
    bindLabel(document.getElementById('dns-pkg-badge'), () => t(s.pkg_installed ? 'https-dns-proxy Kurulu' : 'Paket Kurulu Değil'));
    if (s.custom_url) document.getElementById('custom-doh-url').value = s.custom_url;

    const isOn = s.enabled === '1';
    document.getElementById('btn-dns-disable').classList.toggle('hidden', !isOn);
    document.getElementById('btn-dns-purge').classList.toggle('hidden', !s.pkg_installed);

    document.querySelectorAll('.plugin-card').forEach(c => {
      const active = isOn && c.dataset.prov === s.provider;
      c.classList.toggle('active', active);
      const b = c.querySelector('.pc-badge');
      if (b) b.classList.toggle('hidden', !active);
    });
  } catch (e) {
    bindLabel(document.getElementById('dns-pkg-badge'), () => t('Durum Alınamadı'));
    bindLabel(document.getElementById('dns-sys-val'), () => t('Modem Varsayılanı'));
    bindLabel(document.getElementById('dns-active-val'), () => t('Kapalı'));
    console.error(e);
  }
}

window.installDnsPlugin = async function(provider) {
  let customUrl = '';
  if (provider === 'custom') {
    customUrl = document.getElementById('custom-doh-url').value.trim();
    if (!customUrl.startsWith('https://')) {
      showToast('Geçerli bir https:// DoH adresi girin!', true);
      return;
    }
  }
  showToast('DNS eklentisi kuruluyor ve etkinleştiriliyor...');
  const res = await apiPost('dns_install', { provider, custom_url: customUrl });
  if (res.ok) {
    showToast(res.msg || 'DNS eklentisi kuruldu!');
    loadDnsStatus();
  } else {
    showToast(res.error || 'Kurulum başarısız!', true);
  }
};

document.getElementById('btn-dns-disable').addEventListener('click', async () => {
  showToast('DNS eklentisi kapatılıyor...');
  await apiPost('dns_remove', { mode: '' });
  loadDnsStatus();
});

document.getElementById('btn-dns-purge').addEventListener('click', async () => {
  if (!confirm(t('https-dns-proxy paketi sistemden tamamen kaldırılsın mı?'))) return;
  showToast('Paket kaldırılıyor...');
  await apiPost('dns_remove', { mode: 'purge' });
  loadDnsStatus();
});

// Healthy Router Monitor + Live SVG Gauges & Charts
let healthyTimer = null;
let healthyLive = true;
let prevWanSample = null;
const histRx = [];
const histTx = [];
const histCpu = [];

function fmtBytes(mbStr) {
  const mb = parseFloat(mbStr) || 0;
  return mb >= 1024 ? `${(mb / 1024).toFixed(2)} GB` : `${mb.toFixed(1)} MB`;
}

function setRing(id, pct) {
  const el = document.getElementById(id);
  if (!el) return;
  const clamped = Math.max(0, Math.min(100, pct));
  el.style.strokeDashoffset = (314 - (314 * clamped) / 100).toFixed(1);
}

function renderSpark(svgId, seriesA, seriesB = null) {
  const svg = document.getElementById(svgId);
  if (!svg || seriesA.length < 1) return;
  const w = 400, h = 100, pad = 6;
  const all = seriesB ? [...seriesA, ...seriesB] : [...seriesA];
  const maxVal = Math.max(1, ...all);

  const makePts = (arr) => {
    if (arr.length === 1) return `0,${h - pad} ${w},${h - pad - ((arr[0] / maxVal) * (h - pad * 2))}`;
    return arr.map((v, i) => {
      const x = (i / (arr.length - 1)) * w;
      const y = h - pad - ((v / maxVal) * (h - pad * 2));
      return `${x.toFixed(1)},${y.toFixed(1)}`;
    }).join(' ');
  };

  const ptsA = makePts(seriesA);
  let html = `<defs><linearGradient id="${svgId}-g" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="var(--accent)" stop-opacity="0.38"/><stop offset="100%" stop-color="var(--accent)" stop-opacity="0.02"/></linearGradient></defs>`;
  html += `<polygon points="0,${h} ${ptsA} ${w},${h}" fill="url(#${svgId}-g)" />`;
  html += `<polyline fill="none" stroke="var(--accent)" stroke-width="2.5" stroke-linejoin="round" points="${ptsA}" />`;

  if (seriesB && seriesB.length) {
    const ptsB = makePts(seriesB);
    html += `<polyline fill="none" stroke="var(--accent-2)" stroke-width="2" stroke-dasharray="4 3" stroke-linejoin="round" points="${ptsB}" />`;
  }
  svg.innerHTML = html;
}

async function loadHealthy() {
  try {
    const h = await apiGet({ action: 'healthy_status' });
    const setup = document.getElementById('healthy-setup-card');
    const dash = document.getElementById('healthy-dashboard');
    if (!h.enabled) {
      setup.classList.remove('hidden');
      dash.classList.add('hidden');
      stopHealthyLoop();
      return;
    }
    setup.classList.add('hidden');
    dash.classList.remove('hidden');

    const cores = h.cpu.cores || 1;
    const cpuPct = Math.min(100, Math.round((parseFloat(h.cpu.load1 || 0) / cores) * 100));
    setRing('g-cpu-ring', cpuPct);
    document.getElementById('g-cpu-pct').textContent = `${cpuPct}%`;
    document.getElementById('h-cpu-load').textContent = `${h.cpu.load1} / ${h.cpu.load5} / ${h.cpu.load15}`;
    bindLabel(document.getElementById('h-cpu-sub'), () => `${cores} ${t('Çekirdek • 1d / 5d / 15d')}`);

    const mPct = h.memory.total_mb ? Math.min(100, Math.round((h.memory.used_mb / h.memory.total_mb) * 100)) : 0;
    setRing('g-mem-ring', mPct);
    document.getElementById('g-mem-pct').textContent = `${mPct}%`;
    document.getElementById('h-mem').textContent = `${h.memory.used_mb} / ${h.memory.total_mb} MB`;
    bindLabel(document.getElementById('h-mem-sub'), () => `${t('Boş')}: ${h.memory.free_mb} MB • ${t('Önbellek')}: ${h.memory.cached_mb} MB`);

    const dPct = Math.min(100, h.disk.pct || 0);
    setRing('g-disk-ring', dPct);
    document.getElementById('g-disk-pct').textContent = `${dPct}%`;
    document.getElementById('h-disk').textContent = `${h.disk.used_mb} / ${h.disk.total_mb} MB`;
    bindLabel(document.getElementById('h-disk-sub'), () => `${t('Boş Alan')}: ${h.disk.free_mb} MB`);

    // Live WAN speed Mbps delta
    const nowMs = Date.now();
    const rxB = Number(h.network.rx_bytes || 0);
    const txB = Number(h.network.tx_bytes || 0);
    let rxMbps = 0, txMbps = 0;
    if (prevWanSample && rxB >= prevWanSample.rx && txB >= prevWanSample.tx) {
      const dt = Math.max(0.5, (nowMs - prevWanSample.ts) / 1000);
      rxMbps = ((rxB - prevWanSample.rx) * 8) / (dt * 1000000);
      txMbps = ((txB - prevWanSample.tx) * 8) / (dt * 1000000);
    }
    prevWanSample = { rx: rxB, tx: txB, ts: nowMs };

    histRx.push(rxMbps); if (histRx.length > 24) histRx.shift();
    histTx.push(txMbps); if (histTx.length > 24) histTx.shift();
    histCpu.push(cpuPct); if (histCpu.length > 24) histCpu.shift();

    document.getElementById('h-speed-live').textContent = `↓ ${rxMbps.toFixed(2)} Mbps • ↑ ${txMbps.toFixed(2)} Mbps`;
    document.getElementById('h-wan-total').textContent = `↓ ${fmtBytes(h.network.rx_mb)} / ↑ ${fmtBytes(h.network.tx_mb)}`;
    renderSpark('chart-wan', histRx, histTx);

    bindLabel(document.getElementById('h-ct-live'), () => `${h.network.conntrack_cur} / ${h.network.conntrack_max} ${t('Oturum')}`);
    renderSpark('chart-cpu', histCpu);

    bindLabel(document.getElementById('h-uptime'), () => uptimeText(h.uptime) || '-');

    if (h.ping) {
      bindLabel(document.getElementById('h-ping'), () => `${t(h.ping.cloudflare)}`);
      bindLabel(document.getElementById('h-ping-badge'), () => `Ping: ${t(h.ping.cloudflare)}`);
      bindLabel(document.getElementById('h-ping-sub'), () => `1.1.1.1: ${t(h.ping.cloudflare)} • 8.8.8.8: ${t(h.ping.google)}`);
    }
    if (h.system) {
      document.getElementById('h-arch').textContent = h.system.arch || '-';
      document.getElementById('h-kernel').textContent = `Kernel: ${h.system.kernel || '-'}`;
    }

    const setSvc = (id, ok, okTxt, noTxt) => {
      const el = document.getElementById(id);
      if (!el) return;
      bindLabel(el, () => ok ? `● ${t(okTxt)}` : `○ ${t(noTxt)}`);
      el.style.color = ok ? 'var(--accent)' : '#f87171';
    };
    setSvc('h-svc-nfq', h.services && h.services.nfqws2, 'Aktif & Koruyor', 'Durdu');
    setSvc('h-svc-web', h.services && h.services.lighttpd, 'Çalışıyor (:8088)', 'Kapalı');
    setSvc('h-svc-dns', h.services && h.services.dns_proxy, 'Şifreli DoH Aktif', 'Varsayılan DNS');

    startHealthyLoop();
  } catch (e) {
    console.error(e);
  }
}

function startHealthyLoop() {
  if (healthyTimer || !healthyLive) return;
  healthyTimer = setInterval(() => {
    const tab = document.getElementById('tab-healthy');
    if (tab && tab.classList.contains('active') && healthyLive && !document.hidden) loadHealthy();
  }, 2000);
}

function stopHealthyLoop() {
  if (healthyTimer) { clearInterval(healthyTimer); healthyTimer = null; }
}

document.getElementById('btn-healthy-live').addEventListener('click', () => {
  healthyLive = !healthyLive;
  bindLabel(document.getElementById('btn-healthy-live'), () => t(healthyLive ? '⏸ Duraklat' : '▶ Canlı'));
  bindLabel(document.getElementById('h-live-badge'), () => t(healthyLive ? 'Canlı (2sn)' : 'Duraklatıldı'));
  if (healthyLive) loadHealthy(); else stopHealthyLoop();
});

document.getElementById('btn-healthy-install').addEventListener('click', async () => {
  showToast('Healthy modülü kuruluyor...');
  const res = await apiPost('healthy_install');
  if (res.ok) {
    showToast('Healthy aktif edildi!');
    loadHealthy();
  } else {
    showToast(res.error || 'Kurulum başarısız!', true);
  }
});

document.getElementById('btn-healthy-remove').addEventListener('click', async () => {
  if (!confirm(t('Healthy modülü devre dışı bırakılsın mı?'))) return;
  await apiPost('healthy_remove');
  showToast('Healthy kaldırıldı.');
  loadHealthy();
});

document.getElementById('btn-healthy-refresh').addEventListener('click', loadHealthy);

// Auto Blockcheck
document.getElementById('btn-auto-bc').addEventListener('click', async () => {
  const dom = (document.getElementById('bc-domain').value || 'discord.com').trim();
  const box = document.getElementById('bc-result');
  box.classList.remove('hidden');
  bindLabel(box, () => `⏳ <strong>${escapeText(dom)}</strong> ${t('için 5 farklı DPI stratejisi test ediliyor (yaklaşık 10-15 sn)...')}`, 'innerHTML');
  try {
    const res = await apiGet({ action: 'auto_blockcheck', domain: dom });
    const rows = () => (res.results || []).map(r => `
      <div class="health-row">
        <span>${r.ok ? '✅' : '❌'} ${escapeText(t(r.name))}</span>
        <span style="color:var(--muted)">HTTP ${r.code} • ${r.time}s</span>
      </div>
    `).join('');
    if (res.ok) {
      bindLabel(box, () => `<div style="color:var(--accent);font-weight:700;margin-bottom:6px;">🏆 ${t('En Hızlı')}: ${escapeText(t(res.best_name))} (${res.best_time}s) — ${t('Otomatik Uygulandı!')}</div>${rows()}`, 'innerHTML');
      showToast(`${t(res.best_name)} ${t('uygulandı!')}`);
      refreshStatus(true);
    } else {
      bindLabel(box, () => `<div style="color:#f87171;font-weight:700;margin-bottom:6px;">❌ ${escapeText(t(res.error || 'Uygun parametre bulunamadı.'))}</div>${rows()}`, 'innerHTML');
    }
  } catch (e) {
    bindLabel(box, () => t('❌ Blockcheck çalıştırılırken bağlantı hatası oluştu.'), 'innerHTML');
  }
});

document.getElementById('btn-auto-isp').addEventListener('click', async () => {
  const box = document.getElementById('bc-result');
  box.classList.remove('hidden');
  bindLabel(box, () => t('⏳ İnternet hattınız için çoklu platform testi yapılıyor (Discord, Kick, Twitch, Roblox — ~15 sn)...'), 'innerHTML');
  try {
    const res = await apiGet({ action: 'auto_isp' });
    const rows = () => (res.results || []).map(r => `
      <div class="health-row">
        <span>${r.hits > 0 ? '✅' : '❌'} ${escapeText(t(r.name))}</span>
        <span style="color:var(--muted)">${r.hits}/4 ${t('Site • Ort')}: ${r.avg}s</span>
      </div>
    `).join('');
    if (res.ok) {
      bindLabel(box, () => `<div style="color:var(--accent);font-weight:700;margin-bottom:6px;">🏆 ${t('İnternetiniz İçin En İyi')}: ${escapeText(t(res.best_name))} (${res.best_score}/4, ${res.best_avg}s) — ${t('Uygulandı!')}</div>${rows()}`, 'innerHTML');
      showToast(`${t(res.best_name)} ${t('uygulandı!')}`);
      refreshStatus(true);
    } else {
      bindLabel(box, () => `<div style="color:#f87171;font-weight:700;margin-bottom:6px;">❌ ${escapeText(t(res.error || 'Uygun strateji bulunamadı.'))}</div>${rows()}`, 'innerHTML');
    }
  } catch (e) {
    bindLabel(box, () => t('❌ Test sırasında bağlantı hatası oluştu.'), 'innerHTML');
  }
});

// Init
refreshStatus(true);
setInterval(() => { if (!document.hidden) refreshStatus(false); }, 10000);
