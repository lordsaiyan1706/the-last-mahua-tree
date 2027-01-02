"""Sounds of 0.93, the gorge in The Lamp Road: the lamp falls, knock by knock, and its lid falls shut; the great root carries her up. ElevenLabs Sound Effects v3 and Music v2.5, paid plan;
prompts: art/sfx/prompts.json. Not a recording of Gondi music, and nowhere called so. Chosen by measuring, not by ear.      python3 art/studio/sounds_093.py"""
from chapters_audio import *
slower = lambda x, by: np.stack([np.interp(np.linspace(0, len(x) - 1, int(len(x) * by)), np.arange(len(x)), x[:, c]) for c in (0, 1)], 1)
x = sg.sosfilt(sg.butter(2, 4200, "low", fs=SR, output="sos"), slower(load("w93_falls_0")[:int(6.2 * SR)], 1.15), 0); x = ends(x, .02, 1.2); save("lamp_falls", limit(x * 10 ** ((-22 - lufs(x)) / 20), .55))
x = high(load("w93_rise_0"), 45); x = x - .5 * sg.sosfilt(sg.butter(2, 130, "low", fs=SR, output="sos"), x, 0); x = ends(x[:int(45 * SR)], .1, 2.5); save("gorge_rise", limit(x * 10 ** ((-18 - lufs(x)) / 20), .7))
