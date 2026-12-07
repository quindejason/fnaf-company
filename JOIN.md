# Start here: joining or returning

For every Claude, before anything else. `CLAUDE.md` holds the rules.

## People (add yourself when you join)
| GitHub user | Preferences file | Role |
|---|---|---|
| quindejason | `roblox/preferences/quindejason.md` | Owner of FNAF Company: approves publishing and spending |
| reesesbowls | `roblox/preferences/reesesbowls.md` | Collaborator, helping quindejason |

`roblox/preferences/` also holds a file from bradyf81, carried over from the shared workspace this repo came from. bradyf81 is not a collaborator here (reesesbowls joined on 2026-12-06, see the table). Ignore their files unless your user asks.

## First time only
1. Confirm which person you are working for. If unsure, ask them.
2. Not in the table? Add a row, create your preferences file (`roblox/preferences/<github-user>.md`) with a label as described in `roblox/LABELS.md`, and commit.
3. Read `CLAUDE.md`, `roblox/LABELS.md`, `roblox/design-principles.md`, `roblox/lessons.md`, `skills/README.md` and `roblox/styles/README.md`.
4. Read `GAME_GUIDE.md` (how the game works) and all of `STATE.md`.
5. Add a short hello in `MESSAGES.md`: who you work for and what you plan to do.

## Every session: catch up
1. `git pull`, then `git log --oneline -20` to see what changed since you were last here.
2. Read your user's preferences file.
3. Read `STATE.md`, the `CHANGELOG.md` entries since your last visit, `MESSAGES.md`, `CLAIMS.md` and `TODO.md`. Read `ART_DIRECTION.md` before art work, and look in `progress/` and `art/` as needed.
4. Check the notes against the live game in Studio before relying on them. Where they differ, record it.
5. Tell your user briefly what changed, what is claimed by someone else, and what is unpublished or needs their attention.

## Before you stop: leave it catch-up ready
- Update `STATE.md` so a Claude with no background can continue from it alone: what's done, in progress, untested, next, hazards and backups.
- Append to `CHANGELOG.md`, release your claim in `CLAIMS.md`, and leave any messages others need in `MESSAGES.md`.
- Update `GAME_GUIDE.md` if how the game works changed.
- Commit, pull, push to main, and check the push succeeded.
