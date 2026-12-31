"""A checkpoint wakes (0.62): four wooden notes that rise, D E G A, the last one with the deep log drum under it, and petals that open.
Notes of the key the music is in. Nothing else in the game plays a rising phrase, so it means one thing. No bell, no metal.
ElevenLabs Sound Effects v3, paid plan; prompts: art/sfx/prompts.json. Chosen by measuring, not by ear.    python3 art/studio/checkpoint_sound.py"""
from hands import *

if __name__ == "__main__":
    x = high(load("checkpoint_notes"), 120); x = slower(x, 2 ** (-1.2 / 12)); a = int(.60 * SR); x = ends(x[a:], .01, .4); x = low(x / abs(x).max(), 4200, 1)
    y = np.zeros((int(2.5 * SR), 2)); y = put(y, x, .02, .85)
    p = high(load("checkpoint_petals"), 500); p = ends(low(p, 5000, 1), .15, .5); y = put(y, p / abs(p).max(), .30, .16)
    y = put(y, note("a", 146.8), .02 + (1.17 / 2 ** (-1.2 / 12) - .60), .40)
    save("checkpoint", level(round_(y), -22, .60))
