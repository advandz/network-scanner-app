<p align="center">
  <img src="Resources/AppIcon.png" width="128" height="128" alt="Network Scanner app icon">
</p>

<h1 align="center">Network Scanner</h1>

<p align="center">A native network scanner for macOS that finds every device on your network and identifies it, with a Liquid Glass design.</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshot-dark.png">
    <img src="docs/screenshot-light.png" width="760" alt="Network Scanner with a home network's devices in the sidebar and a Mac mini's overview on the right">
  </picture>
</p>

## Features

- **Network scan** of a subnet or IP range over IPv4 and IPv6, with ping, TCP, ARP, Bonjour, NetBIOS and UniFi discovery
- **Device identification** by name, vendor, MAC, type and model, with macOS's own pictures of Apple products
- **Port scan**: common ports, 1–1024, 1–10000, all 65,535 or your own list, with links to open web, SSH, SMB and screen sharing
- **Wi-Fi scan**: nearby networks, a channel chart and details of the current connection
- **Wake-on-LAN** for Macs, PCs, servers and network storage
- **Open in UniFi Network** for UniFi gateways, switches and access points
- Offline vendor lookup from the IEEE registry, updatable from Settings
- **Automatic updates** from this repository's releases
- In English, Spanish, French, German, Italian, Portuguese (Brazil), Japanese and Chinese (Simplified), following your Mac's language

## Install

Download the latest `Network-Scanner-x.y.z.dmg` from [Releases](https://github.com/advandz/network-scanner-app/releases), open it and drag **Network Scanner** to **Applications**.

Requires macOS 26 or later and runs natively on Apple silicon and Intel. It isn't notarized, so if macOS can't verify it, choose **Open Anyway** in **System Settings → Privacy & Security**. Allow **Local Network** access when the first scan asks, and **Location** access in the Wi-Fi tab, which macOS requires before it shows Wi-Fi network addresses.

## macOS Gatekeeper

Network Scanner isn't notarized by Apple, so macOS Gatekeeper may stop it the first time you open it. You may see a message such as:

- “Network Scanner” is damaged and can't be opened. You should move it to the Trash.
- “Network Scanner” can't be opened because Apple cannot check it for malicious software.
- “Network Scanner” is not safe to open.

The download isn't corrupt. macOS marks every app downloaded from the internet as quarantined, and Gatekeeper blocks quarantined apps that aren't notarized.

**To open it**

1. Drag **Network Scanner** to **Applications**, then open it. When macOS blocks it, click **Done** (not **Move to Trash**).
2. Open **System Settings → Privacy & Security** and scroll down to **Security**.
3. Next to the message about Network Scanner, click **Open Anyway**, then confirm with your password or Touch ID.

**If it says the app is damaged**

That message has no **Open Anyway** button. Remove the quarantine flag in Terminal, then open the app normally:

```bash
xattr -dr com.apple.quarantine "/Applications/Network Scanner.app"
```

If the app isn't in **Applications**, use its actual path. Only do this for a copy you downloaded from this repository's [Releases](https://github.com/advandz/network-scanner-app/releases) page.

## Build from source

Requires Xcode 26.

```bash
./build-app.sh    # builds build/Network Scanner.app and build/Network-Scanner-<version>.dmg
```

## Release

Updates are signed: the app only installs a disk image whose signature matches the public key built into it (`Updater.signingKey` in `Sources/NetScanner/App/Updater.swift`), so a forged or tampered download is rejected.

1. One time: `swift Scripts/update-key.swift keygen` creates the private key in `~/.com.advandz.networkscanner/` (outside this repository) and prints the public key to put in `Updater.swift`. Back the key up and never commit it. Losing it means existing installs can't be updated automatically.
2. Set `CFBundleShortVersionString` and `CFBundleVersion` in `Resources/Info.plist`.
3. Run `./build-app.sh`. It builds the app and DMG and signs the DMG, writing `build/Network-Scanner-<version>.dmg.sig`.
4. Tag and publish, attaching **both** files:

   ```bash
   git tag v1.0.1 && git push origin v1.0.1
   gh release create v1.0.1 build/Network-Scanner-1.0.1.dmg build/Network-Scanner-1.0.1.dmg.sig --title "Network Scanner 1.0.1"
   ```

The app finds the newest version tag and offers to install the DMG attached to its release, after checking its signature. A release without the `.sig` file isn't installed automatically; the app sends people to the release page instead.

## License

Copyright © 2026 Advandz Technologies, LLC. Released under the [MIT License](LICENSE.md).
