# Setting up OPKG and Entware on a Keenetic router

[Türkçe](opkg_kurulumu.md) · **English** · [Back to ZPro installation](../README.en.md#installation)

ZPro uses the Entware environment mounted at `/opt` on the router. Enabling the OPKG component makes the package manager available in KeeneticOS. You also need to install Entware on the selected drive.

If Entware is already installed, [verify the shell](#verify-the-shell) before changing anything.

## 1. Choose storage

| What your router offers | Where to install Entware |
| --- | --- |
| **Internal storage** appears in the OPKG drive list | Use it if there is enough free space for Entware, ZPro and the optional packages you want. |
| A compatible USB port and OPKG support | Use an ext4 USB drive. Allow 1–2 GB of free space as a practical starting point. Back up the drive before formatting it. Formatting erases its contents. |
| Neither option | This setup requires OPKG and compatible storage. Check the manual for your exact model and hardware revision. |

## 2. Enable the components

1. Connect to your router’s LAN and open the administration page, usually `http://192.168.1.1`.
2. Go to **General system settings → Component options**. Menu labels can vary by KeeneticOS version.
3. Enable **Open Package support** (OPKG). For an ext4 USB drive, enable the **Ext filesystem** component as well. Check that the router’s SSH server is installed.
4. Save the changes and wait for the router to restart. Reconnect to the administration page.

See [Keenetic’s OPKG instructions](https://support.keenetic.com/titan/kn-1812/en/18481-opkg.html) for the component list.

## 3. Install Entware

1. Open **OPKG package manager**. Select the drive and check that your administrator account has access to OPKG services.
2. Follow the Keenetic installation instructions for your storage type. Use the installer for your router’s processor architecture. The linked manuals show specific models, so check yours before copying commands.

   - [Install Entware on internal storage](https://support.keenetic.com/hero/kn-1013/en/18482-installing-opkg-entware-in-the-router-s-internal-memory.html)
   - [Install Entware on a USB drive](https://support.keenetic.com/titan/kn-1812/en/20980-installing-the-entware-repository-on-a-usb-drive.html)

3. Check the router’s **System log** for the installation result. Leave the USB drive connected if it contains Entware.

## 4. Connect over SSH

In **Users and access**, check that your administrator account has SSH access. Connect to the Keenetic command line with PuTTY using the router’s LAN address and configured SSH port (normally `22`). Verify the host key before accepting it, then sign in with your router administrator credentials.

At the `(config)>` prompt, run the following command. [KeeneticOS 5.2 and later](https://support.keenetic.com/hero/kn-1013/en/18482-installing-opkg-entware-in-the-router-s-internal-memory.html) require full administrator rights for this step.

```text
exec sh
```

### Verify the shell

From the router shell, run these checks.

```sh
command -v opkg
command -v curl
df -h /opt
```

- **Both commands print paths and the drive has free space.** You can [continue with the ZPro installer](../README.en.md#3-run-the-installer).
- **`opkg` is missing.** Check the selected drive and the Entware installation log. Reconnect after the drive has mounted.
- **Only `curl` is missing.** With Entware working, run `opkg update && opkg install curl ca-bundle`, then repeat the checks.

## 5. Check the router settings

- **USB storage.** Use ext4 for Linux file permissions and keep the drive attached.
- **DNS.** If you use built-in filtering such as SafeDNS, SkyDNS or Yandex.DNS, check for conflicts before changing providers. Keep required protections in place. See [Keenetic’s encrypted DNS guide](https://support.keenetic.com/hero-dsl/kn-2410/en/25049-dot-and-doh-proxy-servers-for-dns-requests-encryption.html).
- **IPv6.** If your ISP does not provide IPv6, leave ZPro’s **IPv6 Desteği** (IPv6 support) off.
- **Startup.** Check the OPKG startup script setting. A typical Entware installation uses `/opt/etc/init.d/rc.unslung` to start services after a reboot.

[Return to the ZPro installation guide](../README.en.md#installation)
