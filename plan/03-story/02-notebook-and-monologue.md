# Notebook, monologue box and clue pickups

> Proposal, 20 Dec 2026. Brady: kids must always know where they are in the story; the inner monologue guides them and "forces them to notice things."

## s1 Monologue box (bottom of screen)
- **Look:** a dark translucent strip, bottom centre, 60% screen width (90% on phones), 2 lines max. Small portrait icon on the left: Sam's notebook doodle (not the player's face). Text types out at 45 characters per second, stays 3.5 s after finishing (plus 0.06 s per character), fades over 0.3 s. Tap or [Space] does not skip (avoid kids skipping by accident); [Enter] or the box's small arrow skips.
- **Who sees what:** *personal* lines (I looked at this) show only to that player. *Story* lines (clue found, chapter start, sneak-out) show to the whole crew at once.
- **Queue:** one line at a time, story lines jump the queue, duplicates within 30 s are dropped, at most one personal line every 6 s so it never nags.
- **Voice:** text only at first. Optional later: recorded voice lines or Roblox text-to-speech if it is available and sounds good (Q12).

### Trigger types
| Trigger | How it fires | Example |
|---|---|---|
| Zone enter | Player enters a tagged zone part (CollectionService tag `MonoZone`, attribute `LineId`) | "The kitchen. Smells like old pizza." |
| Notice | Player looks at a tagged object (`Noticeable`) within 20 studs for 0.5 s (camera ray + dot product > 0.9) | "Is that a sticky note on the curtain?" |
| Pickup | Clue or first valuable of a type picked up | "Toby's writing. He was here." |
| Danger | Animatronic spots a player; first time per chapter | "He sees me. Hide!" |
| Hint ladder | No clue progress for 75 / 150 / 225 s | "Toby said he was going to the back." then "The back hallway, past the bathrooms." then a soft glint on the clue |
| Idle in van | 40 s in the van hub without doing anything | "The map shows where to go next." |

## s2 Prompts (UI, separate from the monologue)
- One-time key prompts, centred low above the monologue: "[C] Crouch to stay quiet", "[F] Flashlight", "[E] Pick up", "[N] Notebook", "[M] Map (in the van)". Mobile shows the button glowing instead. Gamepad shows its button.
- **Objective line** top left at all times: one line, verb first. "Find Toby's things (1/3)", "Get back to the van", "Pick where to go on the Map".
- **Screen-edge arrow** only for "Get back to the van" and after the third hint step.

## s3 Notebook ([N], or the notebook on the van bench)
- **Look:** a spiral notebook, lined paper, Sam's handwriting font, Toby's photo paper-clipped to page 1. Sticky-note tabs: **Now**, **Toby**, **Clues**, **Tapes**, **People**. (Art sheet FC-01.)
- **"Now" page** (opens by default): the current goal in one big line plus a small picture of the place. Example: "Go to the new Freddy's. Follow the balloons." This line always matches the HUD objective.
- **Toby page:** his photo, "Toby Ward, 9. Loves Freddy, drawing, hide-and-seek." Below it, "Things we know" grows with ticks: "He was at the first Freddy's ✓", "He is ALIVE ✓".
- **Clues page:** one row per clue with its icon (sticky note, drawing, tape, letter, photo, key), the place it was found and a one-line summary. Tap a clue to see its picture full size. Clues not yet saved (carried, not taken to the van) show greyed with "Take it to the van to keep it".
- **Tapes page:** every cassette found, play button, transcript under it (subtitles on by default). Tapes are also on the van's tape deck.
- **People page:** small cards that appear as the story meets them: Toby, Uncle Ray, "The Voice" (later crossed out and rewritten "The Understudy"), "William Afton (owned Freddy's, vanished)", "H. (left tapes)"; in Ch7 "Toby?" (the animatronic, with the question mark) and the Understudy card gains "It copies voices. It copies FACES. It made a copy of Toby."
- **Walkie log page** (added in Act 1): every walkie message with place, line and replay; players can mark each one "Toby" or "Not Toby" for fun. Act 2 reveals the rule (real Toby says "over") and fills in the answers (`08-saga.md` s8).
- **New-entry badge:** a "!" on the notebook icon when something is added; the monologue says "I should write that down" once in Ch1 only.

### Notebook "Now" lines, Act 1
| After | Now page says |
|---|---|
| Opening hook | "Toby is missing. His walkie went quiet at the old Freddy's. Go there." |
| Ch1 | "Toby left a tape: follow the balloons. Go to the new Freddy's." |
| Ch2 | "A bad man, William Afton, sent parts to Fazbear's Fright. Go there." |
| Ch3 | "The voice is NOT the rabbit suit. It copies voices. Toby's cap pointed to an old house." |
| Ch4 | "Toby is ALIVE. Use the Safe Room key at the first Freddy's." |
| Ch5 | "The machine went back to the new Freddy's for the old animatronics." |
| Ch6 | "Toby's walkie says: under the first Freddy's. Go." |
| Ch7 (in play) | "Find Toby." > after C12 "RUN. Get to the van." |
| C14, Act 1 end | "Toby is inside the machine. Find a way to bring him back." |

## s4 Clue pickups
- **Kinds:** sticky note, crayon drawing, cassette tape, letter or label, photo, key item. Each has its own pickup sound and icon.
- **Pickup:** [E] (hold 0.4 s so nobody grabs it by accident). A close-up card slides up (the note's art, readable text, a Close button). Tapes start playing on pickup with subtitles; the crew hears it if within 40 studs.
- **Shared:** any player's pickup counts for the whole crew (shown in all notebooks, "Found by Name").
- **Saving:** a clue is *carried* until any living crew member reaches the van, then it is saved (`../04-systems/02-save-and-scaling.md` s6). Ch1 exception: clues save on pickup so a kid never redoes the tutorial (Q9).
- **Look in the world:** every clue has a faint warm rim light and sits at eye or table height, never on the floor in the dark. Valuables have a cooler, smaller glint, so kids learn "warm glow = story".
- **Optional collectibles:** "Fazbear Archive" tapes and posters (see `03-easter-eggs.md`) are account-wide collectibles, counted on the lobby board and the notebook's Tapes page. They never block progress.
