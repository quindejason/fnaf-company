# The amalgamation chase (Ch6 set piece)

> Proposal, 20 Dec 2026, from Brady's idea: a giant mass of Freddy, Bonnie, Chica and Foxy, too big to stand, crawling through the hallway with its back scraping the ceiling; a Doors-style run with things to crouch under, jump over and dodge; touch something and it gets you; out the door, it slams into the wall and cracks it; run to the van.
>
> **Verdict on the idea: keep it, it is the strongest beat in the plan.** Two changes recommended: (1) a forgiving stumble instead of instant death on the first bump (Q10), because kids on phones will hit things and the chase is long; (2) the chase is a **separate corridor section built for it** (a "story layer" behind the wrecked map), not the normal Night 2 hallways, so it can be tuned without breaking Classic.

## s1 The monster: "the Understudy" (amalgamation form)
- **Size:** 14 studs tall at the shoulders when crouched, 12 wide, 22 long. Hallway is 12 wide and 13 tall, so its back scrapes the ceiling (sparks and falling tiles every few seconds).
- **Build:** one body, four heads' worth of parts: Freddy's head and chest at the front (main face, eyes are the light source players see), Bonnie's long arms as front legs, Chica's beak as a lower jaw under Freddy's head, Foxy's hook arm and a second Foxy head on the back, cables and endoskeleton spine joining them. Moves on four "arms", dragging its back half.
- **Sound:** four jingles at once, slowed; servo screech; metal scraping on the ceiling (positional, so players hear how close it is).
- **Model:** Blender rigged mesh made from the existing animatronic models' parts (`../07-art-and-chatgpt-sheets.md` s2). A crawl cycle (1.2 s loop), a roar, a lunge and a "stuck in the doorway" animation.

## s2 Route (about 880 studs, 35 to 40 seconds, 6 segments)
Speeds: player sprint during the chase is fixed at 24 studs/s (forced sprint, no stamina drain). The Understudy follows the route at a "rubber band" speed: starts 30 studs behind; speeds up if the leading player is more than 45 studs ahead, slows if under 15, so it always feels close.

| # | Segment | Length | Obstacles | Teaching |
|---|---|---|---|---|
| 1 | Office hallway | 150 studs | Straight, ceiling tiles fall behind the player (scenery, cannot hit) | Just run. Prompt "SPRINT" |
| 2 | Party room | 200 studs | 3 flipped party tables (jump), a row of chairs on one side (dodge right) | Jump. Prompt "[Space] JUMP" the first time |
| 3 | Kitchen | 160 studs | 2 fallen steel shelves at chest height (crouch-slide under), a hot spark spray from a cut cable on the left (dodge right) | Crouch. Prompt "[C] DUCK" |
| 4 | Choice corridor (the Doors nod) | 80 studs | Two doors. One has a Toby crayon arrow lit by a flickering bulb; the other is blocked by debris (running into it is a bump) | Look for Toby's arrows |
| 5 | Prize corner | 170 studs | Mix: ceiling pipe drop (duck), toppled prize shelves left then right (dodge), Balloon Boy rolls across the floor (jump) | Everything at once, more space between hazards |
| 6 | Entrance hall | 120 studs | Straight sprint, front doors burst open by the first player; the Understudy is closest here for drama | Out the door, C7 plays |

Doors' Seek chases are about this long; longer gets tiring on phones. Segments 2, 3 and 5 hold 3 to 5 hazards each (about 14 in total).

**Spacing rule:** at 24 studs/s, at least 1.4 s (34 studs) between two hazards; 2 s before any hazard that needs a different input than the last one. Every hazard is lit (warm light) and visible 3 s ahead. Hazards alternate sides so a player who only holds forward will fail, but a kid who looks will make it.

## s3 Bumps, getting caught, and retries
- **Bump** = touching a hazard hitbox (slightly smaller than the visible object, by 0.5 studs each side, to feel fair).
- **Default (recommended):** first bump = stumble: 0.6 s slowdown to 14 studs/s, camera shake, the Understudy closes 15 studs. A second bump within 8 s, or the Understudy reaching a player, = caught (C10 jumpscare).
- **Brady's original:** any bump = caught. Offer it as the **"Brave"** difficulty or the rule at 3+ players (Q10).
- **Caught players:** in a crew, they become a spectator following the nearest runner; if at least one player escapes, the chapter counts as complete for everyone and caught players wake in the van with the rest.
- **Everyone caught:** **retry from the chase start** (the sketchbook stays picked up), not from the start of the night. This is a deliberate exception to the normal death rule (`../04-systems/02-save-and-scaling.md` s6) because a long chase plus a full redo would make kids quit. C6 is shortened to 2 s on retries.
- **Fail-safe:** after 3 failed attempts, the stumble allowance becomes 2 bumps and the Understudy starts 10 studs further back. Nobody is told; it just gets kinder.

## s4 Controls on every device
- PC: forced sprint, A/D to dodge, Space to jump, C or Ctrl to duck (hold for slide).
- Mobile: forced forward run; big **JUMP** and **DUCK** buttons on the right, move stick for left and right. Buttons glow 1 s before each hazard needs them (first attempt only).
- Gamepad: A jump, B duck, left stick dodge.
- Check the game already supports crouch and slide-under (Q11); if not, add a 0.8 s crouch-slide that lowers the hitbox to 2.5 studs.

## s5 Build notes
- Built as a separate corridor model reached through the wrecked office door (a seamless "story layer" set). Players never notice it is not the real Night 2 layout, because the wrecked dressing hides the joins.
- The Understudy is server-driven along a path (a list of nodes), not by normal AI; its position is replicated and the client smooths it. Collision with hazards is checked on the server with generous lag tolerance (0.15 s rewind).
- Analytics per attempt: `chase_start`, `chase_segment_reached(n)`, `chase_bump(segment, hazard)`, `chase_caught(segment)`, `chase_escape(attempts)`. Tune hazards where more than 30% of first attempts fail.
