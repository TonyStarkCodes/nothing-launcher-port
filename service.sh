#!/system/bin/sh
# Runs 15s after boot. Best-effort permission grants for the ported apps.
# All commands are guarded: failures are silently ignored.

sleep 15

PKG=com.nothing.launcher
WP_PKG=com.nothing.wallpaper
WT_PKG=com.nothing.weather
WG_PKG=com.nothing.hearthstone
CS_PKG=com.nothing.cardservice

# Runtime permissions the port expects pre-granted (as Nothing OS does)
pm grant $PKG android.permission.CAMERA 2>/dev/null
pm grant $PKG android.permission.READ_CONTACTS 2>/dev/null
pm grant $PKG android.permission.READ_CALENDAR 2>/dev/null
pm grant $PKG android.permission.CALL_PHONE 2>/dev/null
pm grant $PKG android.permission.ACCESS_COARSE_LOCATION 2>/dev/null
pm grant $PKG android.permission.ACCESS_FINE_LOCATION 2>/dev/null
pm grant $PKG android.permission.POST_NOTIFICATIONS 2>/dev/null
pm grant $PKG android.permission.READ_MEDIA_VISUAL_USER_SELECTED 2>/dev/null

# Weather app is a split APK (store-updated build dumped from a real Nothing
# OS 5 device); preinstalled apps cannot carry splits, so install as a data app
# via the install-session API (pm install-multiple no longer exists on A17).
# Self-heal: while the module is disabled the port packages vanish, which
# REVOKES the install-time grants of the permissions they define (cardservice
# defines com.nothing.permission.BIND_CARD_SERVICE, normal level, requested by
# weather). pm grant cannot restore install-time perms, so the only fix is to
# reinstall weather - which recomputes them. App data survives (-r, same key).
WT_DIR=${0%/*}/weather
WT_NEED=0
if [ -d "$WT_DIR" ]; then
    if ! pm path $WT_PKG >/dev/null 2>&1; then
        WT_NEED=1
    elif dumpsys package $WT_PKG 2>/dev/null | grep -q "BIND_CARD_SERVICE: granted=false"; then
        WT_NEED=1
    else
        # reinstall when the installed base build differs from the module copy
        # (e.g. a version upgrade flashed over an older module); data survives (-r)
        WT_INST=$(pm path $WT_PKG 2>/dev/null | sed 's/package://' | head -1)
        if [ -n "$WT_INST" ] && [ "$(md5sum "$WT_INST" 2>/dev/null | cut -d' ' -f1)" != "$(md5sum "$WT_DIR/base.apk" 2>/dev/null | cut -d' ' -f1)" ]; then
            WT_NEED=1
        fi
    fi
    if [ "$WT_NEED" = 1 ]; then
        SESS=$(pm install-create -r --user 0 2>/dev/null | grep -oE '[0-9]+' | head -1)
        if [ -n "$SESS" ]; then
            pm install-write $SESS base $WT_DIR/base.apk >/dev/null 2>&1
            pm install-write $SESS arm64 $WT_DIR/split_config.arm64_v8a.apk >/dev/null 2>&1
            pm install-write $SESS en $WT_DIR/split_config.en.apk >/dev/null 2>&1
            pm install-write $SESS ru $WT_DIR/split_config.ru.apk >/dev/null 2>&1
            pm install-write $SESS tr $WT_DIR/split_config.tr.apk >/dev/null 2>&1
            pm install-write $SESS xxhdpi $WT_DIR/split_config.xxhdpi.apk >/dev/null 2>&1
            pm install-commit $SESS >/dev/null 2>&1
        fi
        # A Play-signed data copy (different key) makes -r fail; a hidden
        # package setting survives one `pm uninstall --user 0` and blocks the
        # fresh install, so uninstall TWICE (first hides, second deletes the
        # setting), then install fresh.
        if ! pm path $WT_PKG >/dev/null 2>&1; then
            pm uninstall --user 0 $WT_PKG >/dev/null 2>&1
            pm uninstall --user 0 $WT_PKG >/dev/null 2>&1
            SESS=$(pm install-create --user 0 2>/dev/null | grep -oE '[0-9]+' | head -1)
            if [ -n "$SESS" ]; then
                pm install-write $SESS base $WT_DIR/base.apk >/dev/null 2>&1
                pm install-write $SESS arm64 $WT_DIR/split_config.arm64_v8a.apk >/dev/null 2>&1
                pm install-write $SESS en $WT_DIR/split_config.en.apk >/dev/null 2>&1
                pm install-write $SESS ru $WT_DIR/split_config.ru.apk >/dev/null 2>&1
                pm install-write $SESS tr $WT_DIR/split_config.tr.apk >/dev/null 2>&1
                pm install-write $SESS xxhdpi $WT_DIR/split_config.xxhdpi.apk >/dev/null 2>&1
                pm install-commit $SESS >/dev/null 2>&1
            fi
        fi
    fi
fi

# Nothing Widgets (CardLab, com.nothing.hearthstone) is likewise installed as
# a data app through the install-session API. It cannot ship as a preinstalled
# system app reliably: while the launcher/cardservice/wallpaper priv-app scans
# have always been adopted, the CardLab system copy repeatedly failed to be
# adopted by PackageManager scans (and the module APK is not directly
# installable anyway: its .so libs and resources.arsc need STORED/page-aligned
# repacking for data-app installs). Same self-heal as weather, incl. the
# BIND_CARD_SERVICE install-time grant recompute after module disable cycles.
CL_DIR=${0%/*}/cardlab
CL_NEED=0
if [ -d "$CL_DIR" ]; then
    if ! pm path $WG_PKG >/dev/null 2>&1; then
        CL_NEED=1
    elif dumpsys package $WG_PKG 2>/dev/null | grep -q "BIND_CARD_SERVICE: granted=false"; then
        CL_NEED=1
    else
        # reinstall when the installed build differs from the module copy
        # (e.g. a version upgrade flashed over an older module); data survives (-r)
        CL_INST=$(pm path $WG_PKG 2>/dev/null | sed 's/package://' | head -1)
        if [ -n "$CL_INST" ] && [ "$(md5sum "$CL_INST" 2>/dev/null | cut -d' ' -f1)" != "$(md5sum "$CL_DIR/NothingCardLab.apk" 2>/dev/null | cut -d' ' -f1)" ]; then
            CL_NEED=1
        fi
    fi
    if [ "$CL_NEED" = 1 ]; then
        SESS=$(pm install-create -r --user 0 2>/dev/null | grep -oE '[0-9]+' | head -1)
        if [ -n "$SESS" ]; then
            pm install-write $SESS base $CL_DIR/NothingCardLab.apk >/dev/null 2>&1
            pm install-commit $SESS >/dev/null 2>&1
        fi
        if ! pm path $WG_PKG >/dev/null 2>&1; then
            pm uninstall --user 0 $WG_PKG >/dev/null 2>&1
            pm uninstall --user 0 $WG_PKG >/dev/null 2>&1
            SESS=$(pm install-create --user 0 2>/dev/null | grep -oE '[0-9]+' | head -1)
            if [ -n "$SESS" ]; then
                pm install-write $SESS base $CL_DIR/NothingCardLab.apk >/dev/null 2>&1
                pm install-commit $SESS >/dev/null 2>&1
            fi
        fi
    fi
fi

pm grant $WT_PKG android.permission.ACCESS_COARSE_LOCATION 2>/dev/null
pm grant $WT_PKG android.permission.ACCESS_FINE_LOCATION 2>/dev/null
pm grant $WT_PKG android.permission.ACCESS_BACKGROUND_LOCATION 2>/dev/null
pm grant $WT_PKG android.permission.POST_NOTIFICATIONS 2>/dev/null

pm grant $WG_PKG android.permission.READ_CALENDAR 2>/dev/null
pm grant $WG_PKG android.permission.READ_CONTACTS 2>/dev/null
pm grant $WG_PKG android.permission.ACCESS_COARSE_LOCATION 2>/dev/null
pm grant $WG_PKG android.permission.ACCESS_FINE_LOCATION 2>/dev/null
pm grant $WG_PKG android.permission.ACCESS_BACKGROUND_LOCATION 2>/dev/null
pm grant $WG_PKG android.permission.ACTIVITY_RECOGNITION 2>/dev/null
pm grant $WG_PKG android.permission.BLUETOOTH_CONNECT 2>/dev/null
pm grant $WG_PKG android.permission.READ_MEDIA_IMAGES 2>/dev/null
pm grant $WG_PKG android.permission.READ_MEDIA_VISUAL_USER_SELECTED 2>/dev/null
pm grant $WG_PKG android.permission.POST_NOTIFICATIONS 2>/dev/null
pm grant $WG_PKG android.permission.CAMERA 2>/dev/null

# WRITE_SETTINGS app-op: lets the launcher modify system settings it needs
# (icon pack state) even if it is ever used without privileged status.
appops set $PKG WRITE_SETTINGS allow 2>/dev/null
appops set $PKG LEGACY_STORAGE allow 2>/dev/null
appops set $PKG MANAGE_EXTERNAL_STORAGE allow 2>/dev/null

# Notification listeners (media cards), best effort. Only hearthstone
# (CardLab) ships the MediaNotificationService in the versions we install
# (weather 3.4.1 does not - allowing it just logs "service not found" on
# every listener rebind).
cmd notification allow_listener $WG_PKG/$WG_PKG.mediaplayer.model.MediaNotificationService 2>/dev/null

# v5.0: enable our static RRO overlays mounted via /product/overlay (best-effort)
cmd overlay list --user 0 2>/dev/null | awk '{print $NF}' \
  | grep -iE 'nothing' \
  | while read -r p; do
      cmd overlay enable --user 0 "$p" >/dev/null 2>&1
    done

# v5.1: double-tap-to-lock daemon. The ported launcher cannot call
# PowerManager.goToSleep() (android.permission.DEVICE_POWER is
# signature|role|module - not grantable via privapp whitelist) and the stock
# NothingOSCore binder service does not exist on AOSP. Instead the patched
# launcher emits the trigger log line on every accepted double-tap and this
# root daemon turns it into `input keyevent KEYCODE_SLEEP`. The same pipe also
# serves the "Reload widget database" launcher setting: cardservice keeps an
# open handle on the old DB image after a swap, so a reload needs both the
# card service and the launcher restarted (launcher first, so nothing is
# alive to react to the card connection dying - mirrors a reboot). Respawn the
# logcat pipe if it ever dies.
(
  while true; do
    logcat -v brief -s NothingOSCore:I *:S 2>/dev/null | while IFS= read -r line; do
      case "$line" in
        *"Double tap to lock screen"*)
          input keyevent KEYCODE_SLEEP 2>/dev/null
          ;;
        *"Reload widget db"*)
          am force-stop $PKG >/dev/null 2>&1
          am force-stop $CS_PKG >/dev/null 2>&1
          ;;
        # QS toggle cards (com.nothing.qsbridge): the provider knows the
        # current state and sends the TARGET state; root applies it. Wi-Fi and
        # Bluetooth cannot be toggled by a normal app on A17; torch and DnD
        # are handled app-side (CameraManager / notification policy access).
        *"QS wifi on"*)
          cmd wifi set-wifi-enabled enabled >/dev/null 2>&1
          ;;
        *"QS wifi off"*)
          cmd wifi set-wifi-enabled disabled >/dev/null 2>&1
          ;;
        *"QS bt on"*)
          cmd bluetooth_manager enable >/dev/null 2>&1
          ;;
        *"QS bt off"*)
          cmd bluetooth_manager disable >/dev/null 2>&1
          ;;
      esac
    done
    sleep 2
  done
) &

