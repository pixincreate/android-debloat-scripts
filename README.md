# Android Debloat

A modular shell script to remove bloatware, reinstall removed apps, and revoke privacy-invasive permissions from system apps on Android devices.

## Currently Supported Devices

| Device             | Status    |
| ------------------ | --------- |
| Motorola G57 Power | Supported |

## Requirements

- ADB (Android Debug Bridge) installed
- USB debugging enabled on device
- Computer with a terminal

## Setup

1. Enable Developer Options on your phone
2. Enable USB Debugging: Settings → Developer Options → USB Debugging
3. Connect phone to computer via USB
4. Accept the USB debugging prompt on your phone

## Usage

```bash
./moto-debloat.sh <command>
```

### Commands

| Command              | Description                                          |
| -------------------- | ---------------------------------------------------- |
| `uninstall`          | Remove bloatware apps (default)                      |
| `install`            | Reinstall removed apps and re-enable disabled apps   |
| `remove-permissions` | Revoke privacy-invasive permissions from system apps |

### Examples

```bash
# Remove bloatware
./moto-debloat.sh uninstall

# Reinstall removed apps
./moto-debloat.sh install

# Remove permissions from privacy-invasive apps
./moto-debloat.sh remove-permissions
```

## How Removal Works

The script uninstalls each package for user 0:

```bash
adb shell pm uninstall --user 0 <package>
```

Android blocks ADB from uninstalling some system apps for a single user.
The command fails with:

```text
Failure [only root can delete system app for a particular user]
```

When uninstall fails, the script disables the package for user 0 instead:

```bash
adb shell pm disable-user --user 0 <package>
```

A disabled package stops running for the user and disappears from the launcher.
The APK stays on the system partition.

You restore apps with `./moto-debloat.sh install`.
The command reinstalls uninstalled packages and re-enables disabled ones.

## ⚠️ Important Warnings

- **`com.motorola.installer`** — The Motorola package installer, a privileged system app. The script will attempt to remove it, but the command will **fail** because it cannot be removed without root. This is intentional - removing a critical system package like the installer **may** cause instability or boot issues. The failure is harmless and expected.

## Adding Support for New Devices

This repo is designed to be modular. To add support for a new device:

1. Create a new config file for the device (e.g., `config-samsung-s24.sh`)
2. Define the app lists in the config
3. Run with the config: `./android-debloat.sh --config config-samsung-s24.sh uninstall`

See the `configs/` directory for examples.

## What Gets Removed (Motorola G57 Power)

### Motorola Apps

- Smart Feed
- BrApps
- Moto Help
- Moto AI Services
- Moto Gamemode
- Moto Spaces
- Moto Care
- Moto Camera
- And more...

### Third-Party Apps

- Facebook apps
- Instagram
- Amazon apps
- Various carrier bloatware
- Taboola
- Glance

### Google Apps

- Chrome
- YouTube Music
- Google Maps (optional)
- Various Google utilities
- Play Store (not removed)
- Gmail (not removed)

## Permissions Removed

The script revokes these permissions from selected system apps:

- Location (COARSE, FINE, BACKGROUND)
- Camera
- Microphone/RECORD_AUDIO
- SMS (READ, RECEIVE, SEND)
- Phone/Call Log
- Contacts
- Accounts
- Activity Recognition
- Usage Stats
- Clipboard
- WiFi Control
- Settings Write

### Targeted Apps

- Google System Intelligence
- YouTube
- Google Play Services
- Google Play Store
- Gboard
- Google TTS
- Google Maps
- Moto Secure
- Moto Launcher

## Notes

- Some permissions may auto-regrant after system updates or setup wizard runs
- Reboot recommended after running any command
- Use `adb shell pm list packages -d` to list disabled packages
- Use `adb shell pm list packages -u` to list packages uninstalled for the current user

## Privacy Apps Recommendation

After cleanup, consider installing these privacy-focused alternatives:

| App        | Purpose                                           | Link                                                                                     |
| ---------- | ------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| Signal     | WhatsApp alternative, encrypted messaging         | [signal.org](https://signal.org)                                                         |
| Shizuku    | ADB power user helper                             | [github.com/thedjchi/shizuku](https://github.com/thedjchi/shizuku)                       |
| RethinkDNS | DNS ad/tracker blocker                            | [github.com/celzero/rethink-app](https://github.com/celzero/rethink-app)                 |
| Obtainium  | Get Android app updates straight from the source. | [github.com/imranr98/obtainium](https://github.com/imranr98/obtainium)                   |
| Lawnchair  | Customizable Pixel launcher                       | [github.com/lawnchairlauncher/lawnchair](https://github.com/lawnchairlauncher/lawnchair) |
| Heliboard  | Privacy-focused keyboard                          | [github.com/helium314/heliboard](https://github.com/helium314/heliboard)                 |
| Droidify   | F-Droid client                                    | [github.com/droid-ify/client](https://github.com/droid-ify/client)                       |
| Vanadium   | Browser                                           | [github.com/GrapheneOS/Vanadium](https://github.com/GrapheneOS/Vanadium)                 |

## License

Copyright 2026 pixincreate.
Licensed under the [Apache License, Version 2.0](LICENSE).
Individual files and third-party material can specify different terms.
Material published under CC0 1.0 Universal remains available under CC0.
This includes unchanged material in later versions.
