---
tags: [system, animation, reference]
created: 2026-12-03
---

# Animation Making

> **Label:** `guide-animation` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-03 | **Use when:** getting sword or combat animations onto R15 without hand animating | **Don't use when:** hand-keyed or non-humanoid animation | **Status:** untested

Two ways to get real sword and combat animations onto a Roblox R15 body without animating by hand. Saved for future games. See also [VFX Making](<VFX Making.md>), [Free Assets](<Free Assets.md>) and [The Awakening](<../../games/the-awakening/reesesbowls-notes.md>).

Source: https://www.youtube.com/watch?v=X8L-mP92zcA (notes from the transcript reesesbowls pasted). Nothing here has been tested yet.

## Which way to use

- **Existing animations first** (made for Unreal).
- **Motion capture** for moves nobody has.

## Tools

- An AI agent, Unreal Engine, Blender and FreeMoCap. The last three are free.
- Animations: free or bought. Fab is one store and has a free filter.

## Way 1: Unreal animations

1. **Get the moves.** Check that the license allows use outside Unreal, then add them to an Unreal project.
2. **Export every bone, frame by frame.** Unreal runs a Python script with no window open.
3. **Move 71 bones onto 15 parts:**
    - Drop the fingers and twist bones.
    - Fold the spine into two pieces.
    - Arms and legs point where the originals point.
    - Copying angles alone makes the hands miss the sword, because Roblox arms are short. Put the hand on the sword first, then bend the arm to reach it.
4. **Clean up the blade.** Check every frame for blade against body, then move the hands to clear it. The creator went from 1,700 bad frames to 67 across all weapon types.
5. **Put it in the game** as data. Save the sword's position per frame too, so the server swings the same blade the player sees.

### What to tell the AI

- "Open my Unreal project with no window and export every bone of this clip frame by frame."
- "Move this onto the Roblox R15 body and keep both hands on the sword."
- "Check every frame and keep the blade out of the body."
- "Turn these into game data and play them on my character."

## Way 2: FreeMoCap (motion capture)

1. **Install it** from freemocap.org. It is free and open source.
2. **Film it:**
    - Two or three cameras around the same spot. One camera only gives flat 2D.
    - Print a checkerboard and wave it where every camera can see it. This works out where each camera is.
    - Step into the middle and do the moves.
3. **Import:** Playback, Import Videos, one video per camera. Enter the board size and calibrate (about 15 seconds in the video).
4. **Set the detector to MediaPipe.** The video says you get no Blender file otherwise. Then press Process Mocap (45 seconds for a short clip, no graphics card needed).
5. **Output:** a Blender file with a moving skeleton, plus FBX and BVH.
6. **Put it on R15.** There are no bones to copy, only dots, so aim each part at the dots: shoulder to elbow, elbow to wrist, hip to knee.

No cameras? FreeMoCap's GitHub has free example videos.

### What to tell the AI

- "Use FreeMoCap to turn these into an animation."
- "Take this capture and put it on a Roblox R15 body."

## What goes wrong

- **Straight arms:** the dots can't show the twist. Keep the last good bend.
- **No weapon:** it only tracks the body. Adding the sword is a separate step.
- **No floor:** put the lowest foot on the ground each frame. (Suggestion: allow for jumps, or they will be flattened.)
- **Low frame rate:** the example was 6 fps. Fast moves need much more.

## Suggestions

- For [The Awakening](<../../games/the-awakening/reesesbowls-notes.md>), moving hits to animated blade data could change its combat. Use this for the look only unless Brady agrees.
- Keep the license for every animation used.
