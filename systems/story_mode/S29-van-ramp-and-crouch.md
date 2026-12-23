# S29: the van ramp, its button and crouching match the regular nights (23 Dec 2026)

Story place 99397693698781, saved as Team Create **v253**, **not published**. Stark's Claude (u233).
Backup: `ServerStorage.Backup_u233_VanCrouch` (never delete). Its `StoryClient` copy was made after the edit, by taking the two added lines back out.

> Stark, playtesting Story: *"the van doesnt work like the regular nights (The closing door mechanism is completely different and doesnt make sense, and the button to close the door is like blocked off, and theres no crouching, the player is like walking slowly instead)."*

**Rule from this:** the Story van works like the regular nights' van. Don't give it its own door again. This replaces the "Door lever" part of `S9-systems-fixes.md`.

## 1. The door
- **Cause:** Story had its own door (S9): swinging rear doors on a lever, up to 20 s, 5 s cooldown. The regular nights fold the loading ramp up into a wall.
- **Now:** the Classic ramp. Rises in 1.4 s, holds 20 s, then overheats and drops, 15 s cooldown. Classic panel screen, lever, lights and sounds.
- Only works from inside the van. Won't lift with a player or animatronic on it.
- The rear doors still close for the drive-off.
- **Scripts:** `StoryServer.VanDoor` rewritten (it keeps `bang`, which `FreddyBrain` uses). New `VanRampFx`, the client effects. Hooks in `ChapterService`, `VanGear`, `StoryClient`.

## 2. The blocked button
- **Cause:** the steel shelf (`Rack`) stood in front of the panel (`RampPanel`).
- **Now:** the panel is at the Classic position in all four vans (`StoryMaps.Night1` to `Night4`): van-relative (5.14, 5.45, -8.16). Its height changed in Night1 to Night3.
- `Rack` and `RackCollider`, all four vans: 1.9 studs further in (van-relative z -6.9 to -5.0) and 15% shorter.
- Keep the space in front of the panel empty when adding van props.

## 3. Crouch
- The complete failure Stark described was **not reproduced**: the body bent and the camera dropped everywhere it was tried, before the change too. Two real bugs were found:
  - Crouch carried through cutscenes and the drive, so a player could arrive crouched and slow without having pressed anything. Best guess at what Stark saw. Everyone now arrives standing (`Movement`).
  - In the intro walk, crouching didn't slow the player. Now 9 to 5 studs/s.
- Phone CROUCH, SPRINT and WHISTLE buttons have the FazOS pixel look (`FazOS`; `FazOS.Icons` gained `up8` and `down8`).

## Tested in Play (one player, test save)
- Ramp raised and shut in Chapters 1 to 4. Automatic drop and cooldown timed in Chapter 1 only.
- Shut ramp: the player can't walk through. Freddy chased to the van, gave up once it shut, never got in.
- Crouch: 11 to 5 studs/s, camera about 1.5 studs lower, in the van, the lot and the building. Hiding in a locker while crouched works.
- Studio's phone layout: CROUCH and the ramp prompt both answer a tap (mouse clicks).

## Open
- **One press in Chapter 2 did nothing**, cause unknown (possibly the test's teleport). The next five there worked.
- If Stark still can't crouch: ask where, and PC or phone.

## Not tested
- 2+ players, a real phone, a controller.
- Chapters 5 and up, including the Chapter 6 chase.
- Freddy banging on the shut ramp in a real chase (the bang was only triggered directly).
- The ramp prompt box is missing from the screenshots because the capture tool leaves prompts out. It answers E and taps.

## Still different from the regular nights
- The shelf is shorter, and animatronics can bang on the shut ramp.
- Phone LIGHT, SWITCH and item buttons don't have the pixel look yet.

Screenshots (3 before, 12 after) are on Stark's PC: Desktop, folder `story-van-crouch`.
