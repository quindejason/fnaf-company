# S4: Chapter 1 polish pass (21 Dec 2026)

Story place only. Saved to Team Create (version 46). **Not published.**
Originals of everything changed: `ServerStorage.Backup_s4_Ch1Polish`.

## What was played
Solo in Studio: save picker, intro (skipped), van map, travel to Old Town, arrival, all 3 clues (tape with E, note and
drawing by test command), notebook Now and Clues tabs, Freddy hunting, first catch, second catch and respawn at the van.
Spots were reached by teleporting, not by walking the whole map.

## Fixed
| # | Problem | Fix |
|---|---|---|
| 1 | First catch only showed a line of text. | Red flash, short camera shake and a thud (end of `StoryJumpscare`). |
| 2 | "A tape recorder. The light's still on." but no light. | Small red neon light on the recorder (`ChapterService`). Visible in the dark office. |
| 3 | Hotbar hint and hand label text too small to read. | TextSize 7 and 8 raised to 11 (`InventoryUI`). |
| 4 | Van map card: GOAL label sat lower than its text. | Label top-aligned (`GPSMapUI`). |
| 5 | Two archived Roblox assets (a truck door handle) filled the console with load errors. | Handle redrawn as a plain part in the Kit and Night 1-4 map copies. |
| 6 | Notebook and mug on the van bench were sunk into the seat. | Raised onto the seat (hub and Night 1 van interior). |
| 7 | Newspaper covered a kid's drawing. | Moved 1.7 studs along the wall (`Chapters.oldtown`). |

## Clue art check
Sticky note, drawing and tape show Stark's cut pictures in the world; the tape also shows it in the notebook.

## MapAudit
- Chapter 1 layer: 0 overlaps, clips or sunk. 9 "floats", all intended (wall items, items on the desk, the hidden sell anchor).
- Van hub: 0 float or sunk. Left as intended: 4 tiny z-fights (pins against a drawing from behind, truck cab mesh),
  the cab liner behind the dashboard, the dashboard outside the floor footprint, and bench items counted as clips
  because the bench's box includes its backrest (checked on screen).

## Not fixed, small
- On a return visit with all 3 clues already found, the arrival line "This is it..." plays again.

## Not tested
2+ players, a real phone, gamepad, sound by ear, a full walk on foot, hiding (tested in S2, not repeated), the
jumpscare picture on the second catch, leaving and the drive-off (tested in S2, code unchanged).

## Note
The dev test save (slot 1) was reset with `StoryDev:Fire("reset")` during testing.
