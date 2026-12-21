# Art list and ChatGPT image sheet prompts

> Proposal, 20 Dec 2026. FNAF Company's look is set by `../ART_DIRECTION.md` (realistic, muted, scary; not The Awakening's Awakening OS, which is for The Awakening only). Brady's standing rule applies here too: **never ship blocky or overly simple art**; for 2D art, give Brady a ready-to-paste ChatGPT prompt designed as a **sheet** (one image, many matching assets), then slice it (`../../../skills/`, same slicing method as The Awakening's sheets).

## s1 How to use these prompts
1. New ChatGPT chat per sheet. Paste the **style block** (s3, FC-00), then the sheet block, as one message. Once a sheet is approved, attach it as the style reference for the next sheets of the same family.
2. Size: 1536 x 1024 landscape unless the sheet says otherwise. Strict grid, plain background, no text unless the sheet asks for it.
3. **ChatGPT may refuse to draw FNAF's own characters** (copyrighted). Prompts below describe them generically ("a brown animatronic bear mascot"). Character likeness comes from our existing 3D models, not from 2D art.
4. Post the image in the project chat; a Claude slices it into `../art/story/<sheet id>/`.

## s2 Models (Blender, rigged where they move)
| Model | Use | Notes |
|---|---|---|
| **The Understudy** (amalgam) | Ch6 chase, C6 to C8 | built from the existing Freddy, Bonnie, Chica, Foxy models' parts; 14 studs tall crouched; rig with 4 limbs and a spine; anims: crawl loop, roar, lunge, stuck-in-door claw. Concept sheet FC-09 first |
| **Toby's animatronic** ("Toby?") | Ch7 finale, C12 to C14; Act 2 roamer | kid-sized endoskeleton about 4.5 studs, wearing Toby's red cap, striped hoodie and one untied sneaker, a soft rubber costume face copied from Toby (never skin, no gore), eye lights behind the eye holes, metal fingers out of the sleeves, Toby's walkie clipped to its chest; anims: idle sway, walk, burst run, crawl, flinch, bow, wave, catch. Concept sheet FC-10 first |
| Workshop set | Ch7 | benches of endoskeleton parts, wig stands with blank rubber faces, the walkie wall, a tiny curtained stage and chair, fuse boxes, service lift |
| Van interior | hub | 8 x 16 studs, cab, bench, shelf terminal, tape deck, cork board |
| Scenery tiles | hub window | 3 sets x 4 tiles of 400 studs (forest road, town street, bridge) |
| Safe Room damage set | Ch5 | broken-outward plaster, scratches, dust mark decal |
| Golden Fredbear plush | Ch5 valuable | small prop |
| Broken toy parts | Ch6 | Toy Bonnie head, arms, BB on his side, torn wires |
| Valuables (about 12) | all chapters | small props matching FC-05 icons |
| Clue props (about 12) | all chapters | matching FC-04 icons |
| Hook set | opening | parking lot slice and pizzeria facade (reuse Classic's planned lot) |
| Arcade cabinets | easter eggs | one cabinet model, swappable screen art |
**Brady, 20 Dec 2026 (Q22):** models and animations are made in **Blender**; reuse the existing maps and animatronics, and make every new thing match how the existing ones are built (check the live models' scale, rig and materials first).

## s3 Sheet prompts

### FC-00 Style block (paste first, every time)
```
Game asset sheet for a realistic, eerie Roblox horror game set in a small American town, inside abandoned pizza restaurants for children. Style: painted, semi-realistic, slightly worn and dusty, muted desaturated colours with warm practical light (flashlight beams, old bulbs) against cool dark shadows. Clean readable silhouettes that still read at small size on a phone. Every cell: one subject, centred, same scale, same soft top-left light, same plain very dark grey-blue background (#14161a), no cast shadow on the background, no text unless asked, no watermark, strict even grid with thin gaps.
```

### FC-01 Notebook UI kit (4 x 3)
```
Sheet of 12 UI pieces for a kid's spiral notebook used as a game menu, flat front view: 1 an open spiral notebook two-page spread with lined paper, 2 a single lined page, 3 to 7 five coloured sticky-note tabs (yellow, pink, blue, green, orange), 8 a metal paperclip, 9 a strip of clear tape, 10 a torn paper scrap, 11 a small Polaroid photo frame (empty), 12 a red pushpin. Slight coffee stains and pencil smudges, warm paper colour.
```

### FC-02 Toby's crayon drawings (4 x 2, square cells)
```
Sheet of 8 crayon drawings by a 9-year-old on white paper, each on its own sheet of paper with slightly crumpled edges, wobbly lines, bright crayon colours, childlike but readable: 1 a big building with balloons and a toy blue bunny, words "the NEW Freddys" in kid handwriting, 2 a very tall thin grey robot with no face and a smile drawn on in black marker, words "the UNDERSTUDY", 3 long yellow hallways with fluorescent lights, 4 an older sibling and a small kid holding hands, 5 a brown bear robot on a stage singing with music notes, 6 a dark spooky attraction building with a tall rabbit shape in the window, 7 a big red arrow pointing right with "THIS WAY SAM", 8 a dark place with a huge sleeping shape made of four animal robot heads, words "where it sleeps".
```

### FC-03 GPS map icons (4 x 3, 1024 x 768)
```
Sheet of 12 icons for a 1990s car navigation screen, glowing phosphor green on black with faint scanlines, simple bold pixel-smooth vector shapes (not blocky): 1 a pizza restaurant with a party hat, 2 a newer restaurant with a balloon, 3 a haunted-attraction sign with a rabbit ear silhouette, 4 a two-storey house, 5 a question mark in a circle, 6 a padlock, 7 a dollar sign coin, 8 an exclamation mark in a red circle (red allowed here), 9 a van seen from above as an arrow, 10 a faint question mark with dotted outline, 11 a skull, 12 a notebook.
```

### FC-04 Clue item icons (4 x 3)
```
Sheet of 12 story clue items, 3/4 top-down view, each slightly glowing warm at the edges: 1 a yellow sticky note with crayon writing, 2 a folded crayon drawing, 3 a cassette tape with a handwritten label, 4 an old typed letter, 5 a faded Polaroid photo, 6 a ring of old keys with a paper tag, 7 a toy walkie-talkie shaped like a bear, 8 a rolled blueprint, 9 a kid's sketchbook, 10 a clipboard work order, 11 a shipping label on cardboard, 12 a kid's red baseball cap.
```

### FC-05 Valuables icons (4 x 3)
```
Sheet of 12 sellable valuables found in an old pizza restaurant, 3/4 top-down view, cool small glint on each: 1 a bundle of cash with a rubber band, 2 a cheap prize-counter toy rubber duck, 3 a glass jar of arcade tokens, 4 a worn brown bear plush with a top hat, 5 an arcade circuit board, 6 a robot eye with a glowing pupil, 7 a robot voice box with wires, 8 an antique wind-up music box, 9 a golden bear plush (shiny, the rare one), 10 a vintage metal diner sign, 11 an ice-cream scoop with a clown handle, 12 a leather wallet.
```

### FC-06 Shop and upgrade icons (4 x 3)
```
Sheet of 12 shop icons for a survival horror game, 3/4 view: 1 a D-cell battery, 2 a wind-up noise maker toy, 3 a red road flare, 4 a first-aid kit with a lightning bolt (second wind), 5 a van horn button, 6 a lockpick set, 7 a big heavy flashlight with a bright beam, 8 a large backpack, 9 a walkie-talkie with a scanning signal, 10 a pair of soft sneakers with a "shh" feel, 11 a radar screen, 12 a stack of coins with an up arrow.
```

### FC-07 Paper props for walls (4 x 2, portrait cells)
```
Sheet of 8 printed paper props for walls in an abandoned children's pizza restaurant, front view, aged and faded, readable large text only where stated: 1 a MISSING poster with a photo of a smiling 9-year-old boy in a red cap, text "MISSING - TOBY WARD - AGE 9", 2 a newspaper page with the headline "FIVE CHILDREN STILL MISSING" and unreadable columns, 3 a cheerful "CELEBRATE!" poster with three cartoon animal musicians (a bear, a rabbit with a guitar, a chicken), 4 a "SORRY! OUT OF ORDER" sign, 5 an employee of the month frame with a blurry photo, 6 a rental flyer "ROBOT FRIENDS FOR YOUR PARTY!", 7 a technical blueprint titled "PROJECT: UNDERSTUDY" showing a thin robot skeleton, 8 a safety notice "SPRINGLOCK SUITS: READ BEFORE USE".
```

### FC-08 Mode select key art (3 x 1, 1536 x 640)
```
Three matching cinematic key-art panels for a horror game's mode select, same foggy night parking lot, low camera, realistic painted look: 1 a rusty salvage van with one headlight on and a missing-child poster on its side, a toy walkie-talkie on the ground, 2 a clean white company work van with its back doors open and warm light inside, 3 a metal service door in a brick wall, half open, sickly yellow fluorescent light spilling out onto wet asphalt. No characters, no text.
```

### FC-09 The Understudy concept turnaround (1536 x 1024, 3 views)
```
Concept turnaround (front, side, top) of a huge crawling monster made of four broken animal mascot robots fused together: a brown bear robot's head and chest at the front as the main face with glowing eyes, a purple rabbit robot's long arms as its front legs, a yellow chicken robot's beak as its lower jaw, a red fox robot's hook hand and second head on its back, joined by exposed metal endoskeleton spine and thick cables. Too big to stand: it crawls on four limbs, back hunched. Worn fur, torn fabric, sparks. Scary but not gory, no blood. Neutral grey background, orthographic views lined up.
```

### FC-10 Toby's animatronic concept turnaround (1536 x 1024, 4 views)
```
Concept turnaround (front, side, back, and a close-up of the face) of a small child-sized animatronic robot, about the height of a 9-year-old, made of a dark, slightly rusty metal endoskeleton. It wears a little boy's clothes: a red baseball cap, a red-and-white striped hoodie a bit too big for it, worn jeans, one untied sneaker. Its face is a soft rubbery costume mask made to look like a smiling, freckled 9-year-old boy with messy brown hair poking out under the cap; the mask looks right from far away and wrong up close: fixed smile, no blinking, small glowing white lights behind the eye holes, a thin seam along the jaw. Thin metal fingers poke out of the sleeves. A toy walkie-talkie is clipped to its chest. Pose: standing still, slightly tilted head. Creepy but not gory: no blood, no real skin, no wounds. Neutral grey background, orthographic views lined up, the face close-up in the right column.
```

## s4 Which sheets first (FC-02 + FC-04 combined: see `07b-ch1-sheet-prompt-FC-02-04.md`)
1. FC-02 (Toby's drawings) and FC-04 (clue icons): needed for Ch1.
2. FC-01 (notebook), FC-03 (GPS): needed for the Story core.
3. FC-07 (posters), FC-05 (valuables), FC-06 (shop).
4. FC-08 (lobby) for Phase 1; FC-09 before modelling the Understudy; FC-10 before modelling Toby's animatronic (Phase 4).

## s5 Done so far
- **FC-02 + FC-04 (Ch1 drawings and clue icons): generated 20 Dec 2026.** Prompt: `07b-ch1-sheet-prompt-FC-02-04.md`. Sliced cells and README: `../art/story/FC-02-04/` (cells 01 to 08 are Toby's drawings, 09 to 20 are clue items drawn as stylized 3D-render looks, to be used as references for the Blender item models).
