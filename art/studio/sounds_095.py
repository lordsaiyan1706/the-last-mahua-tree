"""Sounds of 0.95, the tower in Chapter 5: the music when the whole place is alive again below her, and the rope of the hoist. ElevenLabs Music v2.5 and Sound Effects v3, paid plan;
prompts: art/sfx/prompts.json. Not a recording of Gondi music, and nowhere called so. Chosen by measuring, not by ear.      python3 art/studio/sounds_095.py"""
from chapters_audio import *
x = high(load("w95_then_0"), 60); x = ends(x[:int(37.6 * SR)], .05, 2.0); save("tower_then", limit(x * 10 ** ((-18 - lufs(x)) / 20), .7))
x = sg.sosfilt(sg.butter(2, 3000, "low", fs=SR, output="sos"), high(load("w95_hoist_1")[int(.5 * SR):int(7.6 * SR)], 90), 0); x = loop(x, .5); save("hoist_rope", limit(x * 10 ** ((-24 - lufs(x)) / 20), .5))
