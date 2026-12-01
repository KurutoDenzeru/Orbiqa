# Field powerups and piece rotation

Orbiqa Blast has no powerup inventory, charge counter, or POWERS panel. Powerups appear only during a run as field tokens on filled blocks. Tray pieces rotate freely.

## Field powerups

- Clearing 3 lines earns one field powerup.
- Active field powerups are capped at 4.
- Earned tokens enter a queue when the cap is full or no free cell exists.
- The queue keeps its token types and drains when space opens.
- The field powerups are Bomb, Triple Beam, Color Blast, Cross Blast, and Hammer.
- Tap a marked block to trigger it.
- Clearing its line also triggers the token.
- `F` or right-stick click triggers the first marked token.
- Field effects score 4 points per cleared cell and can chain through other marked tokens.
- If no piece fits, attached field tokens keep the run alive until one is used.
- The grid still grows from 8x8 to 9x9 and 10x10. Growth no longer grants inventory charges.

| Powerup | Target | Effect |
|---|---|---|
| **Bomb** | A board cell | Clears a clipped 3x3 area. |
| **Triple Beam** | A board cell | Clears the target row and the rows above and below. |
| **Color Blast** | A filled block | Clears every block of that color. |
| **Cross Blast** | A filled block | Clears the target row and column. |
| **Hammer** | A filled block | Clears a clipped 2x2 area. |

Rotate Tray, Clear Board, and Choose Piece are removed. Their tray-wide or menu-wide effects no longer fit the field-only design.

## Free rotation

- Every tray piece rotates 90 degrees clockwise.
- Tap the selected tray piece again, or right-click it.
- Keyboard: `T`.
- Gamepad: X, Square, or Y on Nintendo layout.
- Rotation is free and unlimited. It is not a powerup and has no charge.
- The ghost and board preview update immediately after rotation.
- Fit checks and game-over checks consider all four orientations, so rotation is always a valid escape from a tight board.
- Undo restores the board, tray orientation, score, and field powerup state from the last placement or field trigger. Rotation is treated as tray preparation, not a scored move.

## Scoring

- A field powerup scores 4 points per cleared cell.
- Emptying the board with a field powerup adds the normal 300-point perfect-clear bonus.
- Field powerups do not add placement points or change the combo.
- The default Undo has no charge and cannot undo itself.

## Interface

- The POWERS button and powerup panel are removed.
- The HUD keeps the Undo button and pause control.
- Field tokens use original icons. Color Blast uses the rainbow disco ball.
- The bottom hint bar includes rotation: Move, Place, Cancel, Field, Rotate, and Undo on keyboard.
- The HUD shows active tokens, queued tokens, and lines until the next token.
- The gamepad hint bar follows the active controller: ABXY, PlayStation Cross/Circle/Square/Triangle, or Nintendo labels.
- The pointer hint says to tap the selected piece again to rotate.

## Sources

- Block Blast powerup guide: <https://tap-guides.com/2025/10/24/block-blast-power-ups-guide/>
- Block Blast database entry: <https://www.gamepressure.com/games/block-blast/ze70e2>
- Tetris Blitz (TetrisWiki): <https://tetris.wiki/Tetris_Blitz>
- Tetris Blitz (Hard Drop): <https://harddrop.com/wiki/Tetris_Blitz>
