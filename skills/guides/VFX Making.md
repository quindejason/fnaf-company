---
tags: [system, vfx, reference]
created: 2026-12-03
---

# VFX Making

> **Label:** `guide-vfx-ai` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-03 | **Use when:** making ability or combat effects with AI and Blender | **Don't use when:** it conflicts with the game's art direction | **Status:** untested

How to make ability and combat VFX with AI so they look professional. Saved for future games. See also [Animation Making](<Animation Making.md>), [Weather Effects](<Weather Effects.md>), [Realistic GFX](<Realistic GFX.md>), [Free Assets](<Free Assets.md>) and [The Awakening](<../../games/the-awakening/reesesbowls-notes.md>).

Source: a YouTube transcript pasted by reesesbowls (no title or link in the paste). Nothing here has been tested yet.

## Tools the video uses

- Claude Code.
- The creator's free Roblox VFX skill, on their GitHub (link was not in the paste). It includes a simulator, texture and model generators, a hit system and three example effects.
- Blender, run in the background by scripts.
- Roblox Studio with the Studio MCP turned on.
- A Roblox Open Cloud key, so textures and models can be uploaded. The account holder makes the key in the Creator Dashboard.
- The creator also says a texture pack is in their Discord's resources channel.

## Rules from professional VFX

The creator studied 14 effects from 7 pro videos, frame by frame at 60 fps.

- **Flash:** 1 to 4 frames, then gone. Never fade it out.
- **Slash:** full size on its first frame. Never grow it in.
- **Timing:** long charge, tiny release (about 800 ms charge, 70 ms release).
- **Color:** white-hot middle, color only at the edges (12 of 14 effects).
- **Contrast:** a dark copy under every bright stroke, so it reads on any background.
- **Impact frames (black and white):** ultimates only, never on normal moves.
- **Layers die at different times.** If everything fades together it looks like one flat sticker.

AI left alone tends to do the opposite: slow flash fades, slashes that grow in, impact frames on everything.

## Making a move

1. **Write a brief:** kind of move, size, length, one shape word (like crescent or needle), a main color, an accent color, and the one moment people should remember.
2. **Pick the timing** used for that kind of move.
3. **Split it into layers:**
    - flash
    - core
    - body
    - thin strokes
    - something on the ground
    - something that lingers after the hit
4. **Preview it** as a numbered strip of frames.
5. **Run the checks** below. Fix what fails and run again.
6. **Blind review:** a second AI ranks the strip among unlabeled pro strips and says what is wrong with the weakest. If ours is last, fix it and try again.
7. **Check that the code compiles**, upload the assets, then build it in Studio.
8. **A person watches it.** AI can't tell whether a move feels good to play.

## Checks

- [ ] Flash is under 5 frames
- [ ] Peak lands in the first quarter
- [ ] Nothing is perfectly symmetric
- [ ] Still reads in black and white
- [ ] Everything on screen is the real thing, not a stand-in

## Textures

- Make custom textures with code. The same free packs everyone uses look generic.
- Types: slashes, rings, fire, smoke, lightning.
- Styles named: hard cel shading, soft glow, brush ink.
- Hard edges with a separate glow. Two or three shades with a darker rim.
- Make them white so Roblox can tint them.

## Models

- Use real meshes: a creature gets a creature model, a sword move gets swords, a slam leaves a real crater and rocks.
- A water dragon needs a real head plus body segments that follow the head's path like a snake, not a beam with a blob.
- Pick the right base: a fox made from a dog model read as a blob; a real fox model with tall ears read at once.
- Sprites are fine on top for dust, gravel and sparks. They never replace the real thing.

## Previewing

- Studio screenshots of every frame are slow and costly.
- The video uses a browser simulator with Studio's property names. It replays the same frames each time and measures brightness and flash length.
- Compare the simulator with real Studio. Problems the creator found:
    - Their simulator drew particles at half size. They say size 4 in Roblox shows as 8 studs wide.
    - Their 3D models came into Roblox turned around, so a phoenix flew tail first. Check facing after import.

## Missing details

- The 55 timing skeletons are in the skill, not the transcript. (The video also mentions 14 studied effects; it doesn't explain the difference.)
- The skill and Discord links.

## Suggestions

- For [The Awakening](<../../games/the-awakening/reesesbowls-notes.md>), check its art, hitbox and upload rules first. Uploads need Brady's OK.
- Check any downloaded skill before running it, and never save the Open Cloud key in the vault or GitHub.
