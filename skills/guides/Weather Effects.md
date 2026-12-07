---
tags: [system, weather, vfx, reference]
created: 2026-12-03
---

# Weather Effects

> **Label:** `guide-weather` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-03 | **Use when:** adding rain, storms, snow or blizzards | **Don't use when:** combat or ability effects | **Status:** untested

How to make rain, storms, snow and blizzards in Roblox Studio. Saved for future games; not tied to one game. See also [Grass Making](<Grass Making.md>), [Volumetrics](<Volumetrics.md>) and [Free Assets](<Free Assets.md>).

Source: notes from a YouTube video transcript plus a list of texture IDs. Nothing here has been tested in Studio yet.

## Texture IDs

Use as `rbxassetid://<ID>` in the emitter's Texture.

| Effect | ID | Notes |
|---|---|---|
| Light Rain | `3806148993` | Single raindrop |
| Splash | `16587390596` | Rain hitting the ground |
| Window Raindrops | `132461981078574` | 8x8 flipbook, frame rate 32 |
| Heavy Rain | `17628471654` | Many drops in one texture |
| Mist Effect | `13712000835` | Looping 8x8 flipbook |
| Heavy Rain Ground Hit | `125957387729715` | 4x4 flipbook, OneShot. Read from a screenshot |
| Light Snow | `320426443` | Squash it slightly |
| Heavy Snow | `12003098335` | Several flakes in one texture |

### IDs not in the list

- Puddle (used in light rain, heavy rain and light snow)
- Blizzard ground mist (the video calls it "another" flipbook; try the Mist Effect ID first)
- Lightning (in the creator's Discord pack)

The list has one mist ID, but the video uses mist for both falling mist and ground mist. Try the same ID for both.

## Rules for every effect

- Use a transparent part with a ParticleEmitter inside.
- Keep the part about 50 to 100 studs wide. Make it follow the player instead of covering the map.
- Fade transparency in and out so particles don't pop in or vanish.
- Use real-life reference videos.
- The video gives a limit of 400 particles per second on PC and 100 on mobile (not checked).
- To look heavier without more particles, use a texture with many drops or flakes in it.
- Lighting matters as much as the particles.

## Light rain

### Falling drops

- Transparency: fully clear at start and end, slightly see-through between.
- Orientation: FacingCameraWorldUp.
- Size: slightly bigger than default.
- Emission direction: Bottom.
- Speed: about 100. Too low looks like drifting.
- Lifetime: as short as possible while still reaching the ground. Clipping slightly into it is fine.
- Rotation and spread angle: only a little.
- Height: too high wastes particles; too low reveals the effect.

### Splash (separate transparent part on the ground)

- Transparency: starts mostly solid, fades out.
- Size: starts small, grows slightly. Raise the envelope for randomness.
- Orientation: VelocityPerpendicular, so it lies flat.
- Speed: 0.001. It needs some movement to work.

### Puddle (another emitter for wet ground)

- Transparency: fades in and out.
- Size: grows very slightly.
- Orientation: VelocityPerpendicular.
- Lifetime: 3. Rate: 50.
- Rotation: random. Speed: slightly above zero.

### Lighting

- Pick a sky, then add clouds with high cover and low density.
- ColorShift_Top, OutdoorAmbient and tint: slight blue.
- Saturation: lower. Contrast: slightly lower. Avoid a punchy look.
- Exposure: lower slightly if too bright.
- Atmosphere: raise density slightly. Depth of field and bloom are optional.
- Make wet surfaces a little darker, with lower roughness so they reflect more.

## Window raindrops

- Thin transparent part the size of the window.
- Flipbook: 8x8, frame rate 32.
- Transparency: fades in and out.
- Orientation: VelocityPerpendicular.
- Set the emission direction to face the right way.
- From screenshot: Color `255, 255, 255`, LightEmission `0`, LightInfluence `1`.
- Emission (screenshot): EmissionDirection `Back` (change to suit the window), Lifetime `2`, Rate `20`, Rotation `1, 10`, RotSpeed `1, 2`, Speed `0.001`, SpreadAngle `0, 0`.

## Heavy rain

- **Drops:** light rain settings with the Heavy Rain texture. Add acceleration for wind.
- **Falling mist:** looping 8x8 flipbook. Fade in and out; start large and shrink slightly. Lifetime just reaches the ground. Vary rotation, rotation speed and speed a lot. Layer it over the rain.
- **Ground hit:** 4x4 flipbook, OneShot. Fade in and out, with some variation. Size starts at 0, grows suddenly, then shrinks slightly. Add acceleration.
    - Appearance (screenshot): Brightness `1`, Color `228, 240, 255`, LightEmission `0`, LightInfluence `0.5`, Orientation `FacingCamera`, Squash `0`, ZOffset `0`.
    - Emission (screenshot): EmissionDirection `Top`, Lifetime `0.6`, Rate `1000`, Rotation `-180, 180`, RotSpeed `0`, Speed `0.001`, SpreadAngle `0.1, 0.1`.
    - Rate `1000` is above the 400 limit the video mentions.
    - Screenshots were matched to this effect from context.
- **Ground mist:** looping 8x8 flipbook. Like ground hit, but with more variation, speed and acceleration. Duplicate it and shift the copy to thicken it.
- **Puddles:** same emitter as light rain.

### Lighting

- Start from light rain and darken it: denser clouds, lower brightness and exposure, slightly more atmosphere.

### Reflective puddles

Stack three layers, top to bottom:

1. MeshPart with a SurfaceAppearance. Its color map is asphalt with holes erased in it.
2. Thin part with a Highlight. Set the part's transparency above 1 (the video used 7). Too high makes the puddle too light.
3. Ground part.

Highlight settings (screenshot):

- DepthMode `AlwaysOnTop`, Enabled off (looks unchecked), Adornee empty, parent is the Part
- FillColor `255, 0, 0`, FillTransparency `1`
- OutlineColor `255, 255, 255`, OutlineTransparency `1`

### Wind

- Add sway to trees, bushes and cloth. The creator's Discord has a wind script.

## Lightning

- Flipbook mode: OneShot. Lifetime: 1.
- Rate: how often bolts strike.
- Color: very bright. Squash slightly so bolts look thin.
- Random strikes: use a bigger part.
- One strike spot: use a part of 1x1 stud or smaller, or put the emitter in an Attachment.

## Light snow

- Orientation: VelocityParallel. Squash the flakes slightly.
- Transparency: fades in and out.
- Lifetime: 5. Set rate to taste.
- Vary rotation, rotation speed and speed.
- Raise the spread angle so flakes drift. Add a little acceleration for wind.
- Reuse the puddle emitter, slightly more solid, so it looks icy.

### Lighting

- Snow scenes are bright: use a brightish sky and less dense clouds.
- Lighting brightness: lower. Exposure: higher.
- Color correction: more brightness, same contrast, less saturation, cool tint.
- Atmosphere: add for distant fog.

### Building

- Pile snow on roofs, cracks and ledges; put less on roads and sidewalks.
- Add snow decals to bare areas and windows.
- Turn green plants white, or remove their leaves.

## Heavy snow / blizzard

- **Flakes:** Heavy Snow texture, with less spread angle than light snow. Raise acceleration and angle the part sideways for gusts.
- **Falling mist:** nearly the same as heavy rain.
- **Ground mist:** flipbook, fades in and out, with variation and acceleration. Check the spread angle axis, or particles fly too high.
- **Lighting:** same as light snow, with more atmosphere to hide the background.

## Sandstorm

- The video shows one only briefly and gives no settings.

## Sound

- Add rain, thunder and wind sounds from the Toolbox audio category.
- Turn on Looped and Playing.

## Missing details

- Other values shown only on screen, such as the light rain, ground mist and blizzard settings, plus the Size and Transparency curves.
- The video's title, channel and link were not in the paste.
