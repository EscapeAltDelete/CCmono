# CCmono

Tap the Control Center speaker to toggle Mono Audio. Blue means on.

**iOS 15–17 · roothide:** Install CCSupport 1.3.13-2+ and the [Actions](https://github.com/EscapeAltDelete/CCmono/actions) `.deb` in Sileo. Respring, then add **Mono Audio** in **Settings → Control Center**.

**Build:** `make package FINALPACKAGE=1` with [roothide Theos](https://github.com/roothide/theos), an arm64e toolchain and the patched iOS 16.5 SDK.

Two-way Settings sync verified on iPadOS 17.0 with 1.0.0. Version 1.0.1 awaits device testing.
