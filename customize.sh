ui_print "**************************************"
ui_print "*   Nothing Launcher Port (Fixed)    *"
ui_print "**************************************"

# A non-privileged (data) copy of the launcher crash-loops on AOSP 14+:
# Nothing's icon-pack settings cache writes to Settings.System, which is
# only allowed for privileged apps. Remove any data copy so the priv-app
# from this module takes over cleanly after reboot.
if pm path --user 0 com.nothing.launcher 2>/dev/null | grep -q "^package:/data/"; then
  ui_print "- Removing conflicting data copy of com.nothing.launcher"
  pm uninstall --user 0 com.nothing.launcher
fi

ui_print "- Installed. Reboot now."
ui_print "- After reboot select Nothing Launcher as Home (or it will be set automatically in ~30s)."
