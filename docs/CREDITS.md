# Credits

## Fonts

- Lilita One. Source: `https://github.com/google/fonts/tree/main/ofl/lilitaone`. License: SIL Open Font License 1.1. Full text: `assets/fonts/LICENSE-LilitaOne-OFL.txt`. Used for the HUD, menus, panels, and controls.

## Art

- Kenney Input Prompts (Xbox, PlayStation, and Switch sets). Source: `https://kenney.nl/assets/input-prompts`. License: CC0 1.0. Full text: `assets/art/prompts/LICENSE.txt`. Glyphs for the gamepad hint bar and the fallback controller silhouettes and keycap art in the Controls tab. X/Y and PlayStation square/triangle glyphs are original additions in the same style.
- Pixlyee Control Pack. Source: user-supplied `Control Pack By Pixlyee`.
  Project use is allowed. The license forbids redistribution of original or edited icons.
  The files stay in `assets/art/control_pack/` and are excluded from the public repository.
  Used for Xbox and PlayStation controller parts plus the keyboard preview.
  Nintendo uses the Kenney fallback because the pack has no Switch art.

## Plugins

No runtime plugins. Lit was removed.

## Procedural assets

- Block sprites, light cookies, particle textures, block gloss look: generated at runtime by `scripts/game/textures.gd`. Authored in this repo under the MIT license.
- App icon `icon.svg` and the adaptive foreground, background, and monochrome marks in `assets/art/icon_*.svg`: original beveled-block art, authored in this repo under the MIT license.
- README banner `docs/Banner.svg` and `docs/Banner.png`: original beveled-block art, authored in this repo under the MIT license.
- SFX and the music loop: generated at runtime by `scripts/autoload/audio.gd`. Authored in this repo under the MIT license.
- Powerup icons in `assets/art/powerups/`: original SVG artwork authored in this repo. The art is bundled under the same MIT terms stated for the other original assets.

## Shape research

- `https://blockblastonline.me/block-blast-shapes/` lists fixed orientations and footprint data.
- `https://block-blast.gg/how-to-play` confirms the 8x8 board and 3-piece tray. Orbiqa adds free rotation as a deliberate change.
- `https://aitoolsforapps.com/block-blast-solver-best-move-252/f/the-33-block-blast-pieces` lists the 33-piece standard catalog and marks it unverified.

The developer does not publish the exact piece table. This project uses the standard 33-piece catalog. Only the geometry is used. No Block Blast sprites, logos, or UI assets are used.

## Notes

- No assets from the original Block Blast game are used.
- Add any downloaded CC0 pack here before it ships in the build.
