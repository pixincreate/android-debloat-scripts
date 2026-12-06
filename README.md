# Android Debloat

Remove selected apps, restore preinstalled apps, or restrict app permissions with ADB.
The script is tested on the Moto G57 Power (India retail, Android 17).
You do not need root.

## Set up ADB

1. Install [Android SDK Platform Tools](https://developer.android.com/tools/releases/platform-tools) and put `adb` on your `PATH`.
2. Enable [Developer options](https://developer.android.com/studio/debug/dev-options#enable) and turn on **USB debugging**.
3. Connect your phone with USB and accept the debugging prompt.
4. Run `adb devices` and check that the phone shows the status `device`.

## Commands

| Command | Action |
| --- | --- |
| `./moto-debloat.sh uninstall` | Remove listed apps for Android user `0`. This is the default. |
| `./moto-debloat.sh uninstall --all-users` | Remove listed apps for each existing user and profile, including work profiles. |
| `./moto-debloat.sh install` | Restore listed apps that Android still has and re-enable listed disabled apps for user `0`. |
| `./moto-debloat.sh remove-permissions` | Attempt to revoke or restrict permissions for selected apps. |

## Remove apps

Review `MOTOROLA_APPS`, `THIRD_PARTY_APPS`, and `GOOGLE_APPS` in [the script](moto-debloat.sh) before you run `uninstall`.
The lists include apps you might use, such as Google Messages, Gmail, and Chrome.
Remove any entries that you want to keep.
Back up important data first: uninstalling an app can delete its data for that user.
Per-user removal does not erase factory APKs from the system partition or prevent a store from reinstalling an app.

The script verifies each successful removal and continues after failures.
It lists failed removals by package and user at the end.
If any of those apps are still installed and enabled, it asks once whether to disable them.
Enter `y` to try, or press Enter to skip.
Without an interactive terminal, the script skips this step.
The command returns `1` if an app remains neither removed nor disabled, or if the script cannot verify the result for a selected user.

Android can block both removal and disabling for some system packages.
The uninstall list does not include the Play Store, Google Play services, or Remote Key Provisioning (`com.google.android.rkpdapp`).

## Restore or check one app

Replace `com.example.app` with the package name and `0` with the Android user ID if necessary.

```bash
# Restore an app that Android still has.
adb shell pm install-existing --user 0 com.example.app

# Re-enable an app that is still installed.
adb shell pm enable --user 0 com.example.app

# List installed or disabled packages.
adb shell pm list packages --user 0
adb shell pm list packages -d --user 0
```

If Android no longer has the app, reinstall it from its original source.
Reinstalling an app does not restore deleted data.

## Restrict permissions

Before you run `remove-permissions`, review `PERMISSION_TARGET_APPS` and `PERMISSIONS_TO_REMOVE` in [the script](moto-debloat.sh).
This command targets apps such as Gboard, Google Play services, and the Play Store.
It attempts to restrict access to location, camera, microphone, contacts, and other data.
Some app features can stop working, and Android can restore permissions after an update or setup.

## License

Copyright 2026 pixincreate.
Licensed under the [Apache License, Version 2.0](LICENSE).
Individual files and third-party material can specify different terms.
Material published under CC0 1.0 Universal remains available under CC0.
This includes unchanged material in later versions.
