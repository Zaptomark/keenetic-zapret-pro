# Keenetic Zapret Pro (ZPro)

[Türkçe](README.md) · **English**

[![Platform](https://img.shields.io/badge/Platform-Keenetic%20OS-1f6feb?style=for-the-badge)](https://keenetic.com/)
[![Entware](https://img.shields.io/badge/Environment-Entware%20%2F%20OPKG-orange?style=for-the-badge)](docs/opkg_setup.en.md)
![Engine](https://img.shields.io/badge/Engine-Zapret2%20(nfqws2)-10b981?style=for-the-badge)
[![Interface](https://img.shields.io/badge/UI-Web%20Panel%20%2B%20CLI-06b6d4?style=for-the-badge)](#screenshots)
<br>
[![OPKG setup](https://img.shields.io/badge/Guide-OPKG%20setup-success?style=for-the-badge)](docs/opkg_setup.en.md)
[![Installation](https://img.shields.io/badge/Guide-Installation-blue?style=for-the-badge)](#installation)
[![DNS guide](https://img.shields.io/badge/Keenetic-DoH%20%2F%20DoT-2CA5E0?style=for-the-badge)](https://support.keenetic.com/hero-dsl/kn-2410/en/25049-dot-and-doh-proxy-servers-for-dns-requests-encryption.html)
[![Troubleshooting](https://img.shields.io/badge/Help-Troubleshooting-8b5cf6?style=for-the-badge)](#troubleshooting)

ZPro runs on a Keenetic router. Use the **web panel** on your phone or computer to manage Zapret2, choose a DNS provider and monitor the router. You can also manage ZPro over SSH with the **`zpro` terminal menu**. Once installed, ZPro runs independently of your computer.

### Language

Turkish is the default. At the first **Dil / Language** prompt, enter **2** for English. The screenshots below show the Turkish interface.

- **Terminal** — Run `zpro`, press **L** and then **Enter**. Choose `1` for Turkish, `2` for English or `0` to go back. The router remembers your choice.
- **Web panel** — Select **English** from the 🌐 **Dil / Language** menu in the top bar. Each browser remembers its own choice. Switching languages keeps unsaved settings and does not restart the service. Refresh the panel after upgrading an existing installation.

### Quick install

Already have [Entware](docs/opkg_setup.en.md) and `curl`? Run this in the router’s shell after `exec sh`. For a first installation, [start here](#installation).

> **Before you install** — Review the [installer](install.sh) and back up your settings. The script can stop running lighttpd and Zapret2 services. Installing the web panel replaces the existing lighttpd configuration.

```sh
curl -sL https://raw.githubusercontent.com/Zaptomark/keenetic-zapret-pro/main/install.sh | sh
```

[Installer prompts](#installer-prompts) · [Open the web panel](#4-open-the-panel-and-choose-dns)

---

## Setup at a glance

```mermaid
flowchart LR
    A["1. Set up Entware"] --> B["2. Connect over SSH"]
    B --> C["3. Run the installer"]
    C --> D["4. Choose a DNS provider"]
```

---

## Screenshots

### Web panel

<img src="docs/images/webui-panel.jpg" width="840" alt="ZPro dashboard with service status and controls">

### ISP profiles and automatic Blockcheck

<img src="docs/images/webui-profiles.jpg" width="840" alt="Internet provider profiles and automatic connection tests">

### Healthy — live router metrics

<img src="docs/images/healthy-live.jpg" width="840" alt="Healthy charts for router resources, throughput and latency">

### Seven system checks including DNS over HTTPS

<img src="docs/images/checkup-7of7.jpg" width="840" alt="Seven diagnostic checks including DNS over HTTPS">

### System logs

<img src="docs/images/logs-rich.jpg" width="840" alt="Detailed ZPro system log viewer">

### Terminal menu with `zpro`

<img src="docs/images/cli-menu.png" width="620" alt="The zpro terminal menu in PuTTY">

---

## Features

| Feature | What you can do |
| --- | --- |
| ISP profiles | Start with a preset for Türk Telekom, Superonline, TurkNet, Kablonet or Vodafone. Results depend on your connection. |
| Automatic testing | Compare settings for a single domain or test several services on your line. |
| Encrypted DNS | Choose Cloudflare, AdGuard DNS, Quad9 or Mullvad from the web panel. |
| Healthy (optional) | Track CPU, memory, storage, network traffic and latency. Healthy can restart a stopped service. |
| Appearance | Switch between light and dark mode and choose from five color palettes. |
| Local access | Open the panel on a phone or computer on your trusted home network. |

---

## Installation

### What you need

- A **Keenetic router with OPKG support** and enough space for Entware. Some models offer internal storage. Others need an **ext4 USB drive**. Check your exact hardware revision in the [OPKG guide](docs/opkg_setup.en.md). ZPro targets Keenetic routers only.
- Administrator access to the router, an internet connection and an SSH client such as [PuTTY](https://www.putty.org/).
- Your router’s LAN address. The examples use `192.168.1.1`. Substitute your address throughout if it differs.

### 1. Set up Entware

1. Open `http://192.168.1.1` from your home network and sign in.
2. Under **General system settings**, open **Component options**. Enable **Open Package support** (OPKG), apply the change and wait for the router to restart.
3. Open **OPKG package manager** and select your storage. Follow the [Entware setup guide](docs/opkg_setup.en.md) for your storage type.
4. Under **Users and access**, check that your administrator account can use SSH. Menu names vary by firmware.

### 2. Connect with PuTTY

1. Enter the router’s LAN address under **Host Name (or IP address)**. Select **SSH**, use the configured Keenetic SSH port (normally `22`) and click **Open**.
2. On the first connection, verify the host key belongs to your router before accepting it.
3. At `login as:`, enter your administrator username (usually `admin`). Enter the router password when prompted. PuTTY hides the characters as you type.
4. At the Keenetic `(config)>` prompt, enter the following command.

   ```text
   exec sh
   ```

5. In the shell, run `command -v opkg` and `command -v curl`. Both should print a path. If either is missing, [check Entware first](docs/opkg_setup.en.md#verify-the-shell).

### 3. Run the installer

Read the [quick install warning](#quick-install) first. Paste the following line into the **router shell** (right-click in PuTTY) and press **Enter**. This downloads and runs the installer from the repository’s main branch.

```sh
curl -sL https://raw.githubusercontent.com/Zaptomark/keenetic-zapret-pro/main/install.sh | sh
```

#### Installer prompts

| On screen | What to enter |
| --- | --- |
| **Dil / Language** | Choose `1` for Türkçe or `2` for English. Press **Enter** to keep the default shown. |
| **Select your internet provider** | `1` Türk Telekom, `2` Superonline, `3` TurkNet, `4` Kablonet or `5` Vodafone. The default is Türk Telekom. There is no dedicated preset for other providers. |
| **Select filtering mode** | `1` Global applies to all sites, `2` Autohostlist learns domains automatically, `3` Hostlist applies only to domains you list. |
| **Install the web panel (port 8088)?** | Press **Enter** or type `Y` for yes. Type `N` for terminal only. |

Wait for **INSTALLATION COMPLETE!**. Note the panel URL printed by the installer. Type `zpro` in the shell to open the terminal menu.

### 4. Open the panel and choose DNS

1. On the same trusted network, open the address printed at installation, typically `http://192.168.1.1:8088`. For a terminal-only installation, use option `4` in the `zpro` main menu instead.
2. Select **English** in the language menu, then open **Add-ons & DNS**.
3. Choose a provider, such as **Cloudflare DoH** or **AdGuard DNS** for ad filtering. Select **Install and activate**.
4. If the router already uses DNS filters such as SafeDNS, SkyDNS or Yandex.DNS, check for conflicting settings. Keep any filtering policies your network requires.

---

## Troubleshooting

**Why is the password prompt blank?**

PuTTY hides your input, including asterisks. Type the password and press **Enter**.

**Why won’t the web panel open?**

Check that you installed the web panel and that your device is on the router’s trusted LAN. Use the actual router address and panel port. For example, if the router is at `192.168.2.1`, try `http://192.168.2.1:8088`.

**Some sites or streams are slow or unavailable. What can I check?**

Check the active provider under **Add-ons & DNS**. Under **Optimization & filtering**, choose **Find settings for my connection** to run the connection tests.

**How do I update ZPro?**

Click **Update** in the upper right of the panel. Alternatively, run `zpro` and choose `9` from the **main menu**. Confirm the update.

**How do I remove ZPro?**

Back up any settings you want to keep. Run `zpro`, choose `11` from the **main menu** and confirm removal.

---

## Further reading

- [ZPro guide to setting up OPKG and Entware](docs/opkg_setup.en.md)
- [Keenetic manual — OPKG](https://support.keenetic.com/titan/kn-1812/en/18481-opkg.html)
- [Keenetic manual — Entware on internal storage](https://support.keenetic.com/hero/kn-1013/en/18482-installing-opkg-entware-in-the-router-s-internal-memory.html)
- [Keenetic manual — Entware on a USB drive](https://support.keenetic.com/titan/kn-1812/en/20980-installing-the-entware-repository-on-a-usb-drive.html)
- [Keenetic manual — DNS over HTTPS and DNS over TLS](https://support.keenetic.com/hero-dsl/kn-2410/en/25049-dot-and-doh-proxy-servers-for-dns-requests-encryption.html)

## Security, privacy and responsible use

- **Keep the panel on a trusted LAN.** It provides administrative controls over HTTP. Block access from guest networks and never forward the panel port (default `8088`) to the internet.
- **Local data.** ZPro keeps its configuration, device lists and application logs on the router under `/opt/zapret-pro`. Installation and updates contact external package sources. DNS queries go to the provider you select. Review logs for private details before sharing them.
- **Authorized use.** Only use ZPro on networks you own or have permission to manage. Follow local laws and your network’s policies.
