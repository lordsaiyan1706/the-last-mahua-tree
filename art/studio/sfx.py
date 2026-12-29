"""Sound effects made with ElevenLabs (text to sound v3, paid plan) for The Lamp Road and The Ridge of Winds: trimmed, levelled, loops closed.
Recordings: art/sfx.    python3 art/studio/sfx.py"""
import os, subprocess, tempfile
import numpy as np
from scipy.io import wavfile
import scipy.signal as sg
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = f"{HERE}/../../game/assets/sound"; SR = 44100


def load(n):
    with tempfile.NamedTemporaryFile(suffix=".wav") as w: subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{HERE}/../sfx/{n}.mp3", "-ac", "2", "-ar", str(SR), "-c:a", "pcm_f32le", w.name], check=True); return wavfile.read(w.name)[1].astype(np.float32)


def save(n, x):
    with tempfile.NamedTemporaryFile(suffix=".wav") as w: wavfile.write(w.name, SR, x.astype(np.float32)); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "5", f"{OUT}/{n}.ogg"], check=True)
    print(f"{n:14s} {len(x) / SR:5.2f} s  peak {20 * np.log10(abs(x).max() + 1e-9):5.1f}  rms {20 * np.log10(np.sqrt((x ** 2).mean()) + 1e-9):5.1f}")


def trim(x, floor=.012, tail=.06):
    e = abs(x).max(1); k = np.where(e > floor * e.max())[0]; x = x[max(0, k[0] - 200):k[-1] + int(tail * SR)]; f = int(.03 * SR); x[-f:] *= np.linspace(1, 0, f)[:, None]; x[:120] *= np.linspace(0, 1, 120)[:, None]; return x


def loop(x, fade=1.6):
    f = int(fade * SR); x = x[int(.2 * SR):-int(.2 * SR)]; t = np.linspace(0, np.pi / 2, f)[:, None]; y = x[f:].copy(); y[-f:] = y[-f:] * np.cos(t) + x[:f] * np.sin(t); return y


def limit(x, peak): return np.tanh(x / peak * 1.1) * peak / np.tanh(1.1) if abs(x).max() > peak else x


if __name__ == "__main__":
    for n, rms, peak in (("root_up_0", -23, .7), ("root_up_1", -23, .7), ("root_down", -28, .5), ("lid_open", -25, .6), ("lid_close", -25, .6), ("post_light", -22, .7), ("briar", -25, .6), ("gust", -24, .6), ("screen", -22, .8), ("canes_bow", -21, .8)):
        x = trim(load(n)); save(n, limit(x * 10 ** (rms / 20) / np.sqrt((x ** 2).mean()), peak))
    for n, rms in (("ridge_wind", -27), ("canes_sing", -24)): x = loop(load(n)); save(n, limit(x * 10 ** (rms / 20) / np.sqrt((x ** 2).mean()), .7))
    for n in ("steps_grass", "steps_wood"):                                      # one recording of many steps: cut where each one starts
        x = load(n); e = sg.sosfiltfilt(sg.butter(2, 18, fs=SR, output="sos"), abs(x).mean(1)); p, _ = sg.find_peaks(e, height=e.max() * .16, distance=int(.32 * SR)); p = sorted(p, key=lambda i: -e[i])[:5]
        for k, i in enumerate(sorted(p)): s = x[max(0, i - int(.05 * SR)):i + int(.24 * SR)].copy(); s[-2600:] *= np.linspace(1, 0, 2600)[:, None]; s[:200] *= np.linspace(0, 1, 200)[:, None]; save(f"{n[6:]}_{k}", s * .32 / abs(s).max())
