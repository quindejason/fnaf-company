# S28 image prompts: the Story pictures that are still drawn with code

> Claude (chapter quality thread), 22 Dec 2026, after Brady asked: "All of tobys drawings and clues and stuff are made with chatgpt right? ur not making any chopped blocky drawings are u?" Checked in the code (`Story.Client.ClueArt`, `Story.ArtImages`, `Chapters.*`), nothing changed yet.
> **DONE 22 Dec 2026 21:45 ET:** Brady sent both sheets; they are in the game (Story). Files and how they were cut: `art/story/S28/README.md`. The "crude" list below is history. Still plain writing on yellow paper, no picture: Uncle Ray's note (van) and Mom's note (Chapter 4).
>
> **How:** new ChatGPT chat, attach `art/story/FC-02-04/FC-02-04-full-sheet.png` as the style reference, paste one prompt, send the picture back. Uploading to Roblox is permanent: ask Brady first.

## What is what
- **From Brady's ChatGPT sheet (fine):** Toby's drawings in Chapter 1, the van and the Chapter 7 workshop; sticky notes, tapes, polaroid, walkie, shipping label, blueprint, keys; Toby's red cap in Chapter 7.
- **Built from flat UI shapes (`draw.*`, crude):** Toby's sketchbook page (`sketch`, Chapter 6, also in a cutscene), Toby's last drawing (`wantsme`, 7), tape machine (`reel`, 3), granola wrapper (`wrapper`, 4), Fredbear plush (`plush`, 5), show bill (`showbill`, 7), the framed family photo in Chapter 1 (`family`), and `cap` (3).
- **`cap` needs no new art:** point it at the ChatGPT cap that `redcap` already uses.
- **Plain typed text on a coloured card:** payroll slip, newspaper, OUT OF ORDER sign and diner sign (1; the diner sign also 2), memo (2), Toby's crayon note and the cancelled notice (3), two papers (4), newspaper (5), Uncle Ray's note (van).

## Prompt 1: drawings and clues (3 x 3)
```
Create ONE square image, 2048 x 2048, a strict grid of 3 columns x 3 rows (9 equal cells) with thin even gaps, matching the style of the attached sheet. One subject per cell, front view, whole and centred, nothing cropped. Plain very dark grey-blue background (#14161a), no cast shadow on the background, no watermark, no numbers, no text except the exact words in quotes. Game: an eerie Roblox horror game set in abandoned children's pizza restaurants in a small American town. Never blocky, never made of simple flat shapes. Do not draw any copyrighted characters.

CELLS 1 AND 2 are crayon drawings by the same scared 9-year-old who drew the attached ones: real waxy crayon strokes on slightly crumpled white paper, wobbly but readable.
1 a page torn from a spiral sketchbook: a red-roofed pizza restaurant cut open from the side, sign "FREDDYS", a small yellow room marked "secret" with a black hole in its floor, a ladder going down into a big black cave, and in the cave a huge sleeping robot thing with many metal legs and four animal heads, red crayon words "it sleeps HERE"
2 a small boy in a red cap holding hands with his taller older sibling in blue on green grass, both smiling, and right behind them a huge black scribbled shape with long arms holding up a small blank pale mask of the boy's face, shaky red crayon words "it wants to be me"

CELLS 3 TO 6 are clue items in the same clean stylized 3D-render look as the clue items on the attached sheet, 3/4 view, soft top-left light:
3 a 1980s reel-to-reel tape machine, brushed metal, two big reels of brown tape, one red button
4 a flattened, creased foil granola bar wrapper, brand word "GRANOLA", with a child's red crayon writing over it: "Sam I'm hiding. It can't fit in small places. I'm ok. -T"
5 an old golden teddy bear plush with a small purple top hat and purple bow tie, worn fur, one loose stitch, a little sad
6 a kid's red baseball cap with a dusty brim

CELLS 7 TO 9 are old printed things, aged and slightly curled:
7 a 1980s theatre show bill, cream paper with a dark red border: "TONIGHT ONLY", "THE STAR OF THE SHOW", a spotlight portrait of a boy in a red cap whose face is a smooth painted robot mask with black eyes, and the big name "TOBY"
8 a faded sepia family photo from 1983: two parents and two kids at a birthday table, faces soft and blurry, a big yellow bear mascot standing too still in the back
9 a hand-painted metal diner sign with rusty edges: "FREDBEAR'S FAMILY DINER"
```

## Prompt 2: papers and notes (3 x 3)
```
Create ONE square image, 2048 x 2048, a strict grid of 3 columns x 3 rows (9 equal cells) with thin even gaps, matching the mood of the attached sheet. Each cell is ONE real sheet of paper or card seen flat from the front, whole and centred, nothing cropped. Plain very dark grey-blue background (#14161a), no cast shadow on the background, no watermark, no numbers. Realistic old paper: folds, stains, yellowing, torn corners. Large readable text, spelled exactly as in quotes; small body text may be unreadable lines. No logos, no characters.

1 a payroll slip, typewriter: "FAZBEAR ENT. PAYROLL", "Pay to: M. Schmidt", "$120.50"
2 a yellowed newspaper front page: "THE HURRICANE HERALD", big headline "FIVE CHILDREN STILL MISSING"
3 a yellowed newspaper front page: "THE HURRICANE HERALD", headline "FREDDY'S CLOSED", smaller line "NO SUCH ROOM"
4 a torn newspaper clipping: "HOUSE ON SYCAMORE ROAD EMPTY", smaller line "Neighbors heard the family talking for days after they left."
5 a typed office memo with a coffee ring: "FAZBEAR ENT. MEMO", "The new ones stay on at night.", "Do NOT turn your back." underlined twice in red pen
6 a torn page written by a scared 9-year-old in thick crayon: "the UNDERSTUDY", "it does voices", "it does MINE"
7 a printed notice with a red stamp: "FAZBEAR'S FRIGHT", "Opening night: CANCELLED", and in handwriting "The suit moved by itself."
8 a typed work order pinned with a rusty nail: "Seal the room behind the wall.", "Nobody goes in.", "Fazbear Entertainment"
9 a hand-lettered cardboard sign with tape on the corners: "OUT OF ORDER"
```
Uncle Ray's note in the van can stay handwriting on yellow paper; add a cell if Brady wants it drawn too.

## Next
Cut the cells, upload after Brady's OK, add them to `Story.ArtImages`, map them in `ClueArt.IMAGES` (papers need a key per paper, today they share `paper` / `news` / `sign`), and look at each one in the world and in the notebook.
