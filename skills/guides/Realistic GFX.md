---
tags: [system, gfx, blender, reference]
created: 2026-12-03
---

# Realistic GFX

> **Label:** `guide-realistic-gfx` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-03 | **Use when:** rendering a realistic thumbnail or promo picture | **Don't use when:** in-game art, or a stylized render | **Status:** untested

How to make a realistic Roblox GFX (a rendered picture, such as a thumbnail) with Studio, Blender and a photo editor. The video's example is a night battle scene with muskets. See also [Free Assets](<Free Assets.md>).

Source: YouTube video transcript. Not tested yet. He says to adjust settings for your own scene instead of copying exactly.

## 1. Export uniforms from Studio

- Pick only 4 to 5 unique uniforms.
- Make one folder per uniform on your PC, so files stay organized and textures don't overlap.
- Export each accessory (hat, bag and so on) as OBJ, then delete it from the character.
- Export the remaining base character.
- Catalog UGC: copy the asset ID, run a script in the command bar, then copy the accessory onto the character and export it the same way. The script was only shown on screen.

## 2. Blender setup

- Uses the free "Roblox starter rigs". Drag the rig file in > Append > starter block rig collection.
- Uniform texture: use the exported file, likely ending in `diff1` or similar.
- Accessories: Import > OBJ. If one is off the world origin: Edit Mode, Ctrl+A (as said in the video), set transform to 0. Resize or rotate if needed.
- Stick a hat to the head: Constraints > Child Of, target is the rig, bone is the head.
- Rig settings: Pose Mode > gear icon. Subdivisions 0 for the classic Roblox look.
- For each new uniform, click the duplicate button on the material, then Ctrl+L to link materials to each body part. Otherwise it overrides the old one.
- Weapons: download from Sketchfab (transcript says "GB", likely GLB). Check the license.
- Stretch limbs a little for better proportions and posing.
- Face: choose one in the face texture, from the HD faces that come with the rig.

## 3. Scene and composition

- Start with references, then find a scene on Sketchfab with points of interest.
- Scale it by standing a character next to a door.
- Place the camera, then rough character positions.
- Break up positions so they aren't too perfect, unless they're marching.
- Add extra characters later to fill the background.

## 4. Lighting (night)

- World lighting: 0.
- Point light in each street lamp.
- Background image on a plane, such as a moon. Plug its color into emission.
- Select all lights and hold Alt when changing power to edit them together.
- Fog: cube with a Volume Scatter node, very low density.
- Puddle reflections: area lights with camera, diffuse and volume scatter turned off.
- More area lights for backlighting and rim lights.

## 5. Posing

- Make poses flow; don't leave limbs stiff or perfectly centered.
- Give each character a unique pose: walking, reloading, shooting.
- Faster: copy a pose and tweak it.
- Limbs may be detached if the camera can't see it.

### Gunshot

- Very bright point light with lower temperature for an orange glow.
- Gunshot overlay image, transparent or with its black background removed. Low quality is fine.
- Place it at the barrel, set emission high and turn it toward the camera.
- Vary the texture for each shooter.

## 6. Fog, render and compositing

- Smoke presets: Easy Fog 2 plugin. Put a dense one at the feet.
- Color management: Filmic, Medium High Contrast.
- Camera depth of field: blur the background and focus on the main character.
- Render, tweak, repeat.
- Compositing: Glare node with a lower threshold, then Lens Distortion for slight chromatic aberration. Keep both subtle.

## 7. Photo editing

He uses a free editor (transcript says "photop", likely Photopea). In order:

1. Duplicate the layer: Screen, fill about 30, Gaussian blur about 5 px.
2. Lens dirt: Screen, fill about 75, raster mask. Cover it completely, then paint light areas back with a white brush (opacity 50%, flow 50%, hardness 0).
3. Curves: lower slightly for subtle contrast.
4. Duplicate and merge all layers, hide the originals, and make the merged layer a smart object.
5. Camera Raw: small changes; don't crush blacks or overexpose whites. Cooler temperature, high vibrance, lower saturation, a little more texture and clarity.
6. Sharpen.
7. Film grain: Overlay, with low fill.
8. Vignette: lower opacity.
9. Color Lookup: "Fusion 88", fill about 35.
10. Final Curves: brighten a little, and bring part of the curve down.

## Missing details

- Command bar script for catalog UGC.
- Final render settings (shown on screen).
- Links for the rigs, scene, Easy Fog 2 and overlays.
- The video's title, channel and link.
