# Christmas Snow

SolidCraft Christmas theme by MisterMaker.

A SolidCraft plugin for the holidays: a **Christmas Night** theme in pine green, red and gold, an
animated **Snowfall** background behind the model, and a **Christmas lights** tint that makes the
ribbon's icons glow red, green and gold like a string of fairy lights.

![A Christmas tree modelled in SolidCraft with the Christmas Night theme and the snow falling](screenshots/christmas-tree.webp)

It is a plugin only (`shaders@0.2` and `themes@0.1`): no SolidCraft changes, no WebAssembly, no
code runs on the CPU. Tested on SolidCraft 0.53.0.

- **Snowfall**: five layers of flakes, small and slow far away, big and soft up close. They sway
  as they fall and drift with the wind, and the nearest ones have six slowly turning arms. Stars
  twinkle in the sky behind them, and a wavy snow drift with sparkling glints lines the bottom of
  the view. On a light theme the flakes turn blue-grey so they still show.
- **Christmas lights**: the ribbon's icons and buttons light up red, green and gold, the colours
  chasing from left to right, with now and then a bulb that flickers.
- **Christmas Night**: a midnight-blue sky in the view, pine-green panels and title bar, a
  frosty silver model, red accents and gold icons and sketches.

No music, sorry: SolidCraft plugins can't play sound.

## Install

1. Download `dist/christmas-snow.zip` (or run `./build.sh` to make it from this folder).
2. In SolidCraft: Preferences > Plugins > **Install plugin...**, choose the `.zip`, review, install.
   Or with a script: `plugin.install {"path": "christmas-snow.zip"}`.
3. Theme: Preferences > Appearance > Theme > **Christmas Night**.
4. Snow: the plugin's card in Preferences > Plugins > switch on the **Snowfall** background.
5. Lights: on the same card, switch on the **Christmas lights** tint.

Scripted:
`ui.prefs {"theme": "plugin:christmas-snow/christmas-night", "background_shader": "christmas-snow/snow", "tint_shader": "christmas-snow/lights"}`.

The three work apart: the snow and the lights suit any theme, and the theme works without them.

## Sliders

On the plugin's card, under each switch:

| Effect | Slider | Range | Default | Does |
|---|---|---|---|---|
| Snowfall | Speed | 0.2 to 3 | 1 | How fast the snow falls. |
| Snowfall | Snow amount | 0.05 to 1 | 0.55 | How many flakes. |
| Snowfall | Wind | -2 to 2 | 0.3 | Sideways drift; negative blows to the left. |
| Snowfall | Snow drift | 0 to 2 | 1 | Height of the snow along the bottom; 0 for none. |
| Christmas lights | Chase speed | 0 to 3 | 0.6 | How fast the colours move along; 0 holds them still. |
| Christmas lights | Strength | 0.1 to 1 | 0.85 | How strongly the icons are coloured. |

## Frame rate

Both effects are animated, so SolidCraft redraws them about 30 times a second while its window is
in front and about 10 a second while it is behind other windows. The snow shader loops a fixed five
times per pixel, well inside SolidCraft's per-pixel budget.

## Files

- `plugin.json`: the manifest.
- `snow.wgsl`: the background shader (`fn background`), stateless.
- `lights.wgsl`: the tint shader (`fn tint`).
- `christmas-night.json`: the theme, a `solidcraft-theme/1` file.
- `screenshots/`: the theme and the snow in SolidCraft 0.53.0.
- `build.sh`: makes `dist/christmas-snow.zip`.

## Licence

MIT. See `LICENSE`.
