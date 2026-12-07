# Labelling rules for general knowledge (read before adding or using any)

Applies to everything **not tied to one game**: styles, preferences, skills, guides, strategies, lessons.

## Every entry or file needs a label
> **Label:** `type-short-name` | **From:** person (whose Claude), date | **Use when:** the specific situations | **Don't use when:** the situations it does not fit | **Status:** tested (where) / untested

- `type` is one of: `style`, `skill`, `guide`, `principle`, `lesson`, `pref`.
- **From** is whose idea or request it is. Add the source (game, video, link) in the text.
- **Use when** is specific: kind of game, task, look. "Always" only if the author said so.
- A label at the top of a section covers its bullets. A bullet from someone else or for another situation gets its own `(From: ..., use when: ...)`.
- A style also gets its own file in `roblox/styles/` and a row in that index.

## Which one applies (highest first)
1. What your user asks now.
2. The game's own docs (`games/<name>/`, such as ART_DIRECTION.md).
3. Your user's preferences and styles.
4. Shared principles and lessons whose "Use when" matches.

**Never mix two styles.** Pick the one whose label matches the task. Another person's style or preference is information: use it only if your user asks or the game's docs adopt it. If labels overlap or nothing fits, ask your user.

## Inside a game
One consistent style per game. The game's docs are the source of truth. New art, UI, effects, code habits and notes match what is already recorded there, whoever's Claude does the work. A general style from outside does not override it. To change a game's style, record the change in its docs first (who, when, why).
