# The full mix (0.29), kept in case it is wanted again

Version 0.30 replaced it with the *spare* mix: one air for a place, one voice at a time, rests. The lead approved that on 29 Dec 2026 ("the mix is clean now"). This page says how the older, fuller one was made and how to bring it back. All its sounds are still in the game's folder; nothing was deleted.

## What it was

Every place stacked three kinds of sound:

1. **The old forest**, made by our own code (`art/studio/sound.py`). Asking for the bed `forest` or `lonely` brings up to seven layers at once: mist, forest, lonely, morning birds, insects, leaves, dark. How much of each depends on how much colour has come back (`Sound._wish`).
2. **The new air** (ElevenLabs, `air_*`) laid *on top* of it.
3. **Single sounds**: details of the place, animals, tings and far-off sounds, a ting on every flower, an answering ting on every light. Each had its own clock; nothing waited for anything else.

Measured in Chapter 1 on one fixed walk: 4 to 8 layers at once, the wood at -25 dB while she stands, her steps only 4 dB above it.

## The numbers (Chapter 1, `_set_the_place`)

| Stretch (x) | Beds | Room | Details: how often, how loud |
|---|---|---|---|
| -2000 to 7500 | forest 0.75, air_dawn 0.80 | none | song every 6 to 15 s at 0.34 (twice as likely as) twig every 7 to 17 s at 0.30 |
| 7500 to 15500 | lonely 0.55, air_pale 0.70 | none | twig, as above |
| 15450 to 18000 | deep 0.42, air_cave 0.90 | 0.34, size 0.78 | drip every 2.4 to 7 s at 0.55 |
| 17950 to 19350 | air_chasm 0.75, lonely 0.20 | 0.14, size 0.95 | none |
| 19350 on | air_pale 0.50, lonely 0.25 | none | none |

Also: steps at full loudness (the spare mix takes 0.55 of it); basket creak on any landing harder than 0.25 (now 0.6); animals at most every 9 s (now 26 s, and never within 7 s of another voice); the chase bed at 0.95 (now 0.55); the Fade's two voices at 1.0 (now 0.8 and 0.45); after the Fade is held back the forest returned within 6 s (now 9 s of nothing first).

In the opening: forest 0.5 and lonely 0.35 under the music (now air_dawn 0.36 and air_pale 0.32).

All other levels before 0.31 used only the first kind: `Sound.bed(&"forest", 0.55)` or so in their `_beds`, with `river`, `rapids`, `falls`, `deep`, `storm` as beds that filled the whole picture.

## How to bring it back

**In one level:** set `place.spare = false` in its `_set_the_place` and add `&"forest"` (or `&"lonely"`, `&"deep"`) to the `beds` of its zones, with the numbers above. `spare = false` alone already brings back the free-running single sounds, the tings on flowers and lights, and the louder steps, and stops the rests.

**Everything as it was, to listen to it:** the last commit with the full mix is `490a4d7` (0.29).

```bash
git worktree add ../mahua-full-mix 490a4d7
```

Open that folder in Godot beside the current one. The other levels' old beds are in `509b0b7` (0.30).

**A middle way**, if the spare mix ever feels too empty: keep `spare = true` and add only `&"forest": 0.25`. That brings the living birds and leaves back under the new air without the tings.
