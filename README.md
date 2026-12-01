![Orbiqa Blast banner](./docs/Banner.webp)

# 🧩 Orbiqa Blast — A brighter block puzzle

[![Godot](https://shieldcn.dev/badge/Godot-4.7.2-478cbf.svg?variant=branded&size=xs&logo=godotengine)](https://godotengine.org)
[![Windows](https://shieldcn.dev/badge/Windows-0078D6.svg?variant=branded&size=xs&logo=ri:FaWindows)](https://kurutodenzeru.itch.io/orbiqa-blast)
[![Linux](https://shieldcn.dev/badge/Linux-FCC624.svg?variant=branded&size=xs&logo=linux)](https://kurutodenzeru.itch.io/orbiqa-blast)
[![macOS](https://shieldcn.dev/badge/macOS-000000.svg?variant=branded&size=xs&logo=apple)](https://kurutodenzeru.itch.io/orbiqa-blast)
[![Web](https://shieldcn.dev/badge/Web-2F6FED.svg?variant=branded&size=xs&logo=html5)](https://kurutodenzeru.itch.io/orbiqa-blast)
[![Android](https://shieldcn.dev/badge/Android-3DDC84.svg?variant=branded&size=xs&logo=android)](https://kurutodenzeru.itch.io/orbiqa-blast)
[![Play on Itch.io](https://shieldcn.dev/badge/Itch.io-Play%20now-fa5c5c.svg?variant=branded&size=xs&logo=itchdotio)](https://kurutodenzeru.itch.io/orbiqa-blast)

An 8×8 block puzzle that grows to 10×10. Place three-piece groups, clear rows and columns, chain combos, and use earned field powerups. The game art, UI, and audio are original and procedural. Third-party fonts and controller glyphs are credited below.

## 🎯 What this is, and why you would play it

| Feature | What it gives you |
|---|---|
| **Easy to start** | Tap or drag a piece. The board shows every valid cell. |
| **One more run** | Combo chains, perfect clears, and a crown for your best score. |
| **Powerups** | Bomb, Triple Beam, Color Blast, Cross Blast, and Hammer attach to filled blocks. Tokens arrive every 3 lines and queue at the cap. |
| **Growing board** | The grid grows from 8×8 to 9×9 at 1,500 points and 10×10 at 5,000. |
| **Pressure curve** | After the grid cap, heavier pieces become common and the combo window tightens. |
| **Plays your way** | Touch, mouse, keyboard, and gamepad share one input path. Right-click rotates a dragged piece. Xbox, PlayStation, and Nintendo glyphs switch automatically. |
| **Looks alive** | Animated menus, layered board art, soft lights, particles, and glossy blocks. |
| **Sounds alive** | A procedural music loop, layered effects, reverb, and a master limiter. |
| **Fits your setup** | Four settings tabs cover audio, display, accessibility, and controls. |
| **Progress** | Statistics track best combo, field powerup use, perfect clears, and the largest grid. A local leaderboard keeps the top runs. |
| **No accounts** | No ads, no online service, and no telemetry. |

The base rules start from the standard Block Blast loop, with free piece rotation. The name, art, UI, sounds, and music are original.

## ⚡ Quick Start

Open the folder in Godot 4.7.2, or run:

```sh
godot --path .
```

The menu is `scenes/main_menu.tscn`. The game is `scenes/game.tscn`.

> **Editor note:** set Editor Settings → Run → Window Placement → Game Embed Mode to **Embed Game** for the editor Game tab. The project window override is **1280×720**, so the embedded view uses the wide layout at a readable size. Set it to **Disabled** for a standalone window and fullscreen tests. The Web canvas follows a wide frame in landscape and fills the screen in portrait.

New players start a short interactive tutorial. It teaches placing, rotation, a row clear, all five powerups, and undo. Use **HOW TO PLAY** to replay it at any time. The first Play starts it automatically.

## 🕹️ Controls

| Action | Touch and mouse | Keyboard | Gamepad |
|---|---|---|---|
| Select piece | Tap or drag a tray piece | `1` `2` `3`, or `Q` / `E` | LB / RB, then A |
| Rotate piece | **ROTATE** button, tap the selected tray piece again, or right-click it | `T` | X / Square / Y (Nintendo) |
| Aim | Drag, or hover with the mouse | Arrow keys or WASD | D-pad or left stick |
| Place | Release, click, or tap a valid cell | Space or Enter | A / Cross / B (Nintendo) |
| Cancel | Tap the tray shelf outside a well | Esc or Backspace | B / Circle / A (Nintendo) |
| Pause | Gear button | P, or Esc with no piece | Start |
| Undo | Bottom **UNDO** button on touch devices | `Z` | Back / Select |
| Field powerup | Tap a marked block | `F` or clear its line | Y / Triangle / X (Nintendo), right stick click, or clear its line |
| Fullscreen | Settings checkbox | F11 | Rebind the Fullscreen action |
| Restart | Pause menu, or game over panel. The game asks first. | R | Focused button |

The game pauses when the window loses focus. Bindings and settings live in `user://save.json`, including fullscreen. The Settings panel uses tabs. Touch devices add a **Touch** tab for large buttons, the rotate button, and a left-handed bottom dock. Display covers fullscreen, MSAA, sharpening, and texture filtering. The Audio tab includes a place and clear preview. The Controls tab shows a controller map only after a pad connects.

Touch devices put **UNDO** and **ROTATE** in a bottom dock near the thumbs. The hint bar stays on desktop.

Keyboard users get two rows of keycaps for Move, Place, Cancel, Field, Rotate, and Undo in the bottom hint bar. The caps follow rebindings.

The in-game pause and game-over panels have **Quit Run**, not a Main Menu shortcut. Quit Run saves the current statistics and asks for confirmation. On the Web, Quit returns to the main menu because a browser tab cannot close itself; the dialog says so. This also removes the old `get_tree().quit()` freeze on Web.

Every 5 cleared lines attaches a random field powerup to a filled block. Tap the marked block or clear its line to trigger it. Bomb clears a 3x3 area, Triple Beam clears three rows, and Color Blast clears one block color. The **UNDO** button, `Z`, or Back restores the last action without a charge. Each tray piece rotates freely in 90-degree steps. Rotation has no charge and no inventory.

## 📊 Scoring

| Event | Points |
|---|---|
| Place a cell | **1** per cell |
| Clear N lines | **10 × N²** |
| Combo | Line points × combo level, capped at **8** |
| Perfect clear | **+300** when the board empties |
| Field powerup | **4** per cleared cell, plus a perfect-clear bonus if it empties the board |

The grid expands to **9×9** at 1,500 points and **10×10** at 5,000 points. The board keeps every block when it grows. The combo survives two placements without a clear. The best score, best combo, run totals, field powerup use, and settings persist.

## 🧱 How it is built

The rules and the screen are separate. `Game` acts as the referee, the core scripts hold the rules, and the views only draw. The tray deals three random pieces from the 33-piece catalog. A fairness rule keeps one fitting piece when the board allows it, including rotations. That makes the game testable and leaves a clean door for the future Difference.

Read [ARCHITECTURE.md](./ARCHITECTURE.md) for the diagram and a plain-language walkthrough. The rules resource is `resources/ruleset_standard.tres`. The piece catalog is [docs/SHAPES.md](./docs/SHAPES.md).

## 📦 Downloads

| Target | Raw file | Download archive |
|---|---|---|
| Windows x86_64 | 105 MB | **39 MB** |
| Linux x86_64 | 71 MB | **30 MB** |
| macOS universal | 60 MB | **60 MB** |
| Web / Itch.io | 38 MB WASM | **12 MB** |
| Android arm64 | 30 MB APK | **30 MB** |

The game data is about 2.4 MB. The Godot runtime is most of each desktop and Android binary. All exports and archives stay in `build/`.

```sh
godot --headless --path . --export-release "Windows" build/orbiqa-windows.exe
godot --headless --path . --export-release "Linux" build/orbiqa-linux.x86_64
godot --headless --path . --export-release "macOS" build/orbiqa-macos-universal.zip
godot --headless --path . --export-release "Web" build/index.html
tools/package.sh
```

For the Android debug APK:

```sh
godot --headless --path . --export-debug "Android" build/orbiqa-blast.apk
adb install -r build/orbiqa-blast.apk
```

The package is `com.orbiqa.blast`, version `1.0.0` (code 4), arm64, target SDK 36. Signing, notarization, and Itch.io notes are in [docs/DISTRIBUTION.md](./docs/DISTRIBUTION.md).

The Web build is the playable HTML. Upload `build/orbiqa-web.zip` to Itch.io, and keep `index.html` as the entry point. It is single-threaded and needs no special headers. WorldEnvironment glow is desktop-only; additive glow sprites, vignette, MSAA, and sharpening work on the web.

The desktop window, editor Game tab, and wide Web view use a **1280×720** frame. On a wide screen the Web canvas keeps a 16:9 frame; a portrait browser fills the screen. Set an Itch.io embed to **1280×720** (or **960×600**) for the intended size. Quit on Web returns to the main menu instead of stopping the browser loop.

## 🧪 Tests

```sh
godot --headless --path . --script res://tests/test_core.gd
godot --headless --path . --script res://tests/game_test.gd
godot --headless --path . --script res://tests/settings_panel_test.gd
godot --headless --path . --script res://tests/statistics_test.gd
godot --headless --path . --script res://tests/leaderboard_test.gd
godot --path . --script res://tests/input_test.gd
godot --path . --script res://tests/drag_test.gd
godot --path . --script res://tests/layout_test.gd
godot --path . --script res://tests/perf_test.gd
```

Run the pointer, screenshot, layout, and performance tests in a window. The headless window is 64 × 64, so pointer coordinates do not match.

## 🎨 Look and feel

- Animated gradient, drifting aurora bands, floating blocks, orbital lights, shooting streaks, and sparkles behind the menu and board.
- Layered board frame, rim glow, checker cells, and glossy rounded blocks.
- Tray shelf with piece wells, shadows, and hover lift.
- Glass score, best, pause, and hint cards.
- A two-row keyboard hint bar with keycap icons for Move, Place, Cancel, Field, Rotate, and Undo.
- Line flashes, rings, dust, score pops, screen shake, and haptics.
- Layered effects with reverb, a procedural music loop, and a master limiter.
- Settings tabs for Audio, Display, Accessibility, and Controls, plus Touch on mobile.
- An interactive How to Play run for placement, rotation, row clears, powerups, and undo.
- Large center-screen announcements for powerups and run events.
- MSAA, a light sharpen pass, smooth or crisp textures, and a native vignette.
- Subtle panel, button, and text shadows with consistent falloff.
- Free 90-degree rotation for every tray piece. Undo is a default action.
- A Statistics screen for best runs, best grid, perfect clears, and powerup use.
- Field powerup banners, trigger previews, and combo feedback.
- Original field powerup icons and a clean drag ghost without additive glow.
- Field powerup badges attach to blocks. The Color token is a rainbow disco ball.
- The drag ghost follows the pointer freely and settles into the grid on release.
- The default Undo button, `Z`, and Back restore the last action without a charge.
- Reduced motion, colorblind palette, and haptics toggles.

## 📄 Licenses

- **Code:** no license file is set yet.
- **Font:** Lilita One, SIL Open Font License 1.1.
- **Controller and keyboard art:** Kenney Input Prompts, CC0. Local builds also use the Pixlyee Control Pack. Its files stay out of this repository under its no-redistribution license.
- **Blocks, particles, SFX, music, banner:** procedural and self-authored.

Lilita One replaces Fredoka for a heavier, arcade-style look. Clear effects add a pulse to the backdrop. See [docs/CREDITS.md](./docs/CREDITS.md) and [docs/GRAPHICS.md](./docs/GRAPHICS.md).

## 🚧 Status

Windows, Linux, macOS, Web, and Android builds are in place. The Web menu and game render in Chromium at a 16:9 frame; portrait browsers use the full screen. Quit on Web returns to the menu, so the old browser freeze cannot happen. The Android APK is debug signed. A physical Android pass and a physical gamepad pass are still pending.

The Difference is reserved for `Ruleset`. The base game stays playable and tested while the twist is added.

## 📚 Docs

| Doc | What it covers |
|---|---|
| [ARCHITECTURE.md](./ARCHITECTURE.md) | How the game works, for readers and players |
| [docs/SHAPES.md](./docs/SHAPES.md) | The 33-piece catalog |
| [docs/POWERUPS.md](./docs/POWERUPS.md) | Powerup design and research notes |
| [docs/DISTRIBUTION.md](./docs/DISTRIBUTION.md) | Builds, signing, notarization, and Itch.io |
| [docs/ITCH.md](./docs/ITCH.md) | Itch page copy, promo images, screenshots, and description |
| [docs/CREDITS.md](./docs/CREDITS.md) | Asset sources and licenses |
| [docs/GRAPHICS.md](./docs/GRAPHICS.md) | Lit removal, display settings, fonts, and shadows |
