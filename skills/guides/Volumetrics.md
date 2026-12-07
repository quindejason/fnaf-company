---
tags: [system, lighting, vfx, reference]
created: 2026-12-03
---

# Volumetrics

> **Label:** `guide-volumetrics` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-03 | **Use when:** faking light rays through fog, dust or smoke | **Don't use when:** plain fog (use Atmosphere) or tight performance budgets | **Status:** untested

How to fake light passing through fog, dust or smoke (such as sun rays) in Roblox Studio. Saved for future games. See also [Weather Effects](<Weather Effects.md>) and [Free Assets](<Free Assets.md>).

Source: YouTube video transcript. Nothing here has been tested in Studio yet.

## Main idea

- All methods stack many see-through layers, so all cause some lag.
- For plain fog, just use Atmosphere in Lighting. It's the cheapest.

## Which one to use

| Method | Best for | Weak at |
|---|---|---|
| Part volume | Precise window light, small areas | Large outdoor scenes; many triangles and draw calls |
| Mesh volume | Box of fog, made from one mesh | Didn't catch shadows or point lights in the video's test |
| Particle volume | Moving fog and smoke, glow around lights; few draw calls | Shadows, indoor scenes, slow to load |
| Beam volume | Best looking; outdoor tree shadows and light rays | Each beam is its own draw call |
| Camera beam script | Beams that follow the camera | Needs the creator's script |

## Part volumes

- Stack very transparent parts with small gaps.
- Smaller gaps and more parts look better but lag more. Too dense hides the shadows.
- Transparency: at least 0.9, probably higher.
- Looks weak viewed head-on. Add rotated stacks to cover other angles, at a cost.
- Darker color makes it fainter; too dark looks like a void.
- Part volumes catch shadows and point lights; mesh volumes did not.
- Window light: rotate the volume to match the light, from the window to where the light ends, without wasting any.

### Mesh version

- Blender: delete the cube, Shift+A > Plane, add an Array modifier.
- Set the array's offset to 0, then set Z to the gap you want. Raise the count for more layers.
- Export FBX, import to Studio, Ctrl+U to ungroup.
- Turn on DoubleSided. Set transparency to 0.9 or higher.

## Particle volumes

- ParticleEmitter in a part. LightInfluence `1`; mostly default settings otherwise.
- Transparency: middle about 0.85 (lower is denser). Start and end should be fully invisible so particles don't pop.
    - The transcript says to keep start and end "at zero", but in Roblox a Transparency of 0 is solid and 1 is invisible. Use 1.
- Size: bigger is denser.
- Lifetime (example 15) and rate (example 50): higher is denser. Rate x lifetime is roughly the number alive, so it adds up fast.
- Speed: sets the volume's size. Keep below 10 so movement isn't obvious.
- Spread angle: raise a little.
- The video's small example: about 5,000 triangles and 1 draw call. Large scenes get much heavier.
- Takes on light color, which suits car headlights. Use a bright light with a small range, kept inside the volume so its edges don't show.
- Drawbacks: too dark inside the fog, odd clipping at distance, and particles despawn if you look away long enough.

## Beam volumes

1. Transparent part with `Attachment0` below and `Attachment1` above.
2. Add a Beam and set its Attachment0 and Attachment1.
3. Rotate the attachments 90 degrees, or the beam won't show. Turn on constraint view to see them.
4. LightInfluence `1`. Transparency 0.5 while building. FaceCamera off.
5. Width0 and Width1 large, such as 100. Raise the top attachment as needed.
6. Duplicate at equal gaps (the video used 1 stud) until big enough.
7. Final transparency very high, about 0.996 (the transcript says "996").

- Works from one angle only; add rotated copies for the rest, at a cost.
- Highlights light better than the other methods and catches tree shadows.
- Works with point, spot and surface lights. Larger lights look smoother. Light cuts off where the volume ends.

## Camera beam script

A script that attaches beams to the camera, so it works wherever you look. Made by an expert interviewed in the video.

- Get it: creator's Discord > public resources > simple volumetric fog > creator store link > get the item.
- Studio: Toolbox > My Models > insert. Drag the script into StarterPlayerScripts. Read it before using it.
- Attributes:
    - Amount: number of beams.
    - Color: the video used about 200 each.
    - Spread: distance between beams. Tighter is smoother; for more distance, raise spread or amount.
    - Transparency.
- If too bright: lower ExposureCompensation in Lighting. Then raise contrast slightly.

## Missing details

- Link to the volumetric fog script.
- The video's title, channel and link.
