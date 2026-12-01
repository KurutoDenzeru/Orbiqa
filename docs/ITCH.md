# Itch.io page copy

## Short description or tagline

A bright 8x8 block puzzle with free rotation, field powerups, and combo chases.

## Cover image

Use `docs/itch/cover-630x500.png` for the Itch upload. `docs/itch/cover.png` is the 1260 x 1000 source with the same 630 x 500 ratio. It uses the same title-led layout as the social image.

## Page theme

Use these values in the Itch page theme editor.

| Field | Value |
|---|---|
| BG | `#0b1230` |
| BG2 | `#151f44` |
| Text | `#f3f6ff` |
| Link | `#ffc400` |
| Font | Lato |
| Size | Large |
| Screenshots | Auto |
| Banner | `docs/Banner.png` |
| Background | `docs/itch/theme/page-background-1920x1080.png` |
| Embed BG | `docs/itch/theme/embed-background-1920x1080.png` |

`More options` suggestions: border `#2b3b6d`, button `#ffc400`, button text `#08102a`.

## Promotional images

Upload these under **Metadata → Promo images**.

| Field | File | Size | Notes |
|---|---|---|---|
| Social media image | `docs/itch/promo/orbiqa-social-1200x630.png` | 1200 × 630 | 2× the 600 × 315 preview size. Used for link previews. |
| Favicon | `docs/itch/promo/orbiqa-favicon-32.png` | 32 × 32 | Square. The 256 px source is in the same folder for other stores. |
| Wide cover | `docs/itch/promo/orbiqa-wide-2100x900.png` | 2100 × 900 | 21:9. Uses the same title-led layout as the social image. |
| Logo | `docs/itch/promo/orbiqa-logo-1200x400.png` | 1200 × 400 | Transparent PNG. Legible on light and dark backgrounds. |

Every file stays below Itch's 3 MB image limit.

## Screenshots

| Order | File | Size | Caption |
|---|---|---|---|
| 1 | `docs/itch/screenshot-1-menu.png` | 1280 x 720 | The title screen and best-score badge. |
| 2 | `docs/itch/screenshot-2-gameplay.png` | 1280 x 720 | A field Bomb token waiting on the board. |
| 3 | `docs/itch/screenshot-3-controller.png` | 1280 x 720 | PlayStation glyphs switch in automatically. |
| 4 | `docs/itch/screenshot-4-settings.png` | 1280 x 720 | Four tabs with the keyboard map. |
| 5 | `docs/itch/screenshot-5-clear.png` | 1280 x 720 | Line-clear flash, ring, and block dust. |

## Description

# A brighter block puzzle

Fit three pieces. Clear rows and columns. Keep the chain alive.

Orbiqa Blast is a bright, tactile 8x8 block puzzle. Place three-piece groups, clear full rows and columns, and chase combo chains on a board that grows to 9x9 and 10x10. Every tray piece rotates freely, so a tight board is a puzzle, not a dead end.

### What makes it different

- **Free 90-degree rotation.** Tap the selected piece again, right-click it, press T, or press X on a gamepad.
- **Interactive How to Play.** A short guided run teaches placement, rotation, a row clear, every powerup, and undo.
- **Field powerups, no inventory.** Every 3 cleared lines earns a Bomb, Triple Beam, Color Blast, Cross Blast, or Hammer token. Active tokens cap at four. Extra tokens wait in a queue.
- **Combo control.** Line points scale with the combo level up to 8. The chain survives two placements without a clear.
- **Perfect clear bonus.** Emptying the board adds 300 points.
- **Undo that respects the run.** Restore the board, tray, score, and field token state from the last scored action.
- **Readable controller support.** Xbox, PlayStation, and Nintendo glyphs switch automatically. All four face buttons are bound.
- **A growing board.** Reach 9x9 at 1,500 points and 10x10 at 5,000.
- **Pressure curve.** After 10x10, heavier pieces become common and the combo window tightens.
- **Local leaderboard.** Save a name with each finished or quit run. The top runs stay on your device.

### How to play

Place a piece anywhere it fits. Complete a row or column to clear it. Clear multiple lines at once for a larger score. Keep the tray moving and build the combo. When no piece fits, use a marked field token to reopen the board.

### Controls

- **Touch:** drag or tap to place. Tap the selected tray piece again to rotate. Tap the tray shelf to cancel.
- **Mouse:** drag or tap to place. Right-click a tray piece to rotate. Right-click while dragging to rotate the active piece.
- **Keyboard:** arrows or WASD move, Space or Enter places, Esc cancels, T rotates, F triggers a field powerup, Z undoes.
- **Gamepad:** A / Cross places, B / Circle cancels, X / Square rotates, Y / Triangle triggers a field powerup, LB / RB cycles pieces, Start pauses, Back / Select undoes.

### Made with care

- Original blocks, UI, particles, sound effects, and procedural music.
- Font: Lilita One, SIL Open Font License 1.1.
- Controller prompts and keyboard art: Kenney Input Prompts, CC0, plus original X/Y and PlayStation glyphs.
- Built with Godot 4.7.2.
- Windows, Linux, macOS, Web, and Android builds.
- No accounts, ads, or telemetry.

## Engines and tools

- **Engine:** Godot 4.7.2 stable.
- **Code:** GDScript.
- **Rendering:** Forward+ on desktop, Mobile on Android, Compatibility on Web.
- **Effects:** Godot Control nodes, CanvasItem drawing, Tween, and CPUParticles2D.
- **Audio:** Godot audio buses with GDScript procedural synthesis. No audio middleware.
- **Plugins:** None at runtime. Lit was removed.
- **Promo art:** SVG, HTML, and CSS rendered through Chromium, then exported as PNG.

## Suggested tags

block puzzle, puzzle, arcade, score attack, godot, touch, controller, casual
