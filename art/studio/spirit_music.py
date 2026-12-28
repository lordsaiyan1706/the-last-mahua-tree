# No longer used in the game since 28 Dec 2026 (songs.py). Running it would overwrite the songs in game/assets/sound.
"""
"Company": what is heard while a being of light is near. Asked for by the lead, 28 Dec 2026: slow, and in play only then.
Sixteen slow bars, made to go round without a seam. Written for this game, in the notes of the title song (D F G A C and now and then E or B): held air, single guitar notes left to ring,
two far voices humming, small bells. No real melody, words or sacred music is used or imitated.
    python3 art/studio/spirit_music.py       writes game/assets/sound/spirit.ogg
"""
from theme import *

BAR = 4.2; BARS = 16; S = BAR * BARS
C2, F2, B4 = C3 - 12, F3 - 12, 14
CHORDS = ((D2, (A2, D3, F3)), (D2, (A2, D3, A3)), (F2, (C3, F3, A3)), (C2, (G2, C3, E3)), (D2, (A2, D3, F3)), (G2, (D3, G3, B3)), (F2, (C3, F3, A3)), (A2 - 12, (E3, A3, C4)))
# bar, beat of four, pitch, strength
TUNE = ((0, 1, A4, .50), (0, 3, G4, .38), (1, 0, F4, .44), (1, 2, D4, .40), (2, 1, C5, .50), (2, 3, A4, .40), (3, 0, G4, .44), (3, 2.5, E4, .34), (4, 1, F4, .44), (4, 2, A4, .44), (5, 0, D5, .54), (5, 2, B4, .38), (6, 1, C5, .46), (6, 3, A4, .38), (7, 0, G4, .40), (7, 2, A4, .36))
HUM = (((D4, 0, 3.6), (F4, 4.2, 3.6)), ((A4, 0, 3.8), (G4, 4.2, 3.4)), ((F4, 0, 3.8), (G4, 4.2, 3.6)), ((A4, 0, 3.6), (E4, 4.2, 3.6)))


def swell(notes, s, k, seed):
    """Held air: each note a few slightly different tones that come up and go down again."""
    t = np.arange(int(s * SR)) / SR; e = np.sin(np.pi * t / s) ** 1.3; r = np.random.default_rng(seed); out = np.zeros((len(t), 2))
    for i, n in enumerate(notes):
        for c in (0, 1):
            for d in (-.05, .04): f = 220 * 2 ** ((n + d + r.normal(0, .01)) / 12); out[:, c] += sum(a * np.sin(2 * np.pi * f * h * t + r.uniform(0, 6)) for h, a in ((1, 1), (2, .34), (3, .10), (4, .03))) * e * (.8 + .2 * np.sin(2 * np.pi * .19 * t + i + c)) * k
    return out


def bell(n, s=4.0): t = np.arange(int(s * SR)) / SR; f = 220 * 2 ** (n / 12); return sum(a * np.sin(2 * np.pi * f * h * t) * np.exp(-t * d) for h, a, d in ((1, 1, 1.5), (2.002, .30, 2.6), (3.01, .10, 5))) * np.minimum(1, t / .012)


def company():
    near = np.zeros((int((S + 12) * SR), 2)); far = np.zeros_like(near)
    def on(buf, x, at): i = int(at * SR); e = min(len(buf), i + len(x)); buf[i:e] += (x if x.ndim == 2 else x[:, None])[:e - i]
    for b in range(BARS):
        bass, up = CHORDS[b % 8]; at = b * BAR; on(far, swell((bass + 12,) + up, BAR * 1.9, .022, b), at)
        place(near, pluck2(bass, .42, 4.0, 0, b), at + .06, -.15)
        for i, n in enumerate(up): place(near, pluck2(n, .30 - .03 * i + float(g.normal(0, .015)), 3.4, 0, b + i, i == 2), at + BAR * (i + 1) / 4 + float(g.normal(0, .02)), .10 + .08 * i)
    for r in (0, 1):
        for b, q, n, v in TUNE:
            if r == 0 or b % 2 == 0: place(near, pluck2(n, v, 4.0, -1.0 if q == 0 else 0, b), (r * 8 + b + q / 4) * BAR + float(g.normal(0, .02)), .05)
    for i, line in enumerate(HUM): v = voices(list(line), True, 3, 60 + i, .8); on(far, v, (8 + i * 2) * BAR); v = voices([(n - 12, a, s) for n, a, s in line], False, 3, 80 + i, .6); on(far, v, (8 + i * 2) * BAR + .12)
    for b, q, n in ((1, 3, 29), (3, 3.5, 24), (5, 3, 32), (7, 3, 27), (9, 1, 24), (11, 3, 29), (13, 2, 27), (15, 2, 24)): place(far, bell(n) * .045, (b + q / 4) * BAR, .3 * (-1) ** b)
    x = room(near, 2.6, .30, 3); y = room(far, 4.2, .9, 5); n = max(len(x), len(y)); out = np.zeros((n, 2)); out[:len(x)] += x
    k = np.sqrt((near ** 2).mean()) / np.sqrt((y ** 2).mean()); out[:len(y)] += y * k * .75; return ring(out, S)


if __name__ == "__main__":
    x = company(); x = np.tanh(x / np.sqrt((x ** 2).mean()) * .15); x *= min(.80 / np.abs(x).max(), .12 / np.sqrt((x ** 2).mean()))
    with tempfile.NamedTemporaryFile(suffix=".wav") as w: wavfile.write(w.name, SR, (x * 32767).astype(np.int16)); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "5", f"{OUT}/spirit.ogg"], check=True)
    print(f"spirit {len(x) / SR:.1f} s, peak {np.abs(x).max():.2f}, seam {np.abs(x[0] - x[-1]).max():.4f} (usual step {np.abs(np.diff(x, axis=0)).mean():.4f})")
