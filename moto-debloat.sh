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
    echo "  remove-permissions Revoke runtime permissions and restrict app ops for all users"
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
    "com.motorola.securityhub"
    "com.motorola.launcher3"
)

PERMISSIONS_TO_REMOVE=(
    "android.permission.ACCESS_COARSE_LOCATION"
    "android.permission.ACCESS_FINE_LOCATION"
    "android.permission.ACCESS_BACKGROUND_LOCATION"
    "android.permission.CAMERA"
    "android.permission.RECORD_AUDIO"
    "android.permission.READ_SMS"
    "android.permission.RECEIVE_SMS"
    "android.permission.RECEIVE_MMS"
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
    "android.permission.USE_FULL_SCREEN_INTENT"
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
    "com.motorola.ccc.notification"
    "com.motorola.android.launcher.overlay.applabeltwolines.india"
    "com.motorola.android.fmradio"
    "com.motorola.fmplayer"
    "com.motorola.securityhub"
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
    "com.fitbit.FitbitMobile"
    "com.brave.browser"
    "com.king.candycrushsaga"
    "com.oupeng.sugarburst"
    "com.amazon.mp3"
    "com.adobe.scan.android"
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

# Android 17 blocks `pm uninstall --user` for system apps when the caller is
# not root. Motorola also rejects some packages with "package is non-disable".
# Both checks run in the `pm` shell command, so call the package service
# directly instead. Transaction 51 is IPackageManager.deletePackageAsUser on
# Android 17. Flag 4 is PackageManager.DELETE_SYSTEM_APP.
BINDER_UNINSTALL_SUPPORTED=

binder_uninstall_supported() {
    local probe

    if [[ -z "$BINDER_UNINSTALL_SUPPORTED" ]]; then
        if probe=$(adb shell service call package 5 s16 com.android.shell i64 0 i32 0 2>&1) &&
            [[ "$probe" == *000007d0* ]]; then
            BINDER_UNINSTALL_SUPPORTED=1
        else
            BINDER_UNINSTALL_SUPPORTED=0
        fi
    fi
    [[ "$BINDER_UNINSTALL_SUPPORTED" == 1 ]]
}

binder_uninstall() {
    local pkg="$1"
    local user="$2"

    # deletePackageAsUser arguments: package name, version code, observer,
    # user ID, flags. A version code of -1 selects the highest version.
    adb shell service call package 51 s16 "$pkg" i32 -1 null i32 "$user" i32 4 2>&1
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
            *"package is non-disable"*|*"only root can delete system app"*|*"Invalid argument"*)
                if ! binder_uninstall_supported; then
                    echo "  [BLOCKED] $pkg: ${result//$'\r'/}"
                    return 1
                fi
                result=$(binder_uninstall "$pkg" "$user")
                if [[ "$result" != *"Result: Parcel"* ]]; then
                    echo "  [FAILED] $pkg: ${result//$'\r'/}"
                    return 1
                fi
                ;;
            *)
                echo "  [FAILED] $pkg: ${result//$'\r'/}"
                return 1
                ;;
        esac
    fi

    # Some Motorola packages make `pm list packages <filter>` throw. List all
    # packages and filter locally instead.
    if ! installed=$(list_packages --user "$user"); then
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
        if ! installed=$(list_packages --user "$user"); then
            echo "  [UNVERIFIED] $pkg (user $user): $installed"
            status=1
        elif ! grep -Fxq "package:$pkg" <<< "$installed"; then
            echo "  [NOT INSTALLED] $pkg (user $user)"
        elif ! disabled=$(list_packages -d --user "$user"); then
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
        elif ! disabled=$(list_packages -d --user "$user"); then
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

# Read granted runtime permissions for the installed package in the selected user.
# An empty runtime section is valid. A missing section is not.
read_granted_runtime_permissions() {
    local pkg="$1"
    local user="$2"
    local dump

    if ! dump=$(adb shell dumpsys package "$pkg" 2>&1); then
        printf '%s\n' "$dump"
        return 1
    fi

    awk -v pkg="$pkg" -v user_id="$user" '
        /^Error:|^Exception|^Unable to find package:|DUMP TIMEOUT/ { bad = 1 }
        /^[^[:space:]]/ {
            packages = ($0 == "Packages:")
            target = user = runtime = 0
        }
        packages && /^  [^ ]/ {
            target = (index($0, "  Package [" pkg "] (") == 1)
            user = runtime = 0
        }
        target && /^    sharedUser=/ { shared_uid = 1 }
        target && /^    [^ ]/ {
            runtime = 0
            if (/^    User [0-9]+:/) {
                user = (index($0, "    User " user_id ":") == 1 &&
                        /[[:space:]]installed=true([[:space:]]|$)/)
            }
        }
        user && /^      [^ ]/ {
            runtime = ($0 == "      runtime permissions:")
            if (runtime) sections++
            next
        }
        runtime && NF {
            if ($0 !~ /^        [A-Za-z0-9_.]+: granted=(true|false)(, flags=\[.*\])?$/) {
                bad = 1
            } else if ($2 ~ /^granted=true,?$/) {
                sub(/:$/, "", $1)
                grants = grants $1 ($0 ~ /SYSTEM_FIXED/ ? " system-fixed" : " revocable") "\n"
            }
        }
        END {
            if (shared_uid) {
                print "The package uses a shared UID."
                exit 1
            }
            if (bad || sections != 1) {
                print "The package dump has no valid runtime permission section for user " user_id "."
                exit 1
            }
            printf "%s", grants
        }
    ' <<< "${dump//$'\r'/}"
}

# Return the app op for a permission name that ADB can restrict as an app op.
app_op_for_permission() {
    case "$1" in
        android.permission.READ_CLIPBOARD) echo "READ_CLIPBOARD" ;;
        android.permission.USE_FULL_SCREEN_INTENT) echo "USE_FULL_SCREEN_INTENT" ;;
        android.permission.GET_USAGE_STATS) echo "GET_USAGE_STATS" ;;
        android.permission.CHANGE_WIFI_STATE) echo "CHANGE_WIFI_STATE" ;;
        android.permission.WRITE_SETTINGS) echo "WRITE_SETTINGS" ;;
        android.permission.ACCESS_RESTRICTED_SETTINGS) echo "ACCESS_RESTRICTED_SETTINGS" ;;
        *) return 1 ;;
    esac
}

# Return success when every recorded mode for the app op is ignore or deny.
app_op_is_restricted() {
    local appops="$1"
    local op="$2"
    local line
    local mode
    local found=1

    while IFS= read -r line; do
        line=${line#Uid mode: }
        line=${line#Package mode: }

        if [[ "$line" == "$op: "* ]]; then
            mode=${line#"$op: "}
            mode=${mode%%;*}
            case "$mode" in
                ignore|deny) ;;
                *) return 1 ;;
            esac
            found=0
        fi
    done <<< "$appops"

    [[ "$found" == 0 ]]
}

remove_app_permissions() {
    local pkg="$1"
    local user="$2"
    local before
    local after
    local result
    local appops
    local perm
    local op
    local state
    local -a pending=()
    local revoked=0
    local blocked=0
    local not_granted=0
    local not_revocable=0
    local restricted=0
    local failed=0

    if ! before=$(read_granted_runtime_permissions "$pkg" "$user"); then
        echo "  [FAILED]   Cannot read the permission state: $before"
        PERMISSION_FAILURES=$((PERMISSION_FAILURES + 1))
        return 1
    fi

    while IFS= read -r perm; do
        if op=$(app_op_for_permission "$perm"); then
            if ! result=$(adb shell cmd appops set --user "$user" "$pkg" "$op" ignore 2>&1) ||
                [[ -n "${result//$'\r'/}" ]]; then
                echo "  [FAILED]   $perm ($op): Cannot set the app op. $result"
                failed=$((failed + 1))
            elif ! appops=$(adb shell cmd appops get --user "$user" "$pkg" "$op" 2>&1) ||
                [[ "$appops" == *"Error:"* || "$appops" == *"Exception"* ]]; then
                echo "  [FAILED]   $perm ($op): Cannot read the app op. $appops"
                failed=$((failed + 1))
            elif app_op_is_restricted "${appops//$'\r'/}" "$op"; then
                echo "  [RESTRICTED] $perm ($op)"
                restricted=$((restricted + 1))
            else
                echo "  [FAILED]   $perm ($op): The app op is not verified as restricted."
                failed=$((failed + 1))
            fi
            continue
        fi

        state=$(awk -v p="$perm" '$1 == p { print $2; exit }' <<< "$before")
        if [[ -z "$state" ]]; then
            if [[ -z "$DANGEROUS_PERMISSIONS" ]] || grep -Fxq "$perm" <<< "$DANGEROUS_PERMISSIONS"; then
                echo "  [NOT GRANTED] $perm"
                not_granted=$((not_granted + 1))
            else
                echo "  [NOT REVOCABLE] $perm"
                not_revocable=$((not_revocable + 1))
            fi
        elif [[ "$state" == "system-fixed" ]]; then
            echo "  [BLOCKED]  $perm (system fixed)"
            blocked=$((blocked + 1))
        elif ! result=$(adb shell pm revoke --user "$user" "$pkg" "$perm" 2>&1) ||
            [[ -n "${result//$'\r'/}" ]]; then
            echo "  [FAILED]   $perm: Cannot revoke the permission. $result"
            failed=$((failed + 1))
        else
            pending+=("$perm")
        fi
    done < <(printf '%s\n' "${PERMISSIONS_TO_REMOVE[@]}" | awk '!seen[$0]++')

    if [[ ${#pending[@]} -gt 0 ]]; then
        if ! after=$(read_granted_runtime_permissions "$pkg" "$user"); then
            echo "  [FAILED]   Cannot verify the permission state: $after"
            failed=$((failed + ${#pending[@]}))
        else
            for perm in "${pending[@]}"; do
                if awk -v p="$perm" '$1 == p { found = 1 } END { exit !found }' <<< "$after"; then
                    echo "  [FAILED]   $perm: The permission is still granted."
                    failed=$((failed + 1))
                else
                    echo "  [REVOKED]  $perm"
                    revoked=$((revoked + 1))
                fi
            done
        fi
    fi

    PERMISSIONS_REVOKED=$((PERMISSIONS_REVOKED + revoked))
    PERMISSIONS_BLOCKED=$((PERMISSIONS_BLOCKED + blocked))
    PERMISSIONS_SKIPPED=$((PERMISSIONS_SKIPPED + not_granted + not_revocable))
    APP_OPS_RESTRICTED=$((APP_OPS_RESTRICTED + restricted))
    PERMISSION_FAILURES=$((PERMISSION_FAILURES + failed))

    [[ "$failed" -eq 0 ]]
}

PERMISSIONS_REVOKED=0
PERMISSIONS_BLOCKED=0
PERMISSIONS_SKIPPED=0
APP_OPS_RESTRICTED=0
PERMISSION_FAILURES=0
DANGEROUS_PERMISSIONS=""

STATUS=0
TARGET_USERS=(0)
if [[ "$ALL_USERS" == 1 || "$MODE" == remove-permissions ]]; then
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

case "$MODE" in
    uninstall)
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
        echo "Starting permission removal for Android user IDs: ${TARGET_USERS[*]}"
        echo ""
        echo "Note: Install-time and system-fixed permissions cannot be removed without root."
        echo ""

        DANGEROUS_PERMISSIONS=$(adb shell pm list permissions -g -d 2>/dev/null | tr -d '\r' | sed -n 's/^  permission://p')
        if [[ -z "$DANGEROUS_PERMISSIONS" ]]; then
            echo "Warning: Cannot list runtime permissions. Some entries may be mislabeled."
            echo ""
        fi

        for user in "${TARGET_USERS[@]}"; do
            echo "Checking permissions for user $user..."
            if ! INSTALLED_PACKAGES=$(list_packages --user "$user"); then
                echo "Error: Cannot list installed packages for user $user: $INSTALLED_PACKAGES" >&2
                PERMISSION_FAILURES=$((PERMISSION_FAILURES + 1))
                STATUS=1
                continue
            fi

            for app in "${PERMISSION_TARGET_APPS[@]}"; do
                if ! grep -Fxq "package:$app" <<< "$INSTALLED_PACKAGES"; then
                    echo "  [NOT INSTALLED] $app"
                    continue
                fi

                echo "Processing: $app"
                remove_app_permissions "$app" "$user" || STATUS=1
                echo ""
            done
        done

        echo "=========================================="
        echo "Permission removal summary"
        echo "=========================================="
        echo "  Runtime permissions revoked:         $PERMISSIONS_REVOKED"
        echo "  System-fixed permissions blocked:    $PERMISSIONS_BLOCKED"
        echo "  Permissions not granted or revocable: $PERMISSIONS_SKIPPED"
        echo "  App ops restricted:                  $APP_OPS_RESTRICTED"
        echo "  Failures:                            $PERMISSION_FAILURES"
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
