"""The songs. Recordings made with ElevenLabs (art/music, chosen by the lead) become what the game plays: loops without a seam, and
one track for each scene that plays by itself. All are quiet on purpose, with their rumble held back, so that a voice stands clear of them.
    python3 songs.py"""
import os, re, subprocess, tempfile
import numpy as np
from scipy.io import wavfile

HERE = os.path.dirname(os.path.abspath(__file__)); OUT = f"{HERE}/../../game/assets/sound"; SR = 44100
QUIET = -20.0                            # LUFS


def ff(*a): return subprocess.run(["ffmpeg", "-hide_banner", *a], capture_output=True, text=True)


def load(name):
    """Without the silence at its ends; the lowest octaves stepped back, or phones and voices drown in them."""
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        ff("-y", "-i", f"{HERE}/../music/{name}.mp3", "-ac", "2", "-ar", str(SR), "-af", "highpass=f=42,bass=g=-5:f=130:w=0.8", w.name); x = wavfile.read(w.name)[1].astype(float) / 32768
    loud = np.where(abs(x).max(1) > 0.006)[0]; return x[loud[0]:loud[-1]]


def loop(x, seconds):
    """The end melts into the beginning."""
    n = int(seconds * SR); u = np.linspace(0, np.pi / 2, n)[:, None]
    return np.concatenate([x[-n:] * np.cos(u) + x[:n] * np.sin(u), x[n:-n]])


def lay(length, *parts):
    """parts: (song, from second, at second, seconds, gain, fade in, fade out)."""
    y = np.zeros((int(length * SR), 2))
    for x, start, at, seconds, gain, rise, fall in parts:
        s = x[int(start * SR):int((start + seconds) * SR)].copy() * gain; a, b = int(rise * SR), int(fall * SR)
        s[:a] *= np.sin(np.linspace(0, np.pi / 2, a))[:, None]; s[-b:] *= np.cos(np.linspace(0, np.pi / 2, b))[:, None]
        i = int(at * SR); s = s[:len(y) - i]; y[i:i + len(s)] += s
    return y


def save(name, y, level=QUIET):
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        def write(z): wavfile.write(w.name, SR, (np.clip(z, -1, 1) * 32767).astype(np.int16))
        y = y / abs(y).max() * .7; write(y); told = ff("-i", w.name, "-af", "ebur128", "-f", "null", "-").stderr; now = float(re.findall(r"I:\s+(-?[\d.]+) LUFS", told)[-1])
        y = y * 10 ** ((level - now) / 20); y = np.where(abs(y) > .5, np.sign(y) * (.5 + .3 * np.tanh((abs(y) - .5) / .3)), y); write(y)
        ff("-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "5", f"{OUT}/{name}.ogg"); print(name, "%.1f s" % (len(y) / SR), "was %.1f, now %.1f LUFS" % (now, level), "peak %.2f" % abs(y).max())


if __name__ == "__main__":          # music_084.py uses what stands above, and must not write these anew
    theme, dance, flood, spirits = (load(n) for n in ("theme", "dance", "flood", "spirits")); even = lambda x: x / np.sqrt((x ** 2).mean()) * .1
    theme, dance, flood, spirits = map(even, (theme, dance, flood, spirits)); T, D, N = (len(x) / SR for x in (theme, dance, spirits)); print("lengths", T, D, len(flood) / SR, N)
    save("theme", loop(theme, 4.0)); save("spirit", loop(spirits, 5.0)); save("dance", loop(dance, 3.0)); save("ride", loop(flood, 2.5))
    hum = load("hum"); hum = np.concatenate([even(hum)[:int(13.4 * SR)], np.zeros((SR // 2, 2))]); f_ = int(.5 * SR); hum[-f_ - SR // 2:-SR // 2] *= np.linspace(1, 0, f_)[:, None]; save("hum", hum, -21)          # the old woman, alone
    # The scenes. Where she hums (game/src/opening.gd, story.gd) there is no other music.
    # the opening: a wall; she hums; the village dances through its good days; at 58 s everything stops; then one voice, and the way to the girl
    # since 0.84 the opening, the village remembered and the chase are made by music_084.py: run that after this
    save("prologue", lay(126.0, (spirits, 0, 0, 13, .8, 1.5, 4), (dance, 0, 21.5, 37.2, .8, 4, .7), (theme, 0, 62.6, 62, 1.0, 1.0, 5)), -21)
    save("story_2", lay(47.0, (spirits, 0, 0, 28.5, 1.0, 1.0, 5)), -22)
    save("story_3", lay(67.0, (theme, 0, 0, 40, .8, 1.0, 8), (spirits, 0, 33, 34, .9, 6, 4)), -22)
    save("story_4", lay(55.0, (spirits, 0, 0, 23, .8, 1.0, 5), (theme, 0, 38.5, 16.5, .8, 3, 4)), -22)
    save("story_5", lay(23.0, (spirits, 12, 0, 23, 1.0, 1.0, 5)), -24)
    save("story_6", lay(28.0, (theme, 0, 0, 28, 1.0, 1.0, 6)), -23)
    save("story_7", lay(36.0, (theme, 22, 0, 33, 1.0, 2.0, 4)), -20)
    # The Lamp Road and The Ridge of Winds: before, and at their ends
    save("story_l", lay(38.0, (theme, 9, 0, 38, 1.0, 1.5, 6)), -23)
    save("story_l_end", lay(30.0, (theme, 30, 0, 30, 1.0, 2.0, 6)), -22)
    save("story_r", lay(34.0, (spirits, 6, 0, 20, .8, 1.0, 5), (theme, 4, 13, 21, .9, 4, 5)), -23)
    save("story_r_end", lay(30.0, (theme, 18, 0, 30, 1.0, 1.5, 6)), -21)
    # 0.32: music only where it is needed. The two duels and the flights had loops of our own out of sine waves (sound.py still makes them); now real drums of the same family.
    chase, battle, wall = (even(load(n)) for n in ("chase", "battle", "wall")); battle = battle[:int(39.6 * SR)]               # before its last blow rings out
    save("chase", loop(chase, 1.8), -18); save("battle", loop(battle, 1.9), -19)
    save("returns", lay(15.2, (theme, 51, 0, 15.2, 1.0, 1.6, 5)), -21)                                                       # what comes back: the light in the bamboo, the water on its stairs
    save("wall", lay(23.6, (wall, 0, 0, 8.3, 1.0, .3, 1.0), (wall, 15.6, 8.3, 15.2, .9, .3, 4)), -23)                      # the painted wall remembers: the old woman hums, then a girl with her
    save("story_w", lay(44.0, (spirits, 0, 0, 25, .9, 1.0, 6), (theme, 9, 19.5, 24.5, .8, 5, 6)), -22)                      # The Stepped Well: the dry year, and one jar
    save("whole", lay(T, (theme, 0, 0, T, 1.0, .3, 1.2)), -18)                                                          # the title song from its first note to its last, once: she rests under the tree
