# Voices plan for Story ("Missing")

> Brady, 20 Dec 2026: how do we do voice for Sam's inner monologue, Toby on the walkie and the animatronics? Options, Roblox rules and costs, and one recommendation. Checked 20 Dec 2026 against Roblox's docs (sources at the end). Open choice: Q39 in `OPEN-QUESTIONS.md`.

## s1 Who speaks, and how much
| Speaker | Where | Act 1 lines (estimate) | What the voice must do |
|---|---|---|---|
| **Sam** (the player's inner voice) | monologue box | about 250 short lines | be "you" for every player, any avatar, any gender |
| **Toby, the real one** | walkie (hook, Ch5, C14) | about 15 written, **4 spoken** (s3) | break hearts; small, scared, brave; always ends with "over" |
| **The Understudy** (copying Toby, a calm man, Freddy) | walkie, Ch3 lure, Ch7 Toby's animatronic | about 40 written, **11 spoken** (s3) | sound almost right and slightly wrong; bright fake Toby in Ch7 |
| **Tapes** (Phone Guy-style trainer, H., Afton, the Fright's manager) | cassettes, van tape deck | about 12 tapes of 20 to 40 s | old, hissy, in-world tutorial voices |
| **Animatronics** | everywhere | sounds, not words (BB's "Hi" already exists in the live game) | servos, footsteps, jingles, roars |
| **Radio news** | van radio | about 10 short blurbs | a bored local announcer |

## s2 The options
| Option | How | Good | Bad | Cost |
|---|---|---|---|---|
| **A. Text with voice blips** | each character has a short "blip" sound per letter group (Undertale / Animal Crossing style); pitch and speed set the mood | free, instant, every language, never breaks immersion for kids who read | no real emotion; less scary | free (our own blips) |
| **B. Roblox Text-to-Speech** (`AudioTextToSpeech`, fully released by Roblox) | the game turns a line of text into speech at runtime; you pick a voice by `VoiceId` and set `Pitch` and `Speed`; it plugs into the new audio graph, so filters (walkie crackle, echo, distortion) can be wired on | free, no uploads, easy to change lines, filters hide the robotic edge | a small set of stock voices; flat emotion; a clearly synthetic sound | free (no price listed by Roblox; check the current voice list and any limits in Studio before building) |
| **C. AI voice generator** (an outside tool with a commercial licence) | generate lines, then upload them as audio | more emotion than TTS, fast to redo | you must own the rights; never clone a real person's voice (not the FNAF actors, not anyone without consent); every file needs uploading and passing moderation | the tool's subscription |
| **D. Recorded voice actors** | hire actors (casting sites or friends), record, upload | the best emotion; fans notice and share it | slowest; costs money; re-recording later is harder | varies by actor; get 2 or 3 quotes for a ~60-line script. Prefer an adult who does a child's voice for Toby (recording real children brings parental-consent and safety work) |

**Roblox audio rules that apply to C and D:** uploads (imports) are free within a monthly allowance: **2,000 audio files per 30 days for ID-verified accounts, 100 for unverified**; each file under 7 minutes and 20 MB, mp3, ogg, wav or flac, up to 48 kHz; every file must pass moderation, follow the Community Standards, and you must own the rights. Upload under the group that owns the game (Animatronic Co.) so the audio plays in its places.

## s3 Recommendation (updated 20 Dec 2026: Brady has no kid voice actor; keep voice to a minimum)
**Story is mostly text.** Sam, the tapes, the radio and the notes are all **text with soft blips** (option A). Only **15 lines are spoken out loud**, the ones where hearing a voice *is* the moment:
| # | Speaker | Line | Where |
|---|---|---|---|
| 1 | Toby (real) | "Sam? It's really dark in here. Over." | hook |
| 2 | Toby (real) | "The bear is singing to me... over." | hook |
| 3 | Understudy | "It's me." | hook |
| 4 | Understudy (as Toby) | "Sam... come find me." | hook |
| 5 | Understudy (calm man) | "I'm right here, kiddo." | Ch3 lure |
| 6 | Understudy (as Toby) | "Sam? Come back, Sam." | Ch3 lure |
| 7 | Toby (real) | "Sam? It went back to the balloon place. It's taking the old ones. Over." | Ch5 |
| 8 | Understudy (as Toby) | "Sam? It's me. The real me. I saw where it sleeps. Under the first Freddy's. Hurry." | C9 |
| 9 | Toby's animatronic | "Sam! You came to my show!" | C12 |
| 10 | Toby's animatronic | "Let's play hide and seek. You hide." | C12 |
| 11 to 13 | Toby's animatronic | "Found you!" / "You're not hiding very well." / "Sam, play with me." | Ch7 escape callouts |
| 14 | Understudy (as Toby) | "That was fun, Sam! See you at the next show!" | C14 |
| 15 | Toby (real) | "Sam... I'm still in here. Don't stop looking. Over." | C14 |
All 15 also show as subtitles. Sam stays unvoiced (he is "you" for every player).

**How to voice those 15 lines, in order of preference:**
1. **Launch default: Roblox text-to-speech** (option B), set up fully in code by a Claude: a higher pitch and slightly faster speed for Toby, a lower, slower voice for the calm man, all through the walkie filter (crackle, band-pass, a little distortion). Free, no uploads, no licence questions. The walkie hides most of the synthetic sound, and a voice-copying machine sounding a bit artificial fits the story.
2. **Last-minute upgrade: record the 15 lines yourself (or a friend) and make them sound younger** (s5). Best emotion for almost no money.
3. **AI voice services:** fine for adult voices (the calm man, Act 2's tapes) with a paid commercial licence, but **not a reliable route for Toby**: the biggest service, ElevenLabs, does not allow children's voices or adult voices made to sound child-like in its shared voice library and points to its prohibited-use policy. Any other service: read its prohibited-use policy and commercial licence before using a child-sounding voice, and never clone a real person's voice. (ElevenLabs' cheapest plan with a commercial licence, Starter, is listed at $6 a month, checked 20 Dec 2026.)

**What Claude can and cannot do:** Claude cannot record, generate or upload audio files itself. It can write and direct the line list (this table, with emotion notes), build the whole text-to-speech version in code (voices, pitch, speed, walkie and tape effects, subtitles), set up `VoiceService` so recorded files drop in line by line, and rename, sort and check the length of files Brady sends. Uploading to Roblox is done by the group owner (or with an Open Cloud key they create).

## s4 Build notes
- `VoiceService` (client): plays a line by id: looks up text, speaker, and either an uploaded audio id or a TTS fallback (`AudioTextToSpeech` with the speaker's VoiceId, Pitch, Speed), routes it through the speaker's effect chain (walkie: band-pass filter + distortion + crackle loop; tape: hiss + slight wobble) and shows the subtitle. Positional for walkie sources in the world (the walkie on a table in Ch3), flat for the dashboard walkie.
- **Line table** in a ModuleScript: `{id, speaker, text, audioId (optional), effect}`. The notebook's Walkie log reads the same table.
- Placeholder first, recordings later: a line with no `audioId` falls back to TTS automatically, so recordings drop in line by line.

## s5 Last-minute task: Toby's voice from your own recording (about 1 hour)
1. **Record** lines 1, 2, 7 and 15 (real Toby) and 4, 6, 8 to 14 (fake Toby) on a phone in a quiet room with a blanket over your head (kills echo). Speak softly, a little breathy, like a scared 9-year-old whispering into a walkie. Three takes each. Save as wav or high-quality m4a.
2. **Trim and clean** in **Audacity** (free): cut silence, Effect > Noise Reduction, normalise.
3. **Make it younger** with a voice changer that has **pitch and formant ("voice size") controls** (several free ones exist; check its licence allows use in a game): pitch up about 3 to 5 semitones and formant up a little. Pitch alone sounds like a chipmunk; raising the formant is what makes a voice sound smaller.
4. **Fake Toby lines:** send the same recordings through slightly more pitch and the walkie filter in-game; `VoiceService` adds the "wrong" ring tone, so you record once.
5. **Upload** under the group (Animatronic Co.) as audio: 2,000 free uploads per 30 days for an ID-verified account (100 if not), each under 7 minutes and 20 MB, mp3, ogg, wav or flac. Each file must pass Roblox moderation and you must own the rights (your own voice: you do).
6. Paste each audio id into the line table; the text-to-speech version switches off for that line by itself.

## Sources (checked 20 Dec 2026)
- [Roblox Creator Docs: Audio assets (import limits, formats, moderation)](https://create.roblox.com/docs/audio/assets)
- [Roblox Creator Docs: AudioTextToSpeech class](https://create.roblox.com/docs/reference/engine/classes/AudioTextToSpeech)
- [Roblox DevForum: Text-to-Speech API full release](https://devforum.roblox.com/t/build-more-immersive-experiences-text-to-speech-api-full-release/3986607)
- [Roblox Creator Docs: add text to speech tutorial](https://create.roblox.com/docs/tutorials/use-case-tutorials/audio/add-text-to-speech)
- [ElevenLabs help: children's or child-like voices in the Voice Library](https://elevenlabs.io/docs/help-center/product/voices/voice-library/can-childrens-or-child-like-voices-be-added-to-the-voice-library)
- [ElevenLabs pricing](https://elevenlabs.io/pricing)
