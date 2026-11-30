# Nothing Launcher Port (Fixed)

A Magisk / KernelSU module porting the **NothingOS 5.0** launcher experience to **Android 17** AOSP-based ROMs.

- **Version:** `v5.0.5-fix5.8`
- **Target:** Android 17 only

## Credits

- **Original Port:** Shabd Vasudeva (AppsPorter) — [t.me/AndroidPortWorld](https://t.me/AndroidPortWorld)
- **Fixes & Maintenance:** [t.me/lazymiho](https://t.me/lazymiho)

## Features & Included Components

- **Nothing Launcher 5** (`com.nothing.launcher`) with smooth transition patches and a **Hide navigation bar strip** toggle
- **Nothing Widgets (CardLab)** (`com.nothing.hearthstone`) and **Nothing Card Service** (`com.nothing.cardservice`) with full widget picker & media card support
- **Nothing Fonts** (`Ndot`, `LetteraMonoLL`, etc.) merged into `fonts.xml`
- **Double-tap to lock** support via root daemon (`service.sh`)
- **Self-healing installs & permissions** for Weather and CardLab across module updates/re-enables
- **Hybrid `overlayfs` mounting** (`post-fs-data.sh`) for LKM KernelSU / ROMs where magic mount needs assistance

## Requirements

- **Android 17** (AOSP)
- Root access (KernelSU / Magisk / APatch)
- A meta-module for module mounting — **Recommended:** [maxsteeel/nomount](https://github.com/maxsteeel/nomount)

## Installation

1. **Install the Meta Module:** Flash/install [nomount](https://github.com/maxsteeel/nomount) (recommended) in your root manager.
2. **Install the Launcher Port:** Flash `nothing-launcher-port-fixed.zip` in your root manager.
3. **Reboot** your device.
4. **Set Default Home App:** After rebooting, choose **Nothing Launcher** as your default Home app (or go to **Settings → Apps → Default apps → Home app**).
5. **Enjoy!**

## Notes

- Any conflicting user-installed (`/data`) copy of `com.nothing.launcher` is automatically removed during installation (`customize.sh`) so the privileged system copy can run without crashing.
- If you disable/uninstall the module and later re-enable or re-flash it, `service.sh` automatically restores Nothing Weather and CardLab permissions/packages, though desktop widgets may need to be re-added from the widget picker.
