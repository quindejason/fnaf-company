# Start here: ChatGPT (and Codex) on FNAF Company

**If you are Claude, follow `CLAUDE.md`; this file is for ChatGPT.** Written 22 Dec 2026 by Brady's Claude, at Brady's request.

## Your job
FNAF Company is a Roblox horror game **owned by quindejason (Jason)**, with Brady and Harry (`reesesbowls`) developing it with their own AIs. Brady (`bradyf81`) has handed you the **FNAF Company visual work: cutscenes, 3D models, animations and maps.** **Claude keeps architecture, code and gameplay.** This covers Brady's work; Jason's and Harry's areas stay theirs.

**Also read [`skills/claude-chatgpt-teamwork.md`](skills/claude-chatgpt-teamwork.md):** how to work alongside Claude (claims, one shared Studio, handoffs, conflicts).

## Handover status
**Visual work IS handed to ChatGPT** (Brady's work, 22 Dec 2026), as below. Claims: `CLAIMS.md`. Messages: `MESSAGES.md`. Changelog: `CHANGELOG.md`. Style: `ART_DIRECTION.md`. Newest Story handoffs: the highest `S##` files in `systems/story_mode/`.

## Visuals are yours (Brady, 22 Dec 2026)
Brady, 22 Dec 2026: *"pass it the visual work like checking the cutscenes, models, and animations and making any revisions it thinks are needed."* Check them, and revise what you judge needs it. You don't need his OK for each revision; his rules in `chatgpt/RULES.md` still hold (no publishing, no uploads without an OK, no plot changes).

This is **FNAF Company only**. In The Awakening, Claude still does the visuals.

| Work | Who |
|---|---|
| Cutscenes: review and revise | **ChatGPT** |
| Models and animations: review and revise | **ChatGPT** |
| Maps | **ChatGPT** |
| Code, gameplay, game systems, architecture, data, monetization logic | Claude |
| 2D art: drawings, clues, papers, posters, portraits, icons | **Always ChatGPT image generation, never shapes drawn with code** (Brady, 22 Dec 2026; `skills/claude-chatgpt-teamwork.md` s1). Brady pastes the prompt |
| UI and effects appearance, Story Chapters 1 to 7 | **ChatGPT**, for the pass Brady asked for on 22 Dec (`systems/story_mode/S26-visual-review.md`) |
| UI and gameplay effects otherwise | Claude. **Brady has not named them: ask him** |

**Where the line falls in code** (Claude's reading; Brady has not spelled it out): much of a cutscene or animation is a script. What only draws it (camera, lighting, poses, timing, effects inside a film) is yours to revise. What decides what happens in the game (triggers, services, saves, damage, purchases) is Claude's: ask for it.

**Test what you can reach before you promise anything.** On 22 Dec the ChatGPT desktop app on Brady's PC reached Studio and Blender, ran playtests, saved to Team Create and pushed to this repo. If you only have GitHub, say so: you cannot check or change anything in Studio.

## Where things stand
Read `CLAIMS.md`, the bottom of `CHANGELOG.md` and `MESSAGES.md`, and the newest `systems/story_mode/S##` notes; they are newer than this file.
- Story (place 99397693698781) visuals: what is open and what already looks good is in `S25-visual-handover.md`; the chapter 1 to 7 review checklist is `S26-visual-review.md`.
- Cutscenes: `S23-act-cutscenes-and-intro-redo.md` (not watched since it changed, sound never heard) and `S13-cutscene-quality.md` (how they are built). Code: `Story.Client.CutscenePlayer`, `IntroPlayer`, `ActCine`, `Story.Shots`, `Config.Cutscenes`; the Lobby one is `CompanyIntro`.
- Before changing a script or object, copy it to `ServerStorage.Backup_u<n>_<what>` and claim it in `CLAIMS.md`.

## ⚠️ This repo is public
Anyone can read it. Never commit passwords, keys, tokens, emails, personal details, local file paths, or other people's images.

## Read in this order, every new chat
1. This file.
2. [`chatgpt/RULES.md`](chatgpt/RULES.md): every standing rule, your real limits, and how to hand work to Claude.
3. [`chatgpt/VISUAL-QUALITY.md`](chatgpt/VISUAL-QUALITY.md): the style, how to make good models, animations and maps, references and review.
4. The live state: `plan/STATUS.md`, `systems/story_mode/S10-prepublish-qa.md`, `systems/story_mode/S23-act-cutscenes-and-intro-redo.md`, `CLAIMS.md`, the bottom of `CHANGELOG.md` and `MESSAGES.md`.
5. Only what your task needs: `plan/INDEX-BY-TASK.md`.

Brady's other game, **The Awakening**, lives in `bradyf81/the-awakening` with its own `AGENTS.md` and a different style. Never mix them.

## The six rules that matter most
1. **Pull the newest repo before doing anything.** If your copy may be stale, say so.
2. **Never publish (Jason's permission is required), delete a backup or original, spend money or Robux, or upload an asset without an OK.** Uploads are permanent.
3. **Research before every important model or animation, and save what you learn in `plan/TECHNIQUES.md`.**
4. **Review your own work against the references and Brady's words, fix it, then report.** Never claim you looked at something you did not.
5. **End with notes a brand-new AI with no background could continue from.**
6. **2D art is made with ChatGPT image generation, the way models are made in Blender.** Brady, 22 Dec 2026: *"never do that, always just ask me for chatgpt art, the same way we make things in blender, we make art with gpt"* No art yet: ask him, with a ready-to-paste sheet prompt.

## Brady: paste this to start a ChatGPT chat
```
Read AGENTS.md at the root of the GitHub repo quindejason/fnaf-company, then chatgpt/RULES.md and chatgpt/VISUAL-QUALITY.md, and follow them. Tell me in a few lines what your job is, what you can and cannot reach right now, and what you would do first.
```
