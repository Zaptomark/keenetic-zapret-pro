const API = '/cgi-bin/api.cgi';

let currentListType = 'clients';
let currentListItems = [];
let privacyHidden = true;

const PROFILE_NAMES = {
  tt_stream_opt: 'TT Fiber Akıllı Mod',
  tt_fiber_ttl3: 'TT Fiber Dengeli (AutoTTL)',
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
  t.textContent = msg;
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
      stText.textContent = `Çalışıyor (PID ${s.pid})`;
      document.getElementById('stat-engine').textContent = 'Aktif';
    } else {
      pill.className = 'status-pill offline';
      stText.textContent = 'Durdu';
      document.getElementById('stat-engine').textContent = 'Durdu';
    }

    const rssMb = s.nfqws_rss_kb ? `${(s.nfqws_rss_kb / 1024).toFixed(1)} MB` : '-';
    document.getElementById('stat-ver').textContent = `Zapret2 ${s.zapret_version} • RAM: ${rssMb}`;
    document.getElementById('ver-badge').textContent = s.zapret_version || 'v2';
    document.getElementById('stat-quic').textContent = QUIC_NAMES[s.quic_mode] || s.quic_mode;
    document.getElementById('stat-profile').textContent = `Profil: ${PROFILE_NAMES[s.dpi_profile] || s.dpi_profile}`;

    const memPct = s.mem_total_mb ? Math.min(100, Math.round((s.mem_used_mb / s.mem_total_mb) * 100)) : 0;
    document.getElementById('stat-mem').textContent = `${s.mem_used_mb} / ${s.mem_total_mb} MB`;
    document.getElementById('mem-bar').style.width = `${memPct}%`;
    document.getElementById('stat-uptime').textContent = `Yük: ${s.load_avg} • ${s.uptime}`;

    document.getElementById('stat-wan-big').textContent = s.wan_iface || '-';
    document.getElementById('stat-drops').textContent = `Bağlantı: ${s.conntrack_count || 0} • Kayıp: ${s.queue_drops}`;

    document.getElementById('active-filter-badge').textContent = FILTER_NAMES[s.filter_mode] || s.filter_mode;
    document.getElementById('pp-quic').textContent = s.quic_mode === 'tcp_force' ? 'TCP Zorla' : (s.quic_mode === 'bypass' ? 'UDP Fake' : 'Kapalı');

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
    document.getElementById('dns-pkg-badge').textContent = 'Durum Alınamadı';
    document.getElementById('dns-sys-val').textContent = 'Modem Varsayılanı';
    document.getElementById('dns-active-val').textContent = 'Kapalı';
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
  if (!confirm('Tüm ayarlar TT 1000M varsayılanlarına sıfırlansın mı?')) return;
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
  grid.innerHTML = '<div style="color:var(--muted);padding:10px;">Ağ taranıyor...</div>';
  try {
    const res = await apiGet({ action: 'lan_devices' });
    const devs = res.devices || [];
    if (!devs.length) {
      grid.innerHTML = '<div style="color:var(--muted);padding:10px;">Aktif cihaz bulunamadı.</div>';
      return;
    }
    grid.innerHTML = devs.map(d => `
      <div class="domain-item">
        <div class="dev-meta">
          <span class="dev-name">${d.name}</span>
          <span class="dev-ip">${d.ip} • ${d.mac}</span>
        </div>
        <button class="btn btn-primary-soft btn-xs" onclick="addClientIp('${d.ip}')">+ Ekle</button>
      </div>
    `).join('');
  } catch (e) {
    grid.innerHTML = '<div style="color:var(--muted);padding:10px;">Tarama başarısız.</div>';
  }
}

document.getElementById('btn-hide-lan').addEventListener('click', () => {
  document.getElementById('lan-devices-grid').classList.add('hidden');
  document.getElementById('btn-hide-lan').classList.add('hidden');
});

window.addClientIp = async function(ip) {
  const res = await apiPost('add_list', { type: 'clients', item: ip });
  if (res.ok) {
    showToast(`${ip} Smart Cihazlara eklendi!`);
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

  privBtn.textContent = privacyHidden ? '👁️ Domainleri Göster' : '🙈 Domainleri Gizle';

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
    container.innerHTML = '<div style="color:var(--muted);padding:12px;">Kayıt bulunamadı.</div>';
    return;
  }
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
    showToast(`${item} eklendi!`);
    loadList(target);
    refreshStatus(false);
  }
});

window.deleteListItem = async function(item) {
  const res = await apiPost('del_list', { type: currentListType, item });
  if (res.ok) {
    showToast(`${item} silindi.`);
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
  out.innerHTML = `⏳ <strong>${dom}</strong> router üzerinden test ediliyor...`;
  const res = await apiGet({ action: 'test_domain', domain: dom });
  if (res.ok) {
    out.innerHTML = `✅ <strong>${res.domain}</strong> erişilebilir! <br>
      <span style="color:var(--muted)">DNS IP: ${res.dns_ip} &bull; HTTP Kodu: <b>${res.http_code}</b> &bull; Yanıt Süresi: <b>${res.time_sec} sn</b></span>`;
  } else {
    out.innerHTML = `❌ <strong>${res.domain || dom}</strong> yanıt vermedi (HTTP ${res.http_code || '000'}). <br>
      <span style="color:#fbbf24">Sebep: ${res.reason || 'Bağlantı kurulamadı.'}</span><br>
      <span style="color:var(--muted)">DNS IP: ${res.dns_ip || '-'}</span>`;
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
  box.innerHTML = '⏳ 7 platform ve DNS tutarlılığı test ediliyor (yaklaşık 5-7 sn)...';
  try {
    const res = await apiGet({ action: 'health_check' });
    const rows = (res.results || []).map(r => {
      const codeNum = parseInt(r.code || '0', 10);
      const statusTxt = r.ok ? (codeNum >= 300 && codeNum < 400 ? `${r.code} Yönlendirme` : `${r.code} OK`) : 'Erişilemedi';
      return `
        <div class="health-row">
          <span>${r.ok ? '✅' : '❌'} <strong>${r.domain}</strong> <small style="color:var(--muted)">(${r.dns || '-'})</small></span>
          <span style="color:${r.ok ? 'var(--accent)' : '#f87171'};font-weight:600;">${statusTxt} • ${r.time}s</span>
        </div>
      `;
    }).join('');
    box.innerHTML = `
      <div class="health-score">Skor: ${res.score} / ${res.total} &bull; Ort: ${res.avg_time || '0'}s</div>
      <div style="font-size:0.8rem;color:var(--muted);margin-bottom:10px;">
        DNS Durumu: <strong style="color:${res.dns_ok ? 'var(--accent)' : '#f87171'}">${res.dns_ok ? 'Sağlıklı (' + res.dns_sample + ')' : 'DNS Çözümleme Hatası'}</strong>
      </div>
      ${rows}
    `;
  } catch (e) {
    box.innerHTML = '❌ Sağlık testi çalıştırılırken hata oluştu.';
  }
});

// Logs (Searchable & Color-Coded)
let rawLogLines = [];
let logFilter = 'all';

function renderLogs() {
  const box = document.getElementById('log-box');
  const q = (document.getElementById('log-search')?.value || '').trim().toLowerCase();
  const filtered = rawLogLines.filter(line => {
    const low = line.toLowerCase();
    if (logFilter === 'err' && !low.includes('hata') && !low.includes('error') && !low.includes('fail')) return false;
    if (logFilter === 'dns' && !low.includes('dns')) return false;
    if (logFilter === 'wd' && !low.includes('watchdog')) return false;
    if (q && !low.includes(q)) return false;
    return true;
  });
  if (!filtered.length) {
    box.innerHTML = '<div style="padding:12px;color:var(--muted);">Eşleşen log kaydı bulunamadı.</div>';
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
    else if (low.includes('başlatıldı') || low.includes('tamamlandı') || low.includes('ok')) cls = 'log-ok';
    const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
    return `<div class="log-row ${cls}">${ts ? `<span class="log-ts">${esc(ts)}</span>` : ''}<span class="log-msg">${esc(msg)}</span></div>`;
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
    box.textContent = 'Loglar okunurken hata oluştu.';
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
  if (!confirm('Tüm sistem logları temizlensin mi?')) return;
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
  localStorage.setItem('zpro_theme', name);
}

function applyMode(mode) {
  const isLight = mode === 'light';
  document.documentElement.setAttribute('data-mode', isLight ? 'light' : 'dark');
  const btn = document.getElementById('btn-mode-toggle');
  if (btn) btn.textContent = isLight ? '🌙 Koyu' : '☀️ Açık';
  localStorage.setItem('zpro_mode', isLight ? 'light' : 'dark');
}

document.getElementById('btn-mode-toggle').addEventListener('click', () => {
  const cur = localStorage.getItem('zpro_mode') || 'dark';
  applyMode(cur === 'dark' ? 'light' : 'dark');
});

document.querySelectorAll('.tdot').forEach(d => {
  d.addEventListener('click', () => applyTheme(d.dataset.theme));
});
applyMode(localStorage.getItem('zpro_mode') || 'dark');
applyTheme(localStorage.getItem('zpro_theme') || 'emerald');

// ISP Quick Chips
document.querySelectorAll('.isp-chip').forEach(btn => {
  btn.addEventListener('click', () => {
    const r = document.querySelector(`input[name="dpi_profile"][value="${btn.dataset.prof}"]`);
    if (r) {
      r.checked = true;
      toggleCustomBox();
      showToast(`${btn.textContent} profili seçildi — Kaydet'e basarak uygulayabilirsiniz.`);
    }
  });
});

// Plugins & Privacy DNS
async function loadDnsStatus() {
  try {
    const s = await apiGet({ action: 'dns_status' });
    document.getElementById('dns-sys-val').textContent = s.system_dns || 'Modem Varsayılanı';
    document.getElementById('dns-active-val').textContent = (s.enabled === '1' && s.running) ? s.provider_name : 'Kapalı (Modem Varsayılanı)';
    document.getElementById('dns-pkg-badge').textContent = s.pkg_installed ? 'https-dns-proxy Kurulu' : 'Paket Kurulu Değil';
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
    document.getElementById('dns-pkg-badge').textContent = 'Durum Alınamadı';
    document.getElementById('dns-sys-val').textContent = 'Modem Varsayılanı';
    document.getElementById('dns-active-val').textContent = 'Kapalı';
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
  if (!confirm('https-dns-proxy paketi sistemden tamamen kaldırılsın mı?')) return;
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
    document.getElementById('h-cpu-sub').textContent = `${cores} Çekirdek • 1d / 5d / 15d`;

    const mPct = h.memory.total_mb ? Math.min(100, Math.round((h.memory.used_mb / h.memory.total_mb) * 100)) : 0;
    setRing('g-mem-ring', mPct);
    document.getElementById('g-mem-pct').textContent = `${mPct}%`;
    document.getElementById('h-mem').textContent = `${h.memory.used_mb} / ${h.memory.total_mb} MB`;
    document.getElementById('h-mem-sub').textContent = `Boş: ${h.memory.free_mb} MB • Önbellek: ${h.memory.cached_mb} MB`;

    const dPct = Math.min(100, h.disk.pct || 0);
    setRing('g-disk-ring', dPct);
    document.getElementById('g-disk-pct').textContent = `${dPct}%`;
    document.getElementById('h-disk').textContent = `${h.disk.used_mb} / ${h.disk.total_mb} MB`;
    document.getElementById('h-disk-sub').textContent = `Boş Alan: ${h.disk.free_mb} MB`;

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

    document.getElementById('h-ct-live').textContent = `${h.network.conntrack_cur} / ${h.network.conntrack_max} Oturum`;
    renderSpark('chart-cpu', histCpu);

    document.getElementById('h-uptime').textContent = h.uptime || '-';

    if (h.ping) {
      document.getElementById('h-ping').textContent = `${h.ping.cloudflare}`;
      document.getElementById('h-ping-badge').textContent = `Ping: ${h.ping.cloudflare}`;
      document.getElementById('h-ping-sub').textContent = `1.1.1.1: ${h.ping.cloudflare} • 8.8.8.8: ${h.ping.google}`;
    }
    if (h.system) {
      document.getElementById('h-arch').textContent = h.system.arch || '-';
      document.getElementById('h-kernel').textContent = `Kernel: ${h.system.kernel || '-'}`;
    }

    const setSvc = (id, ok, okTxt, noTxt) => {
      const el = document.getElementById(id);
      if (!el) return;
      el.textContent = ok ? `● ${okTxt}` : `○ ${noTxt}`;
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
  document.getElementById('btn-healthy-live').textContent = healthyLive ? '⏸ Duraklat' : '▶ Canlı';
  document.getElementById('h-live-badge').textContent = healthyLive ? 'Canlı (3sn)' : 'Duraklatıldı';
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
  if (!confirm('Healthy modülü devre dışı bırakılsın mı?')) return;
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
  box.innerHTML = `⏳ <strong>${dom}</strong> için 5 farklı DPI stratejisi test ediliyor (yaklaşık 10-15 sn)...`;
  try {
    const res = await apiGet({ action: 'auto_blockcheck', domain: dom });
    const rows = (res.results || []).map(r => `
      <div class="health-row">
        <span>${r.ok ? '✅' : '❌'} ${r.name}</span>
        <span style="color:var(--muted)">HTTP ${r.code} • ${r.time}s</span>
      </div>
    `).join('');
    if (res.ok) {
      box.innerHTML = `<div style="color:var(--accent);font-weight:700;margin-bottom:6px;">🏆 En Hızlı: ${res.best_name} (${res.best_time}s) — Otomatik Uygulandı!</div>${rows}`;
      showToast(`${res.best_name} uygulandı!`);
      refreshStatus(true);
    } else {
      box.innerHTML = `<div style="color:#f87171;font-weight:700;margin-bottom:6px;">❌ ${res.error || 'Uygun parametre bulunamadı.'}</div>${rows}`;
    }
  } catch (e) {
    box.innerHTML = '❌ Blockcheck çalıştırılırken bağlantı hatası oluştu.';
  }
});

document.getElementById('btn-auto-isp').addEventListener('click', async () => {
  const box = document.getElementById('bc-result');
  box.classList.remove('hidden');
  box.innerHTML = '⏳ İnternet hattınız için çoklu platform testi yapılıyor (Discord, Kick, Twitch, Roblox — ~15 sn)...';
  try {
    const res = await apiGet({ action: 'auto_isp' });
    const rows = (res.results || []).map(r => `
      <div class="health-row">
        <span>${r.hits > 0 ? '✅' : '❌'} ${r.name}</span>
        <span style="color:var(--muted)">${r.hits}/4 Site • Ort: ${r.avg}s</span>
      </div>
    `).join('');
    if (res.ok) {
      box.innerHTML = `<div style="color:var(--accent);font-weight:700;margin-bottom:6px;">🏆 İnternetiniz İçin En İyi: ${res.best_name} (${res.best_score}/4, ${res.best_avg}s) — Uygulandı!</div>${rows}`;
      showToast(`${res.best_name} uygulandı!`);
      refreshStatus(true);
    } else {
      box.innerHTML = `<div style="color:#f87171;font-weight:700;margin-bottom:6px;">❌ ${res.error || 'Uygun strateji bulunamadı.'}</div>${rows}`;
    }
  } catch (e) {
    box.innerHTML = '❌ Test sırasında bağlantı hatası oluştu.';
  }
});

// Init
refreshStatus(true);
setInterval(() => { if (!document.hidden) refreshStatus(false); }, 10000);
