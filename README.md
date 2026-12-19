# CCmono — Mono Audio toggle for Control Center

A minimal jailbreak package that adds a **Mono Audio** tile to Control Center.
Tapping the tile turns the real iOS Accessibility setting
**Settings → Accessibility → Audio/Visual → Mono Audio** on or off — the same
setting, persisted by iOS, so the tile, Settings, and Shortcuts all stay in sync.

It is a single CCSupport module (one bundle, no settings pane) built for
**roothide** (`iphoneos-arm64e`).

## Requirements

- A **roothide** jailbreak on **iOS 15.0 – 17.0** (the package is built and
  targeted primarily at iOS 17.0; see Caveats).
- **CCSupport** (`com.opa334.ccsupport`), available from the roothide
  repository. On roothide it is the roothide build (1.3.13-2 family,
  `iphoneos-arm64e`), which on iOS 17 loads third-party modules from the
  jbroot `Library/ControlCenter/Bundles` directory.
- A tweak-injection runtime providing `mobilesubstrate` (on roothide this is
  normally ElleKit, which provides `mobilesubstrate`). Sileo will pull these
  dependencies in automatically if your repos have them.

## Install (Sileo, iOS 17.0 roothide device)

1. Jailbreak with roothide (e.g. roothide Bootstrap) and open **Sileo**.
2. Make sure the **roothide repository** is added (Bootstrap adds it by
   default) and install/update **CCSupport** from it if prompted — it is a
   declared dependency of this package.
3. Get the `.deb`:
   - From the [Releases](../../releases) page of this repo (tag builds attach
     `com.escapealtdelete.ccmono_<version>_iphoneos-arm64e.deb`), or
   - From a GitHub Actions run: the `CCmono-roothide-deb` workflow artifact.
4. Send the `.deb` to your device (e.g. AirDrop) and open it with **Sileo →
   Install**. Answer any dependency prompts (CCSupport / ElleKit).
5. **Respring** when prompted so SpringBoard loads the new module.
6. Go to **Settings → Control Center**, scroll to *More Controls*, and add
   **Mono Audio**.

## Usage

- Open Control Center and tap the **speaker icon** tile:
  - Highlighted (blue) = Mono Audio **on**.
  - Plain = Mono Audio **off**.
- The state is read live from iOS on every refresh, and the tile refreshes
  itself when the setting changes elsewhere (Settings, Shortcuts), so it
  never shows a stale state.
- Note: in Settings, turning Mono Audio on while Spatial Audio is enabled
  shows a confirmation prompt to turn Spatial Audio off. Like other
  CC toggles, this tile applies the setting directly without that prompt.

Removing the tile: uninstall the package in Sileo (or remove it from
Settings → Control Center first, then uninstall).

## How it works

The bundle (`CCMonoToggle`, a `CCUIToggleModule` subclass from the private
ControlCenterUIKit framework) calls the same functions iOS uses for the
Settings switch, resolved at runtime from `/usr/lib/libAccessibility.dylib`:

- `_AXSMonoAudioEnabled()` — current state (getter, used by `isSelected`)
- `_AXSMonoAudioSetEnabled(int)` — new state (setter, used by `setSelected:`)

These symbols are present in the iOS 17.0 SDK's `libAccessibility.tbd` and
are what `AccessibilitySettings` (`AXAudioController`) uses for the Mono
Audio switch. The tile also observes the
`com.apple.accessibility.monoaudio.status` Darwin notification so changing
the setting in Settings refreshes the tile immediately. If the symbols are
ever unavailable, the code falls back to the underlying
`com.apple.Accessibility` preference (`MonoAudioEnabled`).

Prior art: [shepgoba/CCMonoAudio](https://github.com/shepgoba/CCMonoAudio)
(same mechanism; this package adds a live-reading `isSelected`, a roothide
build, and CI) and the closed-source CCMono 1.0.2.

### Alternative without this package

iOS ships a Shortcuts action “Set Mono Audio”
(`com.apple.AccessibilityUtilities.AXSettingsShortcuts.AXToggleMonoAudioIntent`).
If you already use a shortcut-launcher module (e.g. CCShortcutLauncher /
ShortcutDockCC), you can build a Control Center shortcut tile for it —
no Mono Audio package needed.

## Building

Requires [Theos](https://theos.dev) — specifically the
[**roothide fork**](https://github.com/roothide/theos) (it adds the
`roothide` package scheme and bundles the roothide headers/libs) — plus an
iOS toolchain and SDK. On Linux:

```bash
export THEOS="$HOME/theos"
git clone --recursive https://github.com/roothide/theos.git "$THEOS"
# iOS clang/ld toolchain (L1ghtmann llvm-project) into $THEOS/toolchain
# iPhoneOS16.5.sdk (theos/sdks releases) into $THEOS/sdks
# ldid on PATH (or in the toolchain bin dir)
make clean
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=roothide
```

The `Makefile` already defaults to roothide, `iphone:clang:16.5:15.0`,
`arm64 arm64e`. The output is
`packages/com.escapealtdelete.ccmono_1.0.0_iphoneos-arm64e.deb`
(version from `control`; on a `vX.Y.Z` git tag CI passes `PACKAGE_VERSION`
to match the tag).

GitHub Actions (`.github/workflows/build.yml`, Linux) performs the same
setup — clone roothide/theos recursive, fetch toolchain + iPhoneOS 16.5 SDK,
install ldid, `make package` — uploads the `.deb` as a workflow artifact on
every push/PR, and attaches it to a GitHub Release on `v*` tags. No secrets
are required.

## Caveats

- **Not yet tested on a physical device.** The build is verified by CI
  (compile + packaging + bundle contents), and the Accessibility symbols are
  verified present in the iOS 17.0 SDK, but on-device behavior on iOS 17.0 /
  roothide still needs a real-device check.
- iOS 15–16 support is expected (symbols and CCSupport module format are
  unchanged there, deployment target is 15.0) but is likewise untested;
  iOS 17.0 / roothide is the target.
- Rootless/rootful devices need a different package build
  (`THEOS_PACKAGE_SCHEME=rootless` and `iphoneos-arm64` architecture) —
  this package is roothide-only.
- Requires CCSupport to load the module; if CCSupport is removed, the tile
  disappears and Control Center falls back to the stock configuration.
