# Graphics and typography

This note records the visual decisions after the Lit removal.

## Lit decision

Lit 2D was removed from the project. The plugin added a second lighting pipeline, a `LitManager` autoload, shader globals, bloom and vignette post effects, and a separate Web fallback. The game now uses native CanvasItem sprites and additive glow sprites. This removes a plugin dependency and removes the soft bloom that blurred block edges.

The replacement is deliberately simple:

- Additive radial glow behind the board and near its rim.
- A clean drag ghost with no additive glow.
- A native pulse glow for clear feedback.
- A full-screen vignette shader at low strength.
- A light screen-space sharpen pass.

## Display settings

The Settings panel has a **Display** tab:

| Setting | Options | Default |
|---|---|---|
| Fullscreen | On, Off | Off on desktop |
| Anti-aliasing | Off, 2× MSAA, 4× MSAA | 2× MSAA |
| Sharpening | Off, Subtle, Crisp | Subtle |
| Textures | Smooth, Crisp | Smooth |

The sharpening pass reads the finished frame through a `BackBufferCopy`. It is disabled when set to Off. Texture filtering changes the viewport default filter. MSAA uses the 2D viewport setting.

## Fonts

- Lilita One is the single UI font. It gives the rounded, heavy arcade look of a Clash-style game without copied assets.
- Import uses grayscale antialiasing, light hinting, mipmaps, auto subpixel positioning, and no MSDF. The regular weight is used everywhere.
- The project custom font points to `assets/fonts/LilitaOne-Regular.ttf`, so tooltips and built-in controls use the same face.
- UI text follows one scale:

| Role | Size |
|---|---|
| Display title | 72 |
| HUD score | 56 |
| Panel title | 32 |
| Hint keycaps | 16–17 |
| Body and option labels | 18–20 |
| Captions and hints | 17–18 |
| Micro text | 15 |

The score, the menu wordmark, and panel titles are the only very large text. Body text is deliberately larger than micro captions.

## Shadows

- UI panels use a 6 px shadow, 26% black, 3 px down.
- Cards and buttons use 3–5 px shadows, 18–22% black, 2–3 px down.
- Text uses a 1–2 px shadow at 22–30% black.
- There is no hard outline shadow and no wide soft halo.

The result is a visible edge with a quiet falloff.
