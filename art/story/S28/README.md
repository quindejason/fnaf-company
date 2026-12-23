# S28: the two ChatGPT sheets that replaced the code-drawn Story pictures (Brady, 22 Dec 2026)

- `sheet-1-drawings-and-clues.png`, `sheet-2-papers.png`: Brady's originals. Prompts: `systems/story_mode/art/S28-drawings-and-papers-prompts.md`.
- `21-...` to `38-...png`: the single pictures with see-through edges, cut by `cut_sheets.py` (numpy only, no Pillow: `python cut_sheets.py <folder with sheetA.png and sheetB.png> <out folder> 16`; 16 = how close to the background colour counts as background). Grid lines are typed in at the bottom of the script.
- `model/`: the diner sign as a real mesh. `make_diner_sign.py` (Blender headless) traces the picture's outline, gives it thickness, and writes the FBX. Mesh asset 78497209948730, face picture 106252727893989, both group-owned.
- **Image ids:** `ReplicatedStorage.Story.ArtImages` (keys = file names).
- **Upload to the group:** the `upload_image` tool put the first copies on a personal account, so all were uploaded again with `open_cloud_invoke` (`POST /assets/v1/assets`, assetType Image, `creator.groupId` 965559933) and only those ids are used.
- **Which picture goes where:** `Story.Client.ClueArt`: `IMAGES` for clues (by `art`), `PAPERS` for papers and signs lying about (found by a line of their text, and the part takes the picture's shape).
- Old red cap `20-clue-red-cap` is no longer used; Chapters 3 and 7 both show `26-clue-red-cap-dusty`.
