# 🔴 HIGH PRIORITY: the scrap loop (Brady, 1 Jan 2027)

**Status: NOT STARTED.** Brady will have a Claude build this soon. The text under "Brady's notes" is his, complete and in his wording. Tick the boxes here as parts land.

## Before you build
- **The live game is the reverted 22 Dec version plus later patches,** not Story/ENDLESS. Check the top of `STATE.md`, `systems/revert_dec22/README.md` and the newest `CHANGELOG.md` entries, **and the branch `claude/night5-lowlight-works`** (Night 5 notes, not in `main` as of 1 Jan 2027). Live place versions may be newer than any note: read the live version in Studio before you edit.
- Claim your scripts in `CLAIMS.md`. UI follows `systems/fazos/README.md`. Publishing needs quindejason's permission.
- Numbers are Brady's examples ($45 plush, $130 quota, +$25, $85 carried). Check them against the live quota and scrap values.

## Checklist
- [ ] 1. Guaranteed valuable item near the Night 1 entrance
- [ ] 2. Satisfying scrap pickups
- [ ] 3. Show what players are carrying
- [ ] 4. Satisfying deposit
- [ ] 5. Greed: reasons to go over quota ("probably the most important long-term change")

## Brady's notes

### 1. Give players something valuable immediately
Guarantee a high-value item near the entrance of Night 1, somewhere visible as soon as they walk inside.

Imagine finding a glowing Golden Freddy plush worth $45 against a $130 quota.

Suddenly, the player has something worth protecting. Freddy appearing becomes significantly more stressful because they have something to lose.

### 2. Make collecting scrap satisfying
Every pickup should feel rewarding.
- Distinct audio cues based on rarity.
- Floating +$25 when collecting something.
- A satisfying pickup animation.
- Different glow colors for valuable items.
- Rare collectible FNAF memorabilia.

You want players to get excited when they spot something glowing across the room.

### 3. Show players how much they're carrying
This is something I noticed in your screenshots. Your quota displays $0/$130 even when you're carrying four items.

I'd introduce something like:
> QUOTA — $0 / $130
> 🟡 Carrying $85 in scrap
> ▰▰▰▰▰▰▰▱▱▱
> Return to the van to secure it!

Have a translucent yellow portion of the quota bar represent unsecured scrap.

That creates a constant decision between returning safely and risking another room.

*(Source, not Brady's text: this point comes from Brady's screenshots, where the quota reads $0/$130 while carrying four items.)*

### 4. Make depositing extremely satisfying
Think about how satisfying it is to sell everything in Lethal Company.

When players deposit, I'd have:
- A mechanical crushing or processing sound.
- The dollar amount counting upward rapidly.
- Physical scrap disappearing into the machine.
- Quota progress filling with a satisfying animation.
- A distinct celebration when quota is reached.
- Teammates seeing who deposited how much.

Make the deposit something players look forward to.

### 5. Create greed
This is probably the most important long-term change.

Players should regularly find themselves saying:
> "Bro, we already have quota, let's leave."
> "WAIT, there's a golden cupcake in the kitchen."

Give players meaningful incentives to exceed quota. Rare loot, bonus credits, cosmetics, end-of-night awards, or a multiplier for exceeding quota could accomplish that.

The tension between greed and survival is where a lot of the emergent comedy comes from in games like Lethal Company and R.E.P.O.
