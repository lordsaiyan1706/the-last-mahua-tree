"""What the lead asked for on 1 Jan 2027 (0.84): a warm village, a chase that grows, a sound for what was lost and is found. Made with ElevenLabs on the paid plan, all three with
score_wood as their reference, so the falling call of the Mahua (A F D) goes through them too. Inspired by village music of central India; it is not, and is not called, Gondi music.
Prompts and ids: art/sfx/prompts.json. The pieces they replace are still in art/music (dance, theme, chase).     python3 art/studio/music_084.py [name ...]"""
import sys
import songs as S                                        # its helpers; it also writes what it always wrote, so this runs after it
import numpy as np, scipy.signal as sg
from songs import lay, loop, load, save, SR

even = lambda x: x / np.sqrt((x ** 2).mean()) * .1
def soft(x, hz): return sg.sosfiltfilt(sg.butter(1, hz, "low", fs=SR, output="sos"), x, 0)


def echo(x, parts=((.23, .30), (.41, .22), (.67, .15), (1.05, .09))):
    y = np.concatenate([x, np.zeros((int(1.6 * SR), 2))]); z = y.copy()
    for d, g in parts: i = int(d * SR); z[i:] += y[:-i, ::-1] * g
    return z[:len(x)]


village, elegy, chase, rune = (even(load(n)) for n in ("village", "score_tree", "chase_b", "rune"))
# the opening: a wall is painted, the village is at home in itself; she hums (alone, as before); its good days; at 58 s all of it stops. Then the same tune once more, as an elegy
# not used since 0.86: the lead likes the old song better (music_086.py)
# save("prologue", lay(126.0, (village, 0, 0, 13, .62, 1.2, 4), (village, 30, 21.5, 37.2, .95, 2.5, .7), (elegy, 0, 62.6, 62, 1.0, 1.0, 5)), -20.5)
# the village remembered, in the painted walls and the past of Chapter 5 and the well: the same song from far away
# b = 60 / 84 * 4; save("dance", loop(echo(soft(village[int(28 * SR):int((28 + 16 * b + 3) * SR)], 2100)), 3.0), -20)
# the chase: it grows for a minute and a half, and begins again on the beat
bar = 60 / 139.0 * 4; n = int(((len(chase) / SR - 1.0) // bar) * bar * SR); save("chase", loop(chase[:n], bar), -17.5)
save("rune", lay(27.0, (rune, 2, 0, 27, 1.0, .4, 9)), -20)
