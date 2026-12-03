<p align="center">
  <img src="Resources/AppIcon.png" width="128" height="128" alt="Network Scanner app icon">
</p>

<h1 align="center">Network Scanner</h1>

<p align="center">See every device on your network, what it is and what it offers, and the Wi-Fi networks around you.</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshot-dark.png">
    <img src="docs/screenshot-light.png" width="760" alt="Network Scanner with a sample home network's devices in the sidebar and a Mac mini's overview on the right">
  </picture>
</p>

## Features

- **Finds every device** on your network: computers, phones, printers, TVs, smart-home gear and more
- **Tells you what each one is:** its name, maker, model and addresses, with a picture of each Apple product
- **Port scan:** see which services a device offers, and open its web page, file sharing, screen sharing or SSH in one click
- **Wi-Fi scan:** nearby Wi-Fi networks with their signal, channel and security, a channel chart and details of your own connection
- **Wake-on-LAN:** turn on a sleeping computer or network drive
- **UniFi:** open a UniFi gateway, switch or access point straight in UniFi Network
- **Updates itself** when a new version comes out
- In English, Spanish, French, German, Italian, Portuguese, Japanese and Chinese

## Install

1. Download the latest **Network-Scanner-x.y.z.dmg** from [Releases](https://github.com/advandz/network-scanner-app/releases).
2. Open it and drag **Network Scanner** onto **Applications**.
3. Open **Network Scanner** from your Applications folder. If macOS won't open it, see [macOS Gatekeeper](#macos-gatekeeper) below.
4. The first time you scan, macOS asks whether Network Scanner may find devices on your local network. Click **Allow**, or it can't see any devices.
5. The first time you open the **Wi-Fi** tab, macOS asks for Location access. Click **Allow** to see each Wi-Fi network's address and the name of the one you're on. Network Scanner never uses your location.

You need macOS 26 Tahoe or later, on an Apple silicon or Intel Mac.

## macOS Gatekeeper

Network Scanner isn't notarized by Apple, so macOS may stop it the first time you open it, with a message such as:

- “Network Scanner” is damaged and can't be opened. You should move it to the Trash.
- “Network Scanner” can't be opened because Apple cannot check it for malicious software.
- “Network Scanner” is not safe to open.

The download isn't damaged. macOS shows this for apps from the internet that Apple hasn't checked.

**To open it**

1. When macOS blocks the app, click **Done** (not **Move to Trash**).
2. Open **System Settings → Privacy & Security** and scroll down to **Security**.
3. Next to the message about Network Scanner, click **Open Anyway**, then enter your password or use Touch ID.

**If it says the app is damaged**

That message has no **Open Anyway** button. Open the **Terminal** app (in Applications → Utilities), paste this line, press Return, then open Network Scanner again:

```bash
xattr -dr com.apple.quarantine "/Applications/Network Scanner.app"
```

Only do this for a copy you downloaded from this page's [Releases](https://github.com/advandz/network-scanner-app/releases).

## Use

- **Scan your network:** click **Scan** in the toolbar, or choose **Scan → Scan Network** (⌘R). Network Scanner fills in your own network; to scan something else, type it in the **Scanner** tab, such as `192.168.1.0/24` or `192.168.1.10-50`.
- **See a device's details:** click it in the list on the left. **Overview** shows its name, maker, model, addresses and services. Right-click it to copy its address or details.
- **Find a device's services:** select it, open **Port Scan**, pick which ports to check and click **Scan Ports**. Click an open port to open that service.
- **Wake a device:** select a sleeping computer or network drive and click **Wake** in its overview.
- **Wi-Fi networks:** open the **Wi-Fi** tab and click **Scan**. Turn on **Keep Scanning** to refresh it every 20 seconds.
- **Settings:** choose **Network Scanner → Settings…** to change how scans run and to update the list of device makers.
- **Updates:** Network Scanner tells you when a new version is available. You can also choose **Network Scanner → Check for Updates…**.

Only scan networks you own or are allowed to test.

Want to build it yourself or contribute? See [DEVELOPER.md](DEVELOPER.md).

## License

Copyright © 2026 Advandz Technologies, LLC. Released under the [MIT License](LICENSE).
