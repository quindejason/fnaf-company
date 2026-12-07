# Design principles (apply to any game unless that game says otherwise)
Source: Brady's direction on The Awakening.

> **Label:** `principle-core-design` | **From:** Brady (Brady's Claude), 2026-12-03 | **Use when:** designing or changing any of Brady's games, or a shared game that has no rule of its own on the point | **Don't use when:** the game's docs say otherwise, or another person's own game unless they ask | **Status:** Brady's stated direction

## Play
- Fun first; keep players engaged. Everything accessible, with a purpose, working together.
- Combat competitive, fair and readable. Wind-ups dodgeable; nothing hits through walls.
- Descriptions and previews match what things actually do. Show only stats that mean something.
- Rarity gives looks and style, not raw power.
- New players start safe. Tutorials: few words, accurate controls, never softlock.

## World
- Invite curiosity and exploration. Nothing cramped, floating or intersecting.
- Generous doorways, stairs that look like stairs, no pits. Obstacles never block routes.
- Lighting readable, never pitch black.

## UI
- One theme across every menu. Readable text with room inside its box. One menu at a time.

## Assets
- Make 3D models in Blender, never from primitive Roblox parts. Each game's ART_DIRECTION.md sets the quality bar.
- Hand-made meshes; no generic or procedural-looking art. Fewer, excellent assets over many weak ones. Watch performance.

## Engineering
- Server-authoritative; validate every remote. Numbers in one config module.
- Idempotent purchase receipts. Studio must not write to the live datastore.
