"""Sounds of 0.84: the checkpoint's far flute, langurs that flee, calls from deep in the forest, a stone that is heaved. ElevenLabs Sound Effects v3, paid plan. python3 art/studio/sounds_084.py"""
from chapters_audio import *


def part(n, a, b, f=.02, g=.12): x = load(f"../sfx/w84_{n}"); x = x[int(a * SR):int(b * SR)]; return ends(x, f, min(g, (b - a) * .4))
def put(n, x, want, peak=.6): save_(n, limit(x * 10 ** ((want - lufs(np.concatenate([x, np.zeros((SR, 2))]))) / 20), peak))
def save_(n, x):
    with tempfile.NamedTemporaryFile(suffix=".wav") as w: wavfile.write(w.name, SR, x.astype(np.float32)); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "5", f"{OUT}/{n}.ogg"], check=True)
    print(f"{n:14s} {len(x) / SR:5.2f} s")
def after(a, b, at): n = max(len(a), int(at * SR) + len(b)); y = np.zeros((n, 2)); y[:len(a)] += a; y[int(at * SR):int(at * SR) + len(b)] += b; return y


put("checkpoint", part("check", .22, 3.0, .05, .9), -25)
put("langur_flee_0", after(part("flee_0", .85, 2.15), part("flee_1", 3.9, 5.2), .9), -22); put("langur_flee_1", after(part("flee_3", .9, 2.0), part("flee_3", 5.5, 6.7), .8), -22); put("langur_flee_2", after(part("flee_2", .35, 1.4), part("flee_2", 4.7, 5.8), .8), -23)
put("farbark_0", far(part("day_2", .2, 2.9)), -27); put("farbark_1", far(part("day_3", .45, 1.95)), -27)
put("farhonk_0", far(part("day_0", 3.45, 4.2)), -27); put("farhonk_1", far(part("day_0", 9.2, 9.9)), -27)
put("farwhoop_0", far(part("day_1", 4.1, 8.6)), -27); put("farwhoop_1", far(part("day_3", 12.25, 14.2)), -27)
put("farhowl_0", far(part("night_0", 4.4, 8.1)), -28); put("farhowl_1", far(part("night_2", 1.25, 5.6)), -28)
put("heave_0", part("heave_0", .2, 1.8), -21); put("heave_1", part("heave_1", .25, 1.95), -21); put("heave_2", part("heave_1", 11.0, 12.7), -21); put("heave_3", part("heave_3", 13.4, 14.95), -21)
