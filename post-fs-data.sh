#!/system/bin/sh
# Hybrid overlay mount: LKM KernelSU on some ROMs (AxionAOSP) does not apply module
# magic mounts, so we mount our /system additions ourselves at post-fs-data,
# before PackageManager scans the partitions.
#
# Method: overlayfs per target dir, tmpfs upper (f2fs upper is not supported by
# the kernel's overlayfs). Our files are copied directly into the upper (avoids
# SELinux write denial on /system paths), relabeled to system_file, then the
# overlay is mounted. Unmounted automatically on reboot; idempotent if re-run.
MODDIR=${0%/*}
[ -d "$MODDIR/system" ] || exit 0

STAGE="$MODDIR/.stage"
umount "$STAGE" 2>/dev/null
rm -rf "$STAGE" 2>/dev/null
mkdir -p "$STAGE"
mount -t tmpfs -o size=384m,mode=0755 tmpfs "$STAGE" || exit 0

mount_overlay() {
    T="$1"; S="$2"; N="$3"
    [ -d "$T" ] || return 0
    [ -d "$S" ] || return 0
    grep -q " $T overlay " /proc/mounts && return 0
    mkdir -p "$STAGE/up/$N" "$STAGE/wk/$N"
    cp -a "$S/." "$STAGE/up/$N/" || return 0
    chcon -R u:object_r:system_file:s0 "$STAGE/up/$N" 2>/dev/null
    mount -t overlay overlay -o "lowerdir=$T,upperdir=$STAGE/up/$N,workdir=$STAGE/wk/$N" "$T"
}

mount_overlay /system/priv-app  "$MODDIR/system/priv-app"  priv-app
mount_overlay /system/app       "$MODDIR/system/app"       app
mount_overlay /system/fonts     "$MODDIR/system/fonts"     fonts
mount_overlay /system/etc       "$MODDIR/system/etc"       etc
mount_overlay /product/overlay  "$MODDIR/system/product/overlay" product-overlay
