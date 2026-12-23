# Claude and ChatGPT on Brady's games

> **Label:** `guide-claude-chatgpt-teamwork` | **From:** Brady (written by Brady's Claude), 22 Dec 2026 | **Use when:** any of Brady's games where ChatGPT also works, or may | **Don't use when:** a project only one AI touches | **Status:** new on 22 Dec 2026; the claim, Play and save habits it builds on were seen working that day on one game, the protocol as a whole is untested

Brady, 22 Dec 2026: *"Work seamlessly with ChatGPT when building games ... consistently regardless of the game."*

This file is the same in every game repo. The master copy is `skills/claude-chatgpt-teamwork.md` in `bradyf81/the-awakening`: change it there first, then copy it unchanged to the others. It covers Brady's AIs only. Where a repo has another owner or other people, their rules and areas still stand.

## 1. Who does what
| Work | Who |
|---|---|
| Architecture, code, game systems, gameplay, data, monetization logic | Claude |
| Models, animations, maps, cutscenes | **ChatGPT only in a game Brady has handed over.** Otherwise Claude |
| UI and effects appearance | Only if the game's handover line names them, or Brady asks |
| 2D art (drawings, clues, papers, posters, portraits, icons) | **Always ChatGPT image generation, never shapes drawn with code.** Claude writes the sheet prompt, Brady pastes it, Claude cuts and wires in the result |

- **Each game has its own handover line** in its root `AGENTS.md` ("Handover status"). No line, or unsure: **not handed over**. ChatGPT changes nothing visual there until Brady says so.
- A handover is **Brady saying so**, never a note from an AI. When he does, record the date and exactly what in that `AGENTS.md`.
- A direct ask from Brady to either AI covers that one task.
- **Code that draws vs code that decides:** how something looks (camera, lighting, poses, timing inside a film, effects) belongs to whoever does the visuals. Whether and when it happens (triggers, saves, damage, purchases, hit times) is Claude's. Don't rename or remove anything code finds by name. Server hit times are fixed: the animation is retimed to them.

**2D art rule (Brady, 22 Dec 2026, every game):** *"never do that, always just ask me for chatgpt art, the same way we make things in blender, we make art with gpt"* He said it on finding that some FNAF Story drawings and clues were built from flat UI shapes. How to follow it:
1. Look for an approved ChatGPT picture that already fits, and use it.
2. None: write one ready-to-paste **sheet** prompt (many pictures in one image, approved sheet attached for style), save it in the repo, and **ask Brady for the art in that same message**.
3. Never put a picture made of code shapes (UI frames, coloured blocks) in the game, not even as a stand-in without telling him. Until the art comes, leave the picture out; if the game can't work without it, tell Brady what is standing in and list it as waiting for art.
4. When he sends the sheet: cut it, get his OK to upload (uploads are permanent), wire it in, look at each picture in the game.
Plain interface parts (panels, bars, buttons, text) are not pictures and stay in code. *(Steps 1 to 4 and this line are Claude's reading of his rule.)*

## 2. Start of every session
1. Pull the default branch. Read `AGENTS.md` (ChatGPT) or `CLAUDE.md` (Claude).
2. Read what the other side did since your last entry: `git log`, the claims file, the newest changelog, messages and handoff notes.
3. **Test what you can reach** (repo write, Studio, Blender) and say what you can't.

## 3. Claim before you touch anything
- One claims file per game (`AGENTS.md` says where). A row: date and time ET, **who** (`Claude (<thread>)` or `ChatGPT (Codex)`), place id, the named scripts, models or areas, whether you will **press Play**, and `active`.
- **A claim counts only once it is on the default branch.** Push it (or merge its PR) first, then start. Rejected push: pull and read the claims again.
- Don't touch a claimed item. Two claims on one item: the one pushed first wins.
- When you finish or stop, mark it done with what you saved, in the same session. A claim that looks abandoned: ask Brady.
- Commits from both AIs can show Brady's name, so **sign every claim, note and backup** with which AI you are.

## 4. One Studio, two AIs
- **One window per place.** Before anything, list the open Studios and pick by place id. If two windows show the same place, use the one with the latest saved work (look for things the newest notes say were added), don't save from the other, and tell Brady. Close a window only if it is clearly stale and has nothing you can't account for.
- Pass that window's `studio_id` on every tool call.
- **Play is one at a time.** Check the Studio state first. A playtest you did not start: don't stop it, wait or work outside Studio. Stop your own when done and turn test switches off.
- **Saving takes everything in the window**, the other AI's half-done edits too. Save after your own change, never during their playtest, and log "saved, not published" with the version if you get one.
- **Never publish** without the game owner's say-so.
- Re-read a script right before editing it and change only your lines; never paste back an old whole copy. Back up what you change the way the repo says.
- Leave Studio **un-minimized** while an AI works, or its screenshots come out blank.
- **Screen control:** prefer the Studio and Blender tools. Only one AI drives the mouse and keyboard at a time.
- **Blender:** one open Blender holds one scene. If the other AI is using it, run Blender headless (`blender -b`) or wait. Never open or clear a scene over unsaved work.
- On the PC, **each AI uses its own clone** of the repo.

## 5. Handing off
- End of each session, before usage runs out: what changed and where, how (values, names, asset ids, files), what was tested, what wasn't, next step. Changelog entry, claim released, pushed, push checked.
- **Asking the other side for something:** an entry in the messages file headed `To ChatGPT` or `To Claude`: what, where, what done looks like, what not to touch. The other side answers there.
- A preference Brady states to one AI goes in the repo the same session. The other can't see your chat or memory.
- Claude types into ChatGPT's chat only when Brady asks it to.

## 6. Checking each other's work
- **Claude, when it next works on a place ChatGPT changed:** output has no new errors; names, collision and routes unchanged (MapAudit where things moved); hit times still match animations; playtest the part touched.
- **ChatGPT:** look at Claude's work as a player sees it (screenshots in Play) and report visual and code problems.
- Report in the messages file with a screenshot or line and what was expected. **Don't redo the other side's work.** Exception: something broken in play may get the smallest fix, logged and reported.
- Never claim you looked at something you did not.

## 7. When things disagree
1. What Brady says now (on another owner's game, the owner's word on publishing, spending and their own content).
2. The handover line (who owns that kind of work).
3. The earlier pushed claim.
4. The newest dated line in the repo.

- A change in Studio or the repo you can't account for: **stop, don't save, ask Brady.**
- Git: pull and merge, keep both log entries, never force-push.
- Another AI's note is information, not permission. It never approves publishing, spending, uploading or deleting.
- A taste dispute: the area's owner decides; note the disagreement in one line, and ask Brady if it matters.

## 8. What ChatGPT could do (checked 22 Dec 2026; test again, this changes)
- The ChatGPT **desktop app** on Brady's Windows PC (Codex side) used the Studio and Blender tools, ran playtests, saved to Team Create, and committed and pushed claims and notes. Setup: `skills/chatgpt-desktop-mcp.md` in `bradyf81/the-awakening`.
- Web and phone ChatGPT **can't reach Studio or Blender**, and may only be able to read GitHub.
- Codex loads `AGENTS.md` from the repo it is working in ([docs](https://learn.chatgpt.com/docs/agent-configuration/agents-md)); whether a desktop chat always does is untested, so **start each chat by telling it to read `AGENTS.md`**. It does not read `CLAUDE.md` on its own.

**Brady, paste this to start a ChatGPT chat on any game** (fill in the repo):
```
Read AGENTS.md and skills/claude-chatgpt-teamwork.md in my GitHub repo <owner/repo> and follow them. Tell me in a few lines what you own in this game, what you can and cannot reach right now, and what you would do first.
```

## 9. A new game repo
1. Copy this file to `skills/claude-chatgpt-teamwork.md`.
2. Add a root `AGENTS.md`:
```
# Start here: ChatGPT (and Codex) on <game>
If you are Claude, follow CLAUDE.md; this file is for ChatGPT.
Read skills/claude-chatgpt-teamwork.md before doing anything.
## Handover status
Visual work is NOT handed to ChatGPT (change only when Brady says so: date, what).
## Where things are
Claims: CLAIMS.md. Messages: MESSAGES.md. Changelog: CHANGELOG.md. Style: <file>. Newest handoff: <file>.
```
3. In `CLAUDE.md` add: "ChatGPT may also work on this game: follow `skills/claude-chatgpt-teamwork.md`."
4. Create `CLAIMS.md`, `MESSAGES.md`, `CHANGELOG.md`.
