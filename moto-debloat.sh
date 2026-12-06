#!/bin/bash
# Motorola G57 Power - Bloatware Removal Script

echo "=========================================="
echo "Motorola G57 Power - Bloatware Remover"
echo "=========================================="
echo ""

usage() {
    echo "Usage: $0 [uninstall [--all-users] | install | remove-permissions]"
    echo ""
    echo "Commands:"
    echo "  uninstall          Remove bloatware apps (default)"
    echo "    --all-users      Include all existing Android users and profiles"
    echo "  install            Reinstall previously removed apps"
    echo "  remove-permissions Remove privacy-invading permissions from system apps"
    echo ""
    exit 1
}

if [ $# -eq 0 ]; then
    echo "No argument passed. Considering the default value, \`uninstall\`."
    MODE="uninstall"
else
    MODE="$1"
fi

ALL_USERS=0
if [[ $# -gt 1 ]]; then
    if [[ "$MODE" != uninstall || $# -ne 2 || "$2" != --all-users ]]; then
        usage
    fi
    ALL_USERS=1
fi

if ! command -v adb &> /dev/null; then
    echo "Error: ADB not found. Install Android SDK Platform Tools."
    exit 1
fi

echo "Waiting for device..."
adb wait-for-device

DEVICE_STATE=$(adb get-state 2>&1 || true)
if [[ "$DEVICE_STATE" == "unauthorized" ]]; then
    echo "Error: Device not authorized. Check phone for USB debugging permission."
    exit 1
elif [[ "$DEVICE_STATE" == "no device" ]]; then
    echo "Error: No device connected."
    exit 1
fi

echo "Device connected."
echo ""

PERMISSION_TARGET_APPS=(
    "com.google.android.as"
    "com.google.android.youtube"
    "com.google.android.gms"
    "com.android.vending"
    "com.google.android.inputmethod.latin"
    "com.google.android.tts"
    "com.google.android.apps.maps"
    "com.motorols.securityhub"
    "com.motorola.launcher3"
)

PERMISSIONS_TO_REMOVE=(
    "android.permission.ACCESS_COARSE_LOCATION"
    "android.permission.ACCESS_FINE_LOCATION"
    "android.permission.ACCESS_WIFI_STATE"
    "android.permission.ACCESS_BACKGROUND_LOCATION"
    "android.permission.ACCESS_FINE_LOCATION"
    "android.permission.ACCESS_BACKGROUND_LOCATION"
    "android.permission.FINE_LOCATION_SOURCE"
    "android.permission.ACTIVITY_RECOGNITION_SOURCE"
    "android.permission.READ_WRITE_HEALTH_DATA"
    "android.permission.USE_FULL_SCREEN_INTENT"
    "android.permission.READ_HEART_RATE"
    "android.permission.CAMERA"
    "android.permission.RECORD_AUDIO"
    "android.permission.READ_SMS"
    "android.permission.RECEIVE_SMS"
    "android.permission.RECEIVE_MMS"
    "android.permission.READ_ICCC_SMS"
    "android.permission.SEND_SMS"
    "android.permission.READ_PHONE_STATE"
    "android.permission.READ_PHONE_NUMBERS"
    "android.permission.READ_CALL_LOG"
    "android.permission.CALL_PHONE"
    "android.permission.PROCESS_OUTGOING_CALLS"
    "android.permission.WRITE_CALL_LOG"
    "android.permission.READ_CONTACTS"
    "android.permission.WRITE_CONTACTS"
    "android.permission.GET_ACCOUNTS"
    "android.permission.ACTIVITY_RECOGNITION"
    "android.permission.READ_CLIPBOARD"
    "android.permission.GET_USAGE_STATS"
    "android.permission.CHANGE_WIFI_STATE"
    "android.permission.WRITE_SETTINGS"
    "android.permission.ACCESS_RESTRICTED_SETTINGS"
)

MOTOROLA_APPS=(
    "com.motorola.smartfeed"
    "com.motorola.brapps"
    "com.motorola.installer"
    "com.motorola.mobiledesktop.core"
    "com.motorola.mobiledesktop"
    "com.motorola.demo"
    "com.motorola.demo.env"
    "com.motorola.help.extlog"
    "com.motorola.help"
    "com.motorola.aiservices"
    "com.motorola.moto"
    "com.motorola.lifetimedata"
    "com.motorola.launcherconfig"
    "com.motorola.gamemode"
    "com.motorola.spaces"
    "com.motorola.motocare"
    "com.motorola.motocare.internal"
    "com.motorola.motocit"
    "com.motorola.mykey"
    "com.motorola.slpc_sys"
    "com.motorola.iotservice"
    "com.motorola.livewallpaper3"
    "com.motorola.genie"
    "com.motorola.timeweatherwidget"
    "com.motorola.wifi.motowifimetrics"
    "com.motorola.enterprise.adapter.service"
    "com.motorola.dimo"
    "com.motorollers.app"
    "com.motorola.autoinstallext"
    "com.motorola.motcameradesktop"
    "com.motorola.contacts.preloadcontacts"
    "com.motorola.easyprefix"
    "com.dti.motorola"
    "com.motorola.paks.notification"
    "com.motorola.paks"
    "com.aura.oobe.motorola"
    "com.orange.aura.oobe"
    "com.motorola.bug2go"
    "com.qualcomm.qti.qms.service.telemetry"
    "com.motorola.omadm.vzw"
    "com.motorola.appdirectedsmsproxy"
    "com.motorola.android.overlay.payjoy"
    "com.motorola.android.nativedropboxagent"
    "com.motorola.account"
    "com.motorola.enterprise.service"
    "com.motorola.om"
    "com.motorola.migrateassist"
    "com.motorola.batterycare"
    "com.motorola.batterycare.overlay"
    "com.motorola.batterycare.overlay.appside"
    "com.android.appsearch.aiseal.config"
    "com.motorola.playautoinstallext"
    "com.motorola.android.provisioning"
    "com.motorola.revoker.services"
    "com.motorola.touchshare"
    "com.motorola.ccc.devicemanagement"
    "com.motorola.entitlement"
    "com.motorola.android.launcher.overlay.applabeltwolines.india"
)

THIRD_PARTY_APPS=(
    "com.indus.appstore"
    "com.orange.update"
    "com.ironsource.appcloud.oobe.hutchison"
    "com.motorola.att.phone.extensions"
    "com.glance.lockscreenM"
    "com.inmobi.weather"
    "com.handmark.expressweather"
    "id.mjs.etalaseapp"
    "com.ertanto.kompas.official"
    "com.facebook.services"
    "com.facebook.appmanager"
    "com.facebook.katana"
    "com.facebook.system"
    "com.instagram.android"
    "com.amazon.appmanager"
    "com.amazon.mShop.android.shopping"
    "com.linkedin.android"
    "com.payjoy.access"
    "com.zte.iptvclient.android.idmnc"
    "com.taboola.mip"
    "android.autoinstalls.config.motorola.layout"
    "de.telekom.tsc"
    "com.lenovo.lsf.user"
    "com.verizon.loginengine.unbranded"
    "com.vzw.apnlib"
    "com.vzw.apnservice"
    "com.solace.fifaheroes"
    "com.instagram.android"
    "com.fitbit.FitbitMobile"
    "com.brave.browser"
    "com.king.candycrushsaga"
    "com.oupeng.sugarburst"
    "com.amazon.mp3"
    "com.adboe.scan.andrdoid"
)

GOOGLE_APPS=(
    "com.android.chrome"
    "com.google.android.apps.youtube.music"
    "com.google.android.apps.adm"
    "com.google.android.apps.nbu.paisa.user"
    "com.google.android.apps.chromecast.app"
    "com.google.android.apps.subscriptions.red"
    "com.google.android.apps.work.clouddpc"
    "com.google.mainline.telemetry"
    "com.google.mainline.adservices"
    "com.google.android.apps.carrier.carrierwifi"
    "com.google.android.youtube"
    "com.google.android.contactkeys"
    "com.google.android.safetycore"
    "com.google.ar.core"
    "com.google.ambient.streaming"
    "com.google.android.adservices.api"
    "com.google.android.ondevicepersonalization.services"
    "com.google.android.apps.tachyon"
    "com.google.android.apps.turbo"
    "com.google.android.apps.wellbeing"
    "com.google.android.apps.docs"
    "com.google.android.apps.nbu.files"
    "com.google.android.apps.setupwizard.searchselector"
    "com.google.android.apps.bard"
    "com.google.android.apps.messaging"
    "com.google.android.videos"
    "com.google.android.gm"
    "com.google.android.as.oss"
    "com.google.android.deskclock"
    "com.google.android.projection.gearhead"
    "com.google.android.calendar"
    "com.google.android.calculator"
    "com.google.android.apps.photos"
    "com.google.android.feedback"
    "com.google.android.googlequicksearchbox"
    "com.google.android.partnersetup"
    "com.google.android.onetimeinitializer"
    "com.android.hotwordenrollment.okgoogle"
    "com.android.hotwordenrollment.xgoogle"
    "com.google.android.gms.location.history"
    "com.google.android.keep"
    "com.google.android.tts"
    "com.google.android.verifier"
    "com.google.android.odad"
    "com.google.android.safetycenter.resources"
    "com.google.android.federatedcompute"
)

list_packages() {
    local result
    if ! result=$(adb shell pm list packages "$@" 2>&1); then
        printf '%s\n' "$result"
        return 1
    fi
    result=${result//$'\r'/}
    printf '%s\n' "$result"
    # Some Android errors appear in the output with a successful exit status.
    [[ -z "$result" ]] || ! grep -qvE '^package:[A-Za-z0-9_.]+$' <<< "$result"
}

uninstall_app() {
    local pkg="$1"
    local user="$2"
    local result installed

    if ! grep -Fxq "package:$pkg" <<< "$INSTALLED_PACKAGES"; then
        echo "  [NOT INSTALLED] $pkg"
        return
    fi

    if ! result=$(adb shell pm uninstall --user "$user" "$pkg" 2>&1) ||
        [[ "${result//$'\r'/}" != "Success" ]]; then
        case "$result" in
            *"package is non-disable"*|*"only root can delete system app"*)
                echo "  [BLOCKED] $pkg: $result"
                ;;
            *)
                echo "  [FAILED] $pkg: $result"
                ;;
        esac
        return 1
    fi

    if ! installed=$(list_packages --user "$user" "$pkg"); then
        echo "  [FAILED] $pkg: Cannot verify the uninstall: $installed"
        return 1
    fi

    if grep -Fxq "package:$pkg" <<< "$installed"; then
        echo "  [FAILED] $pkg: Still installed for user $user."
        return 1
    fi

    echo "  [UNINSTALLED] $pkg"
}

review_uninstall_failures() {
    local entry user pkg installed disabled result answer
    local status=0
    local candidates=()

    echo "Uninstall failures:"
    for entry in "$@"; do
        printf '  %s (user %s)\n' "${entry#*:}" "${entry%%:*}"
    done

    for entry in "$@"; do
        user=${entry%%:*}
        pkg=${entry#*:}
        if ! installed=$(list_packages --user "$user" "$pkg"); then
            echo "  [UNVERIFIED] $pkg (user $user): $installed"
            status=1
        elif ! grep -Fxq "package:$pkg" <<< "$installed"; then
            echo "  [NOT INSTALLED] $pkg (user $user)"
        elif ! disabled=$(list_packages -d --user "$user" "$pkg"); then
            echo "  [UNVERIFIED] $pkg (user $user): $disabled"
            status=1
        elif grep -Fxq "package:$pkg" <<< "$disabled"; then
            echo "  [ALREADY DISABLED] $pkg (user $user)"
        else
            candidates+=("$entry")
        fi
    done

    if [[ ${#candidates[@]} -eq 0 ]]; then
        return "$status"
    fi
    if [[ ! -t 0 ]] ||
        ! read -r -p "Try to disable the apps that are still installed and enabled? [y/N] " answer ||
        [[ "$answer" != [Yy] && "$answer" != [Yy][Ee][Ss] ]]; then
        echo "No disable attempts made."
        return 1
    fi

    for entry in "${candidates[@]}"; do
        user=${entry%%:*}
        pkg=${entry#*:}
        if ! result=$(adb shell pm disable-user --user "$user" "$pkg" 2>&1); then
            echo "  [DISABLE FAILED] $pkg (user $user): $result"
            status=1
        elif ! disabled=$(list_packages -d --user "$user" "$pkg"); then
            echo "  [UNVERIFIED] $pkg (user $user): $disabled"
            status=1
        elif grep -Fxq "package:$pkg" <<< "$disabled"; then
            echo "  [DISABLED] $pkg (user $user)"
        else
            echo "  [DISABLE FAILED] $pkg (user $user): $result"
            status=1
        fi
    done
    return "$status"
}

install_app() {
    local pkg="$1"
    local result

    result=$(adb shell pm install-existing --user 0 "$pkg" 2>&1)

    if [[ "$result" == *"doesn't exist"* ]]; then
        echo "  [NOT FOUND]  $pkg"
        return
    fi

    if [[ "$result" != *"installed for user"* ]]; then
        echo "  [FAILED]     $pkg"
        return
    fi

    # pm install-existing does not change the enabled state, so re-enable
    # packages that the uninstall fallback disabled.
    if printf '%s\n' "$DISABLED_PACKAGES" | grep -qx "package:$pkg"; then
        result=$(adb shell pm enable --user 0 "$pkg" 2>&1)

        if [[ "$result" == *"new state: enabled"* ]]; then
            echo "  [RE-ENABLED] $pkg"
        else
            echo "  [FAILED]     $pkg"
        fi
    else
        echo "  [INSTALLED]  $pkg"
    fi
}

remove_app_permissions() {
    local pkg="$1"
    local perm="$2"
    local result=""

    case "$perm" in
        android.permission.GET_USAGE_STATS)
            result=$(adb shell cmd appops set "$pkg" GET_USAGE_STATS ignore 2>&1)
            ;;
        android.permission.ACCESS_BACKGROUND_LOCATION)
            result=$(adb shell cmd appops set "$pkg" ACCESS_BACKGROUND_LOCATION ignore 2>&1)
            ;;
        android.permission.CHANGE_WIFI_STATE)
            result=$(adb shell cmd appops set "$pkg" CHANGE_WIFI_STATE ignore 2>&1)
            ;;
        android.permission.WRITE_SETTINGS)
            result=$(adb shell cmd appops set "$pkg" WRITE_SETTINGS ignore 2>&1)
            ;;
        android.permission.ACCESS_RESTRICTED_SETTINGS)
            result=$(adb shell cmd appops set "$pkg" ACCESS_RESTRICTED_SETTINGS ignore 2>&1)
;;
        *)
            result=$(adb shell pm revoke "$pkg" "$perm" 2>&1)
            ;;
    esac

    if [[ "$result" == *"No such permission"* ]]; then
        echo "  [NOT FOUND] $perm for $pkg"
    elif [[ "$result" == *"Exception"* ]] || [[ "$result" == *"error"* ]]; then
        echo "  [FAILED]   $perm for $pkg"
    else
        echo "  [REVOKED]  $perm from $pkg"
    fi
}

STATUS=0
case "$MODE" in
    uninstall)
        TARGET_USERS=(0)
        if [[ "$ALL_USERS" == 1 ]]; then
            if ! users=$(adb shell pm list users 2>&1); then
                echo "Error: Cannot list Android users: $users" >&2
                exit 1
            fi
            TARGET_USERS=()
            while IFS= read -r line; do
                if [[ "$line" =~ ^[[:space:]]*UserInfo\{([0-9]+): ]]; then
                    TARGET_USERS+=("${BASH_REMATCH[1]}")
                fi
            done <<< "$users"
            if [[ ${#TARGET_USERS[@]} -eq 0 ]]; then
                echo "Error: Cannot read Android user IDs: $users" >&2
                exit 1
            fi
        fi
        FAILED_UNINSTALLS=()

        echo "Starting bloatware removal for Android user IDs: ${TARGET_USERS[*]}"
        for user in "${TARGET_USERS[@]}"; do
            if ! INSTALLED_PACKAGES=$(list_packages --user "$user"); then
                echo "Error: Cannot list installed packages for user $user: $INSTALLED_PACKAGES" >&2
                STATUS=1
                continue
            fi
            echo ""
            echo "Removing Motorola bloatware for user $user..."
            for app in "${MOTOROLA_APPS[@]}"; do
                uninstall_app "$app" "$user" || FAILED_UNINSTALLS+=("$user:$app")
            done

            echo ""
            echo "Removing third-party bloatware for user $user..."
            for app in "${THIRD_PARTY_APPS[@]}"; do
                uninstall_app "$app" "$user" || FAILED_UNINSTALLS+=("$user:$app")
            done

            echo ""
            echo "Removing Google bloatware for user $user..."
            for app in "${GOOGLE_APPS[@]}"; do
                uninstall_app "$app" "$user" || FAILED_UNINSTALLS+=("$user:$app")
            done
        done

        if [[ ${#FAILED_UNINSTALLS[@]} -gt 0 ]]; then
            echo ""
            review_uninstall_failures "${FAILED_UNINSTALLS[@]}" || STATUS=1
        fi

        echo ""
        echo "=========================================="
        echo "Uninstall attempts complete."
        echo "To list installed packages for a user: adb shell pm list packages --user <user-id>"
        echo "=========================================="
        ;;

    install)
        echo "Starting bloatware reinstallation..."
        echo ""
        DISABLED_PACKAGES=$(adb shell pm list packages -d --user 0 | tr -d '\r')
        echo "Reinstalling Motorola apps..."
        for app in "${MOTOROLA_APPS[@]}"; do
            install_app "$app"
        done

        echo ""
        echo "Reinstalling third-party apps..."
        for app in "${THIRD_PARTY_APPS[@]}"; do
            install_app "$app"
        done

        echo ""
        echo "Reinstalling Google apps..."
        for app in "${GOOGLE_APPS[@]}"; do
            install_app "$app"
        done

        echo ""
        echo "=========================================="
        echo "Done! Reboot may be required."
        echo "=========================================="
        ;;

    remove-permissions)
        echo "Starting permission removal from privacy-invasive apps..."
        echo ""
        echo "Note: Some permissions may auto-regrant on system updates or setup."
        echo ""

        for app in "${PERMISSION_TARGET_APPS[@]}"; do
            echo "Processing: $app"
            for perm in "${PERMISSIONS_TO_REMOVE[@]}"; do
                remove_app_permissions "$app" "$perm"
            done
            echo ""
        done

        echo "=========================================="
        echo "Done! Reboot recommended."
        echo "=========================================="
        ;;

    *)
        usage
        ;;
esac

echo ""
echo "=========================================="
echo "Privacy Apps Recommendations"
echo "=========================================="
echo "Consider installing these privacy-focused alternatives:"
echo ""
echo "  Signal          - Encrypted messaging"
echo "                    https://github.com/signalapp/signal-android"
echo ""
echo "  Shizuku         - ADB power user helper"
echo "                    https://github.com/thedjchi/shizuku"
echo ""
echo "  RethinkDNS      - DNS-based ad/trackering blocker"
echo "                    https://github.com/celzero/rethink-app"
echo ""
echo "  Obtanium        - Ungoogled Chromium for Android"
echo "                    https://github.com/imranr98/obtanium"
echo ""
echo "  Lawnchair       - Customizable Pixel launcher"
echo "                    https://github.com/lawnchairlauncher/lawnchair"
echo ""
echo "  Heliboard       - Privacy-focused keyboard"
echo "                    https://github.com/helium314/heliboard"
echo ""
echo "  Edge Gallery    - AI model testing/hosting"
echo "                    https://github.com/google-ai-edge/gallery"
echo ""
echo "  Droidify        - F-Droid client with modern UI"
echo "                    https://github.com/droid-ify/client"
echo ""
echo "  Vanadium        - Best Browser for Android"
echo "                    Alternatives: Brave / Cromite / Ironfox"
echo "                    https://github.com/GrapheneOS/Vanadium"
echo ""
echo "=========================================="

exit "$STATUS"
