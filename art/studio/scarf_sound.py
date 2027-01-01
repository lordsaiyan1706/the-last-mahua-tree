"""The sound of her scarf in the air, made from nothing (0.82). Not a recording of cloth: what flying should feel like. python3 scarf_sound.py [folder]
Warm moving air, low and round, and inside it a breath of D and A, on which all the music of the game stands. No hiss, no snap, no bell.
    scarf_up     it opens: a soft swell with a little weight under it
    scarf_air    it carries her: a loop without a seam; every part of it goes round a whole number of times
    scarf_down   it falls shut: a short breath out"""
import os, sys, subprocess
import numpy as np
SR = 44100
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/assets/sound")
D = 146.83                                          # the D under middle C


def noise(n, seed): return np.fft.rfft(np.random.default_rng(seed).standard_normal(n))


def round_band(F, n, mid, wide, tilt=0.0):
    """Noise with a soft hill at mid Hz, wide in octaves. Nothing has an edge, so nothing whistles."""
    f = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1.0)
    return np.fft.irfft(F * np.exp(-.5 * (np.log2(f / mid) / wide) ** 2) * (f / mid) ** tilt, n)


def unit(a): return a / (np.sqrt((a ** 2).mean()) + 1e-12)


def breath(n, hz, seed, narrow):
    """A note as a bamboo flute has it before it speaks: air that only leans towards a pitch."""
    f = np.fft.rfftfreq(n, 1 / SR); return unit(np.fft.irfft(noise(n, seed) * (np.exp(-.5 * ((f - hz) / narrow) ** 2) + .25 * np.exp(-.5 * ((f - 2 * hz) / (narrow * 1.6)) ** 2)), n))


def save(name, a, peak):
    a = np.atleast_2d(a); a = a * peak / np.abs(a).max()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", str(len(a)), "-i", "-", "-c:a", "libvorbis", "-q:a", "6", f"{OUT}/{name}.ogg"], input=a.T.astype(np.float32).tobytes(), check=True)


def swept(n, seed, mids, at):
    """Air whose colour changes: several still ones, one melting into the next. at: 0..len(mids)-1 along the time."""
    F = noise(n, seed); layers = [unit(round_band(F, n, m, .62)) for m in mids]; out = np.zeros(n)
    for k, l in enumerate(layers): out += l * np.clip(1 - np.abs(at - k), 0, 1) ** .5
    return out


def up():
    n = int(1.5 * SR); t = np.arange(n) / SR; s = []
    rise = 1 - np.exp(-t / .050); env = rise ** 2 * (np.exp(-t / .26) + .16 * np.exp(-t / .7))
    for side in (0, 1):
        air = swept(n, 11 + side, (260, 480, 820, 560, 380), 2.2 * np.clip(t / .16, 0, 1) + 1.6 * np.clip((t - .16) / .7, 0, 1)) * env
        low = np.sin(2 * np.pi * np.cumsum(74 + 70 * np.exp(-t / .07)) / SR) * (1 - np.exp(-t / .012)) * np.exp(-t / .13)
        tone = (breath(n, 2 * D, 21 + side, 5) + .8 * breath(n, 3 * D, 31 + side, 6) + .35 * breath(n, 4 * D, 41 + side, 7)) * (1 - np.exp(-t / .12)) ** 2 * np.exp(-t / .42)
        s.append((.62 * air + .17 * swept(n, 15 + side, (1500, 2500, 1700), 2 * np.clip(t / .5, 0, 1)) * env + .85 * low + .27 * tone) * np.clip((n - 1 - np.arange(n)) / (.25 * SR), 0, 1))
    save("scarf_up", np.array(s), .62)


def air():
    n = 12 * SR; t = np.arange(n) / n * 2 * np.pi; s = []
    for side in (0, 1):
        p = .9 * side
        slow = .5 + .5 * np.sin(2 * t + p) * np.sin(3 * t + 1.1); body = swept(n, 51 + side, (300, 430, 620, 850), .35 + 2.2 * slow)
        # cloth: it does not flap, it lets the air by in soft waves, never twice at the same pace
        turn = 38 * t + 5.0 * np.sin(3 * t + p) + 3.2 * np.sin(5 * t + .4); wave = .5 + .5 * np.sin(turn); cloth = unit(round_band(noise(n, 61 + side), n, 1150, .55)) * wave ** 2.2 * (.45 + .55 * np.sin(4 * t + 2 * p) ** 2)
        under = unit(round_band(noise(n, 71 + side), n, 130, .5)) * (.7 + .3 * np.sin(5 * t + p))
        tone = breath(n, 2 * D, 81 + side, 2.6) * (.55 + .45 * np.sin(2 * t + .6)) + breath(n, 3 * D, 91 + side, 3.0) * (.5 + .5 * np.sin(3 * t + 2.2 + p)) + .45 * breath(n, 4 * D, 95 + side, 3.4) * (.5 + .5 * np.sin(5 * t + p))
        s.append(body * (.72 + .28 * slow) + .30 * cloth + .55 * under + .42 * tone + .20 * unit(round_band(noise(n, 121 + side), n, 2300, .6)) * (.35 + .65 * wave * slow))
    save("scarf_air", np.array(s), .42)


def down():
    n = int(.62 * SR); t = np.arange(n) / SR; s = []
    for side in (0, 1):
        env = (1 - np.exp(-t / .03)) ** 2 * np.exp(-t / .11); s.append((swept(n, 101 + side, (620, 430, 290), np.clip(t / .28, 0, 1) * 2) * env + .22 * breath(n, 2 * D, 111 + side, 7) * (1 - np.exp(-t / .05)) * np.exp(-t / .16)) * np.clip((n - 1 - np.arange(n)) / (.15 * SR), 0, 1))
    save("scarf_down", np.array(s), .34)


if __name__ == "__main__": up(); air(); down()
