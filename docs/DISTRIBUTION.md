# Distribution

## Identity

| Field | Value |
| --- | --- |
| Product name | Orbiqa Blast |
| Version | 1.0.0 |
| Android package | `com.orbiqa.blast` |
| Android version code | 2 |
| macOS bundle ID | `com.orbiqa.blast` |
| Project icon | `res://icon.svg` |
| Platform icon | `res://assets/art/icon_1024.png` |
| Copyright | Copyright (c) 2026 Orbiqa |

The icon is self-authored. Windows and macOS export presets use the 1024 px PNG. Godot converts it to ICO and ICNS during export.

## Before export

1. Install the Godot 4.7.2 export templates.
2. For Android, install JDK 17 and Android SDK platform 36 and build tools 36.0.0.
3. Set the Java and Android SDK paths in Godot Editor Settings > Export > Android.
4. Run the tests in [README.md](../README.md).

The desktop and Web exports use the prebuilt templates. The Android export does not use the Gradle build.

## Build commands

```sh
godot --headless --path . --export-release "Windows" build/windows/orbiqa-blast.exe
godot --headless --path . --export-release "Linux" build/linux/orbiqa-blast.x86_64
godot --headless --path . --export-release "macOS" build/macos/orbiqa-blast.zip
godot --headless --path . --export-release "Web" build/web/index.html
godot --headless --path . --export-debug "Android" build/orbiqa-blast.apk
```

Output:

| Target | Files | Notes |
| --- | --- | --- |
| Windows | `orbiqa-blast.exe`, `orbiqa-blast.pck` | x86_64, unsigned |
| Linux | `orbiqa-blast.x86_64`, `orbiqa-blast.pck` | x86_64 |
| macOS | `orbiqa-blast.zip` | Universal app, unsigned |
| Web | `index.html`, `index.js`, `index.wasm`, `index.pck`, worklets | Single-threaded |
| Android | `orbiqa-blast.apk` | Arm64, debug signed, target SDK 36 |

The `build/` directory is ignored by Git.

## Windows

The preset writes version 1.0.0.0 metadata to the executable. Code signing is disabled. To sign, set `codesign/enable=true` and provide an identity and certificate in the preset or environment.

## Size

The game PCK is about 600 KB. The Godot runtime makes up almost all of each binary.

| Target | Raw file | Download archive |
| --- | --- | --- |
| Windows | 105 MB | 39 MB ZIP |
| Linux | 71 MB | 30 MB ZIP |
| macOS universal | 59 MB ZIP | 59 MB ZIP |
| Web | 38 MB WASM | 12 MB ZIP |
| Android | 29 MB APK | 29 MB APK |

Run `tools/package.sh` after the exports. It writes the download archives to `build/archives`.

The Web archive is the Itch.io upload. The 38 MB WASM file compresses to about 12 MB. The browser downloads the compressed form when the host enables HTTP compression. The Web build needs no threads or cross-origin isolation headers.

A custom Godot build can remove unused engine modules and reduce the raw binaries. That is a separate toolchain and not part of this project. Reducing the desktop raw size below the official template is not possible without it. The macOS template is universal, so the ZIP contains both Apple Silicon and Intel code.

The Android APK is debug signed. A release-template APK is about 27 MB. A store release needs a release keystore and the release export preset.

## Linux

The preset writes an x86_64 binary and separate PCK. Ship both files in the same directory. Add a desktop entry and the icon if you package the game for a repository.

## macOS

The zip contains `Orbiqa Blast.app`. The app is unsigned and not notarized. For public distribution:

1. Set `codesign/codesign` to Ad-hoc or Developer ID.
2. Set the identity and Apple team ID.
3. Enable notarization and provide Apple credentials.
4. Sign and notarize the app, then rebuild the zip.

Gatekeeper may block the unsigned build. Local development can run it from the terminal or after the user allows it.

## Web and Itch.io

Upload the contents of `build/web` as a ZIP. The entry point is `index.html`.

- The build is single-threaded. Itch.io does not need `Cross-Origin-Opener-Policy` or `Cross-Origin-Embedder-Policy` headers.
- The Web build uses the Compatibility renderer. WorldEnvironment glow is desktop-only. Additive glow sprites, vignette, MSAA, and sharpening work without a plugin.
- Audio starts after the first user click because browsers block autoplay.
- The virtual keyboard is disabled. The game needs a mouse or touch.
- Fullscreen uses the browser Fullscreen API. It needs a user action.
- The canvas uses a 16:9 frame in landscape and fills the viewport in portrait. Set the Itch.io embed to **1280×720** or **960×600** for the intended size.
- **Quit Run** saves run statistics and returns to the main menu. This avoids `get_tree().quit()`, which can freeze the browser canvas.

## Android

The current APK is debug signed with the local debug keystore. The shared export preset leaves `keystore/debug` blank, so set it to your local debug keystore before an Android debug export. Replace the key for a store release:

1. Create a release keystore.
2. Set `keystore/release`, `keystore/release_user`, and `keystore/release_password`.
3. Build with `--export-release "Android" build/orbiqa-blast.apk`.
4. Verify with `apksigner verify --print-certs`.

The APK targets SDK 36, uses arm64, enables immersive mode, and requests VIBRATE. The device rotates between portrait and landscape. Test touch, Back, audio, lighting, safe areas, and a physical gamepad on a Vulkan-capable phone.

The Godot 4.7.2 template reports a missing `mipmap/themed_icon` resource during manifest checks. The normal adaptive icon is present and the launcher shows the custom icon. This is a template quirk, not a project asset error.
