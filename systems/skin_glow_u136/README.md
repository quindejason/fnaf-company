# u136: lantern inner light and tree star follow the beam colour (20 Dec 2026, Hannah)
Hannah (20 Dec 02:27 ET): "make the lantern internal light the same color as the flashlight light, and make the star on the tip of the christmas tree flashlight also the same color as your flashlight beam. Additionally make the star and inside of the lantern turn off when the flashlight is off and on when its on".

Saved in Team Create, not published: Night 1 v410, Night 2 v347, Night 3 v224, Night 4 v215. The Lobby shows no held skins (only STYLE.EXE icons), so it is unchanged. Backups: `ServerStorage.Backup_u136_SkinGlow` in each night.

## How it works
- New `ReplicatedStorage.SkinGlow` module: `collect(parts)` returns the parts with attribute `BeamGlow = true`; `apply(parts, on, color, k)` makes them Neon in the beam colour while on (darkened a little by the flicker/dying-battery factor k), and puts back `OffColor` / `OffMaterial` / `OffT` when off.
- Template parts marked `BeamGlow` (with their off look):
  - `FlashlightTemplateLantern`: `Glass` (off: Glass material, smoky (78,70,62), transparency 0.35; on transparency 0.25), `Glow` (off (58,50,42) SmoothPlastic), `Runes` (off (70,58,44); they glowed amber inside a dark lantern without this).
  - `FlashlightTemplateXmas`: `Star` (off: its gold (196,150,40) SmoothPlastic), `StarCore` (off (150,128,70)).
- `Flashlight` (your torch, first person): collects the glow parts in `buildModel`, and every frame calls `SkinGlow.apply(glows, on and not stowed and not film and k > 0.05, spot.Color, k)`. So it follows the Color Switcher colour (or the standard warm white), flicker and a dying battery, and goes dark when off, put away, during films, or when the battery dies.
- `OtherFlashlights` (teammates' torches): the same, with their `Beam` attribute colour, their `FlashOn` and `FlashDim`.
- To make another skin part follow the beam, give it `BeamGlow = true` (plus optional `OffColor`, `OffMaterial`, `OnT`, `OffT`) on the template in every night. No code change.

## Tested (Night 4, Studio solo)
- Lantern with beam #ff2a2a: Glass and Glow Neon (0.98,0.16,0.16) (screenshot, red inside); F off: all three dark (screenshot), Runes dark after the fix.
- Tree with beam #22ff66: Star and StarCore Neon (0.13,1.00,0.40); off: back to gold SmoothPlastic; third-person view (`DebugSelfTorch`) on and off match.
- During the arrival film the glow is off (the torch is off then too).
- Nights 1-3: same patch, all 7 edits applied. Not playtested there. Not tested: two players, phone.
