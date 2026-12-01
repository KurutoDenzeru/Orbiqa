# 🧱 Architecture

Orbiqa Blast keeps the rules separate from the screen. The rules can be tested alone, and the same game runs on desktop, Android, and the web.

## 🍭 The game in plain terms

Think of a table game.

- The **board** is a tray with 64 squares.
- The **tray** holds three groups of colored blocks.
- The **referee** checks each move. It decides what fits, what clears, and what the move scores.
- The **screen** only draws the board, the blocks, the score, and the effects. It never decides a rule.
- The **save file** is a small notebook. It remembers the best score and your settings.
- The **rules book** is `Ruleset`. A future twist can replace pages in this book without rebuilding the whole game.

## 🗺️ How the parts connect

```mermaid
flowchart TB
    Player([Player]) --> Input["Touch · mouse · keyboard · gamepad"]
    Input --> Game["Game — the referee"]

    Game --> Board["BoardModel — 8×8–10×10 grid and clears"]
    Game --> Tray["PieceGenerator and tray"]
    Game --> Rules["Ruleset and Scoring"]
    Game --> Views["BoardView · TrayView · PieceView"]
    Game --> HUD["HUD · score · hints · settings · game over"]
    Game --> Audio["Audio and haptics"]
    Game --> Save[("save.json")]

    Views --> FX["FXLayer and particles"]
    Views --> Glow["Native 2D glow and vignette"]
    Rules -.->|future Difference| Game
```

## 🎮 One turn

1. Touch, mouse, keyboard, or gamepad selects a piece.
2. `Game` asks `BoardModel` whether the piece fits.
3. `BoardModel` places it and finds full rows and columns.
4. `Scoring` adds placement points, line points, the combo, and any perfect-clear bonus.
5. The views update the board and tray. Sound, haptics, particles, and light pulses play.
6. The tray refills when all three pieces are gone.
7. Clearing 5 lines attaches a Bomb, Triple Beam, or Color Blast token to a filled block. At 1,500 and 5,000 points the board grows by one row and one column. Any tray piece rotates freely.
8. If no remaining piece fits and no field powerup remains, the run ends.

## 🧩 Main parts

| Part | What it does |
|---|---|
| `scripts/game/game.gd` | The referee. Owns input, turn order, and the run. |
| `scripts/core/board_model.gd` | The 8×8–10×10 grid, placement checks, line clears, and field powerup attachments. |
| `scripts/core/piece_generator.gd` | Deals three pieces and keeps a fair tray. |
| `scripts/core/scoring.gd` | Placement points, line clears, combo, and perfect clear. |
| `scripts/core/ruleset.gd` | The tunable rules resource and the future twist hook. |
| `scripts/core/powerup_stock.gd` | Field powerup names, colors, and per-run usage counts. |
| `scripts/core/save_data.gd` | Best score, run totals, statistics, settings, and atomic save writes. |
| `scripts/game/board_view.gd` | Board frame, grid, blocks, placement preview, and field powerup badges. |
| `scripts/game/tray_view.gd` | Tray shelf, piece wells, and hover state. |
| `scripts/game/piece_view.gd` | One piece, reused by the tray and the drag ghost. |
| `scripts/game/hud.gd` | Score, best, combo, pause, game over, settings entry, and tutorial prompts. |
| `scripts/game/fx_layer.gd` | Dust, rings, bursts, native glow pulses, screen flash, and shake. |
| `scripts/ui/settings_panel.gd` | Tabbed audio, display, graphics, accessibility, and control settings. |
| `scripts/ui/tutorial_card.gd` | Guided steps and the five-powerup gallery for How to Play. |
| `scripts/ui/statistics_panel.gd` | Best runs, grid, perfect clears, and powerup use. |
| `scripts/ui/confirm_dialog.gd` | The Quit Run confirmation. |
| `scripts/ui/main_menu.gd` | Animated title screen, How to Play, statistics, and settings. |
| `scripts/autoload/audio.gd` | Procedural music, layered effects, buses, reverb, and a limiter. |
| `scripts/autoload/bindings.gd` | Keyboard, controller, and stick bindings. |
| `scripts/autoload/graphics.gd` | MSAA, texture filtering, sharpening, and vignette. |
| `scripts/ui/backdrop.gd` | Menu and gameplay background motion. |

## 🗂️ Where things live

| Folder | Contents |
|---|---|
| `scenes/` | The menu and game scenes. |
| `scripts/core/` | Rules and data. No nodes. |
| `scripts/game/` | Referee, views, effects, and input. |
| `scripts/ui/` | Menu, settings, backdrop, and icons. |
| `resources/` | The standard rules resource. |
| `tests/` | Headless and windowed checks. Excluded from exports. |
| `docs/` | Plan, shapes, powerups, licenses, builds, and distribution notes. |

## 🧪 Why the split

- Rules run in tests without a renderer.
- One input path serves touch, mouse, keyboard, and controller.
- Native glow, vignette, and sharpening keep the same visuals on desktop and the web.
- The menu and game share the same save data and settings.
- The future Difference has one entrance: extend `Ruleset` and the game code that reads it.

## 🚪 The Difference

The twist is not implemented yet. `Ruleset` is the reserved door. The base game stays playable and tested while the twist is added.

See [README.md](./README.md) for controls, builds, and tests.
