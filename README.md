# SRB2 for iOS (unofficial)

An **unofficial** iOS port of [Sonic Robo Blast 2](https://srb2.org/) v2.2.15,
built on the community Android port. It runs through SDL2 (OpenGL ES 2.0 and
software renderers), keeps the Android port's on-screen touch controls (with
smaller buttons by default), and stores everything you add in the Files app.

> **Not affiliated with SEGA, Sonic Team, or Sonic Team Junior.** Sonic the
> Hedgehog and related characters are trademarks of SEGA. This is a free,
> non-commercial fan port of a free fan game. Do not sell it.

## Installing (sideloading)

GitHub Actions builds an **unsigned** `.ipa` on every push to `main`
(download it from the run's *Artifacts*) and attaches it to a GitHub Release
for every `v*` tag.

| Tool | How |
| --- | --- |
| **AltStore / SideStore** | My Apps → `+` → pick `SRB2-iOS-…-unsigned.ipa`. Re-signed with your Apple ID (free accounts: refresh every 7 days). |
| **Sideloadly** | Drag the `.ipa` in, enter your Apple ID, Start. |
| **TrollStore** | Open the `.ipa` with TrollStore → Install (the binary is ad-hoc signed, no expiry). |

Requirements: iPhone/iPad on **iOS 14 or newer**, arm64 (A7 or later).
The app runs in landscape only. MFi / Xbox / PlayStation controllers work
through SDL.

The bundle id is a placeholder, `org.srb2.ios.unofficial`. AltStore and
Sideloadly usually rewrite it for free Apple IDs. To change it, edit
`SRB2_IOS_BUNDLE_ID` in `src/ios/CMakeLists.txt` or pass
`SRB2_IOS_BUNDLE_ID=com.you.srb2` to `ios/build-app.sh`.

## Where your files are (Files app)

Open **Files → On My iPhone (or iPad) → SRB2**. That folder is the app's
`Documents` directory, and it is SRB2's home folder (`srb2home`):

| Path in Files | What goes there |
| --- | --- |
| `SRB2/addons/` | Your add-ons (`.pk3`, `.wad`, `.lua`, `.soc`). The in-game **Add-ons** menu opens here. |
| `SRB2/DOWNLOAD/` | Files downloaded automatically when joining netgames |
| `SRB2/logs/` | `log-YYYY-MM-DD_HH-MM-SS.txt` for every launch (attach these to bug reports) |
| `SRB2/screenshots/` | Screenshots (`screenshot` console command or a bound key/controller button) |
| `SRB2/movies/` | GIF / APNG recordings |
| `SRB2/luafiles/` | Files written by Lua add-ons (`io.open`) |
| `SRB2/touchlayouts/` | Saved custom touch-control layouts |
| `SRB2/config.cfg` | Settings and controls |
| `SRB2/gamedata.dat`, `SRB2/srb2sav*.ssg` | Unlocks, records and save files |

All of these folders are created on first launch, so they show up in Files
right away. To back up your progress, copy `config.cfg`, `gamedata.dat` and
the `.ssg` files.

### Game data

The release `.ipa` **bundles the official SRB2 2.2.15 game data**
(`srb2.pk3`, `zones.pk3`, `characters.pk3`, `music.pk3`), downloaded by CI
from the official Sonic Team Junior release
([SRB2_release_2.2.15](https://github.com/STJr/SRB2/releases/tag/SRB2_release_2.2.15))
and checked against the engine's MD5 hashes.

Lookup order at launch:
1. inside `SRB2.app` (bundled data),
2. `Files → On My iPhone → SRB2` (Documents).

So a build made without bundled data (`bundle_assets: false`, or a local
build without an asset dir) still works: copy those four files from the
official SRB2 2.2.15 release into the SRB2 folder in Files and relaunch.
`android.pk3` (touch-control graphics and the mobile title screen from the
Android port) and `splash.png` are always shipped inside the app.

## Touch controls and button size

The on-screen controls are the Android port's touch code (`src/ts_*.c`),
unchanged except for the default size. **Out of the box, the buttons, d-pad and
joystick are about 70% of the Android port's size.**

* The default lives in one constant, `TOUCH_DEFAULT_GUISCALE` in
  [`src/ts_main.h`](src/ts_main.h): `"0.525"` (Android default `0.75` × 0.70).
  It is the default value of the `touch_guiscale` cvar.
* In game: **Options → Touch Screen Options… → Touch Controls… → Preset →
  Size**. Slide it to taste; the range is now 0.25 to 3.0 (Android allowed
  down to 0.5).
* Console: `touch_guiscale 0.6` (any value from 0.25 to 3).
* `touch_scalemeta Yes/No` sets whether the pause/console buttons follow the
  same size.
* **Customize…** under the same menu lets you move and resize each button,
  and layouts are saved to `SRB2/touchlayouts/`.

Your saved `config.cfg` keeps whatever size you chose; the new default only
applies to fresh installs or after resetting the option.

## Building

### CI (recommended)

[`.github/workflows/ios.yml`](.github/workflows/ios.yml) runs on
`macos-latest`:

1. `ios/build-deps.sh` builds static arm64 / iOS 14 SDL2 2.32.10,
   SDL2_mixer 2.8.1 and libpng 1.6.44 (zlib comes from the iOS SDK). The
   result is cached.
2. `ios/fetch-assets.sh` downloads and verifies the 2.2.15 game data.
3. `ios/build-app.sh` configures the CMake iOS target, builds `SRB2.app`,
   adds icons, ad-hoc signs it and zips `Payload/SRB2.app` into an
   unsigned `.ipa`.

You can run it manually (*Actions → iOS (unsigned IPA) → Run workflow*) and
choose whether to bundle game data and whether to try the experimental curl
build. Push a tag such as `v2.2.15-ios1` to publish a release.

### Locally on a Mac

```sh
brew install cmake ninja
ios/build-deps.sh build-deps/prefix
ios/fetch-assets.sh build-assets          # optional
ios/build-app.sh build-deps/prefix dist build-assets
# -> dist/SRB2.ipa
```

The iOS target is plain CMake (`-DCMAKE_SYSTEM_NAME=iOS`), see
`src/ios/CMakeLists.txt`. You can also generate an Xcode project with
`-G Xcode` using the same cache variables as `ios/build-app.sh`.

### Desktop (Linux) build of the same code

The same sources build as a desktop SDL2 game with the touch code enabled,
which is handy for testing:

```sh
cmake -S . -B build -G Ninja -DSRB2_CONFIG_USE_CURL=OFF
cmake --build build
```

(`-mouseastouchscreen` makes the mouse act as a finger.)

## What is different from the Android port

* New iOS platform layer: `src/ios/` (UIKit entry point, bundle and
  Documents paths, folder creation, GLES header shims, Info.plist, CMake
  target).
* `srb2home` is `Documents` (via `DEFAULTDIR "Documents"`), so config, saves,
  add-ons, downloads, logs, screenshots and movies all show up in Files.
* Game data is looked up in the app bundle, then Documents.
* App lifecycle: rendering stops as soon as iOS sends the app to the
  background (iOS kills apps that draw with OpenGL ES in the background);
  the home indicator is dimmed so edge swipes don't leave the game.
* Smaller default touch controls (see above).
* CMake: the GLES2 / touch configuration that the Android and Makefile
  builds use, plus a working curl-less build (`SRB2_CONFIG_USE_CURL`).

### Disabled on iOS

| Feature | Status | Effect |
| --- | --- | --- |
| libcurl | **Off by default** (experimental opt-in in CI) | No HTTP master server: the online server browser is empty. Join netgames by IP (`connect <address>`) or on LAN. Add-on downloads from servers still work through the normal in-game transfer, just not the HTTP fast path. |
| libgme | Off | No `.vgm/.vgz/.nsf`-style music from add-ons (game music is OGG and plays normally). |
| libopenmpt | Off | No tracker music (`.mod/.xm/.it/.s3m`) from add-ons. |
| miniupnpc | Off | No automatic UPnP port forwarding when hosting. |
| Mumble positional audio | Off | Desktop-only feature. |

SDL2_mixer is built with its built-in codecs only: OGG Vorbis (stb_vorbis),
FLAC (dr_flac), MP3 (minimp3), WAV and MIDI (Timidity, needs patches).

## Known limitations

* This port is new: it compiles on Linux and the CI builds the iOS app, but
  device testing is still limited. Please report issues with your
  `SRB2/logs/` file attached.
* OpenGL ES is deprecated on iOS but still supported up to iOS 18; SRB2 uses
  it through SDL2 like the Android port does.
* Free Apple ID sideloads expire after 7 days (AltStore can refresh them).

## Credits

* **Sonic Team Junior**: Sonic Robo Blast 2
  (<https://srb2.org>, <https://github.com/STJr/SRB2>).
* **Lactozilla and the SRB2-Mobile / SRB2 Android contributors**: the
  Android port, its touch controls, GLES renderer and `android.pk3`
  (<https://github.com/SRB2-Mobile/SRB2-Android>).
* **bitten2up**: the maintained 2.2.15 Android fork this port is based on
  (<https://github.com/bitten2up/SRB2-Android>, branch `bitten-master`,
  commit `17df2ed9c878b024a3a75b27202f1682142208b3`).
* SDL2 / SDL2_mixer (zlib license), libpng (libpng license), zlib.
* The iOS port layer in `src/ios/`, `ios/` and the workflow.

The original Android port README is kept as
[`README-ANDROID-PORT.md`](README-ANDROID-PORT.md).

## License

GPL-2.0, like SRB2 and the Android port. See [`LICENSE`](LICENSE) and
[`assets/LICENSE-3RD-PARTY.txt`](assets/LICENSE-3RD-PARTY.txt). The bundled
game data is distributed under Sonic Team Junior's terms in its
`LICENSE.txt`. Source for every binary build is this repository.
