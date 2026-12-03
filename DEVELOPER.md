# Network Scanner for developers

How to build, test, translate and release Network Scanner. To install and use the app, see the [README](README.md).

## Requirements

- macOS 26 Tahoe or later
- Xcode 26, which compiles the Liquid Glass icon and the translations. Select it once:

  ```bash
  sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
  xcodebuild -runFirstLaunch
  ```

## Project layout

| Path | Contents |
|:--|:--|
| `Sources/NetScanner/App` | Entry point, menu commands, command-line modes, demo data, the updater and update signing |
| `Sources/NetScanner/Core` | IPv4, IPv6 and MAC address types, scan-target parsing and the threading helpers |
| `Sources/NetScanner/Model` | The app model, devices and their classification, port-scan and Wi-Fi sessions |
| `Sources/NetScanner/Network` | ICMP, TCP, NetBIOS, UniFi discovery, Bonjour, DNS, the routing table, Wi-Fi, Wake-on-LAN and the vendor database |
| `Sources/NetScanner/Scanner` | The scan engine that runs every discovery method together |
| `Sources/NetScanner/Views` | SwiftUI views: sidebar, Scanner, Overview, Port Scan, Wi-Fi and the Settings sheet |
| `Tests/NetScannerTests` | Scan-target, packet-parser and update-signature tests |
| `Resources` | Info.plist, entitlements, String Catalogs, the Icon Composer icon, the README icon and the bundled vendor list (`oui.txt`) |
| `Scripts` | Translation, icon and update-signing tools |

## Build

| Command | What it does |
|:--|:--|
| `./build-app.sh` | Builds the universal, ad-hoc signed app (hardened runtime) into `build/Network Scanner.app`, and `build/Network-Scanner-<version>.dmg`, signed for the updater when the key exists |
| `./build-app.sh --open` | Also opens it |
| `swift test` | Runs the scan-target, packet-parser and update-signature tests |
| `Scripts/update-strings.sh` | Adds new text from the code to `Resources/Localizable.xcstrings` and lists anything untranslated |
| `Scripts/check-strings.py` | Checks that every string is translated in every language and keeps its placeholders |
| `swift Scripts/sign-update.swift sign <dmg> <version>` | Signs a disk image for the updater (`build-app.sh` does this when the key exists) |
| `Scripts/make-icon.sh` | Re-renders the README icon and previews of each appearance from `Resources/AppIcon.icon` |

`build-app.sh` builds each architecture on its own (`--triple arm64-apple-macosx26.0` and `x86_64-apple-macosx26.0`, each with its own `--scratch-path`) and merges them with `lipo`.

Run the built **.app**, not the bare binary from `swift build`: macOS gives Local Network access, which every scan needs, only to an app bundle, and the bundle carries the translations, the icon and the Location entitlement. Rebuilding changes the ad-hoc signature, so macOS may ask for Local Network and Location access again; if scans come back empty, allow Network Scanner again in **System Settings → Privacy & Security → Local Network**.

## Translations

The app ships in English, Spanish, Spanish (Latin America), French, German, Italian, Portuguese (Brazil), Japanese and Chinese (Simplified). Text lives in `Resources/Localizable.xcstrings`, and the permission prompts in `Resources/InfoPlist.xcstrings`. After changing UI text, run `Scripts/update-strings.sh`, translate every new key in every language (in Xcode's String Catalog editor or the JSON), then `Scripts/check-strings.py`, which must pass. The build compiles the catalogs into `.lproj` folders and lists every language in `CFBundleLocalizations`.

## Icon

`Resources/AppIcon.icon` is an Icon Composer document with Default, Dark, Clear and Tinted appearances. `build-app.sh` compiles it with `actool`. `Scripts/make-icon.sh` renders `Resources/AppIcon.png` for the README, the fallback `AppIcon.icns` and a preview of every appearance into `build/icon-previews`.

## Release

Updates are signed: the app only installs a disk image whose signature matches the public key built into it (`Sources/NetScanner/App/UpdateSigning.swift`), so a forged or tampered download is rejected. The signed message includes the version, so an older image can't be passed off as a newer release.

1. One time: `swift Scripts/sign-update.swift keygen` creates the private key in `~/.com.advandz.networkscanner/` (outside this repository) and prints the public key to put in `UpdateSigning.swift`. Back the key up and never commit it. Losing it means existing installs can't be updated automatically.
2. Set the version in `Resources/Info.plist`: `CFBundleShortVersionString` with three parts (`1.0.1`) and `CFBundleVersion`.
3. Run `swift test`, then `./build-app.sh`. It builds the app and DMG and signs the DMG, writing `build/Network-Scanner-<version>.dmg.sig`.
4. Commit, then tag and publish the release, attaching **both** files:

   ```bash
   git tag v1.0.1 && git push origin v1.0.1
   gh release create v1.0.1 build/Network-Scanner-1.0.1.dmg build/Network-Scanner-1.0.1.dmg.sig --title "Network Scanner 1.0.1" --notes-file notes.md
   ```

The app checks the newest version tag once a day, shortly after its first launch that day, and whenever someone chooses **Network Scanner → Check for Updates…**. It offers the DMG attached to that tag's release, showing the release notes (inline formatting only, so use bold text rather than `##` headings). A release without the `.sig` file isn't installed automatically; the app sends people to the release page instead. Updating in place needs the app in a folder its user can write to, such as **Applications** for an administrator.

## Command line and debug flags

`--demo` opens the window on a made-up network and made-up Wi-Fi networks, as in the README screenshots. It doesn't scan, download, save settings or check for updates. Add `--light` or `--dark` to pick the appearance:

```bash
open "build/Network Scanner.app" --args --demo --dark
```

Screenshots for the README come from `--demo` only, captured without the window shadow: `screencapture -o -x -l <window id> docs/screenshot-dark.png`.

To try another language once:

```bash
open "build/Network Scanner.app" --args -AppleLanguages '(de)'
```

The app binary also scans from a terminal and prints a table. The terminal app needs Local Network access for this:

```bash
"build/Network Scanner.app/Contents/MacOS/NetScanner" --scan 192.168.1.0/24 --verbose
"build/Network Scanner.app/Contents/MacOS/NetScanner" --ports 192.168.1.1 all     # common, wellKnown, extended, all or "22,80,8000-8100"
"build/Network Scanner.app/Contents/MacOS/NetScanner" --wifi                       # BSSIDs only if the terminal has Location access
```

`--snapshot <folder> [target]` scans, then renders the device icon set and the sidebar rows to PNG files there.

To test the updater against your own feed instead of GitHub (it must serve `tags` and `releases/tags/<tag>` in GitHub's format, from this Mac only, and the DMG must be signed with `sign-update.swift`):

```bash
open --env NETWORK_SCANNER_UPDATE_FEED=http://127.0.0.1:8765 "build/Network Scanner.app"
```

The feed is read only from the environment, never from preferences, so another program can't redirect updates.

## How it works

| Part | How |
|:--|:--|
| **Discovery** | Every method runs at once: an ICMP echo sweep (unprivileged datagram sockets), TCP connects to a few common ports, NetBIOS name queries, UniFi discovery (UDP 10001) and IPv6 multicast pings, while the ARP and neighbor caches are read every 0.7 s. Bonjour browses for the whole scan. Replies from outside the range being scanned are ignored. |
| **Identification** | Live hosts get a service fingerprint (common ports), then unicast reverse DNS and multicast DNS lookups. The vendor comes from the IEEE registry (bundled, or downloaded in Settings). The device type and model come from Bonjour records, UniFi model codes, open ports, names and vendor. |
| **Port scan** | Non-blocking TCP connects multiplexed with `poll()`, hundreds in flight on one thread. |
| **Wi-Fi** | CoreWLAN scans with the Mac's Wi-Fi card. macOS shows BSSIDs and the connected network's name only to apps with Location access. |
| **Wake-on-LAN** | A magic packet on UDP ports 9 and 7 to every local broadcast address and the device's last known addresses, then pings until it answers. |
| **UniFi Network** | Asks the network's UniFi OS console for its public system summary (`/api/system`) and opens the device's panel on it, using the console's direct-connect address when it leads back to the console. |
| **Updates** | Reads the repository's tags and releases from the GitHub API, verifies the DMG's Ed25519 signature before mounting it, checks the bundle ID, version and code signature of the app inside, then swaps the app in place and relaunches. |

## Known limitations

- macOS keeps ARP entries for up to about 20 minutes, so a device that just left the network can still show once.
- On other subnets, devices are found by ping and TCP and named through DNS. Their MAC addresses, and so their makers, aren't visible across a router.
- A firewall that answers every address with a TCP reset makes every address look alive.
- The app isn't sandboxed or notarized.
- Settings and the downloaded vendor list are the only things the app saves. Besides the scans you start, it connects only to GitHub for the daily update check, to the IEEE when you download the vendor list, and to your UniFi console when you open a UniFi device.

## License

Copyright © 2026 Advandz Technologies, LLC. Released under the [MIT License](LICENSE).
