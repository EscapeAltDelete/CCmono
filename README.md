# CCmono

One Control Center tile for **Settings → Accessibility → Audio/Visual → Mono Audio**. Tap the speaker to toggle it. Blue means on.

## Install with Sileo

Requires roothide with tweak injection into SpringBoard and Settings. Bootstrap alone is insufficient.

1. Install [roothide CCSupport](https://roothide.github.io/) 1.3.13-2 or newer and ElleKit.
2. Download the `iphoneos-arm64e.deb` from [Releases](https://github.com/EscapeAltDelete/CCmono/releases) or unzip `CCmono-roothide-deb` from [Actions](https://github.com/EscapeAltDelete/CCmono/actions/workflows/build.yml).
3. Open the `.deb` in Sileo, install, respring, then add **Mono Audio** in **Settings → Control Center**.

Targets iOS 15–17, primarily 17.0. CI checks the package. Live audio, persistence and Settings sync still need device testing. The tile reads UIKit’s state and calls the private `_AXSMonoAudioSetEnabled` setter directly; it skips any Spatial Audio confirmation.

## Build

With `$THEOS` pointing to [roothide/Theos](https://github.com/roothide/theos), an arm64e-capable toolchain, ldid and the patched iOS 16.5 SDK:

```sh
make package FINALPACKAGE=1
```

Find the `.deb` in `packages/`. Pushing a matching `vX.Y.Z` tag publishes it to Releases.
