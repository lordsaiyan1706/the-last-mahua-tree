"""
Synthesizes PLACEHOLDER sound effects and ambience loops into Assets/Audio (16-bit mono WAV,
22.05 kHz) using numpy only. Everything is generated from noise and simple tones: no
recordings, no melodies taken from anywhere, and nothing intended to resemble community or
sacred music (GAME_DESIGN_DOCUMENT §9). Replace with recorded/composed audio later.

Usage:  python3 Tools/AudioGen/generate_audio.py      (from the repo root; needs numpy)
"""
import os
import wave

import numpy as np

SR = 22050
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "Assets", "Audio")
rng = np.random.default_rng(1706)


# ---------------------------------------------------------------- building blocks

def t_axis(seconds):
    return np.arange(int(SR * seconds)) / SR


def noise(seconds):
    return rng.standard_normal(int(SR * seconds))


def band(x, lo, hi, tilt=0.0):
    """FFT band-pass (circular, so loops stay seamless). tilt < 0 darkens toward highs."""
    spec = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    mask = ((f >= lo) & (f <= hi)).astype(float)
    # soft edges
    mask = np.convolve(mask, np.hanning(31) / np.hanning(31).sum(), mode="same")
    if tilt:
        mask *= np.power(np.maximum(f, 20) / 1000.0, tilt)
    return np.fft.irfft(spec * mask, n=len(x))


def env(n, attack, decay, curve=4.0):
    """Attack (s) then exponential-ish decay over the rest; n samples."""
    a = max(1, int(SR * attack))
    e = np.ones(n)
    e[:a] = np.linspace(0, 1, a)
    rest = n - a
    if rest > 0:
        e[a:] = np.exp(-np.linspace(0, curve, rest) * (1.0 / max(decay, 1e-3)) * (rest / SR))
    return e


def tone(freq, seconds, partials=((1, 1.0),), attack=0.005, decay=0.4, vibrato=0.0):
    t = t_axis(seconds)
    out = np.zeros_like(t)
    for mult, amp in partials:
        phase = 2 * np.pi * freq * mult * t
        if vibrato:
            phase += vibrato * np.sin(2 * np.pi * 5 * t)
        out += amp * np.sin(phase)
    return out * env(len(t), attack, decay)


def bell(freq, seconds=1.2, decay=0.35):
    # slightly inharmonic partials give a soft wooden/metal bell quality
    return tone(freq, seconds, ((1, 1.0), (2.01, 0.35), (2.76, 0.18), (5.4, 0.06)), attack=0.004, decay=decay)


def place(dst, src, at_seconds, gain=1.0):
    i = int(at_seconds * SR)
    j = min(len(dst), i + len(src))
    if i < len(dst):
        dst[i:j] += src[: j - i] * gain


def normalize(x, peak=0.8):
    m = np.max(np.abs(x))
    return x if m < 1e-9 else x / m * peak


def fade(x, fin=0.005, fout=0.02):
    n = len(x)
    a, b = int(fin * SR), int(fout * SR)
    if a:
        x[:a] *= np.linspace(0, 1, a)
    if b:
        x[-b:] *= np.linspace(1, 0, b)
    return x


def save(name, x, peak=0.8, fades=True):
    os.makedirs(os.path.dirname(os.path.join(OUT, name)), exist_ok=True)
    x = normalize(x, peak)
    if fades:
        x = fade(x)
    data = (np.clip(x, -1, 1) * 32767).astype("<i2")
    path = os.path.join(OUT, name)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print("  ", os.path.relpath(path, ROOT), f"{len(x) / SR:.2f}s")


# ---------------------------------------------------------------- loops

def forest_ambience(seconds=24.0):
    n = int(SR * seconds)
    t = np.arange(n) / SR
    # leaves/wind: dark noise with slow swells (integer cycles per loop so it wraps)
    wind = band(noise(seconds), 80, 2200, tilt=-0.9)
    swell = 0.55 + 0.25 * np.sin(2 * np.pi * 2 * t / seconds) + 0.2 * np.sin(2 * np.pi * 5 * t / seconds + 1)
    x = wind * swell
    x = normalize(x, 0.35)
    # insects: faint high band, pulsing
    ins = band(noise(seconds), 4200, 6000) * (0.5 + 0.5 * np.sin(2 * np.pi * 37 * t / seconds) ** 2)
    x += normalize(ins, 0.05)
    # sparse generic bird calls: short frequency sweeps (not any particular species)
    for k in range(9):
        at = rng.uniform(0.5, seconds - 1.5)
        f0 = rng.uniform(2300, 3600)
        for c in range(rng.integers(2, 5)):
            dur = rng.uniform(0.06, 0.14)
            tt = t_axis(dur)
            sweep = f0 * (1 + rng.uniform(-0.25, 0.3) * tt / dur)
            chirp = np.sin(2 * np.pi * np.cumsum(sweep) / SR) * np.hanning(len(tt))
            place(x, chirp, at + c * rng.uniform(0.12, 0.2), rng.uniform(0.05, 0.12))
    return x


def stream_loop(seconds=8.0):
    n = int(SR * seconds)
    x = band(noise(seconds), 300, 5000, tilt=-0.4) * 0.6
    # bubbles: short rising sine blips
    for k in range(70):
        at = rng.uniform(0, seconds - 0.1)
        dur = rng.uniform(0.02, 0.06)
        tt = t_axis(dur)
        f = rng.uniform(500, 1400) * (1 + 1.5 * tt / dur)
        place(x, np.sin(2 * np.pi * np.cumsum(f) / SR) * np.hanning(len(tt)), at, rng.uniform(0.2, 0.5))
    return x[:n]


# ---------------------------------------------------------------- one-shots

def footstep(variant):
    dur = 0.12
    x = band(noise(dur), 60, 1800 + variant * 300, tilt=-0.7) * env(int(SR * dur), 0.003, 0.05, 6)
    crunch = band(noise(dur), 2000, 6000) * env(int(SR * dur), 0.001, 0.02, 8) * 0.25
    return x + crunch


def jump():
    dur = 0.22
    t = t_axis(dur)
    x = band(noise(dur), 300, 3000) * np.sin(np.pi * t / dur) ** 2
    return x


def land():
    dur = 0.25
    thud = tone(70, dur, ((1, 1.0), (1.5, 0.3)), attack=0.002, decay=0.05)
    dust = band(noise(dur), 100, 2500, tilt=-0.5) * env(int(SR * dur), 0.002, 0.06, 6)
    return thud * 0.8 + dust


def splash():
    dur = 0.6
    x = band(noise(dur), 400, 7000, tilt=-0.3) * env(int(SR * dur), 0.005, 0.18, 5)
    for k in range(12):
        tt = t_axis(0.05)
        f = rng.uniform(600, 1600) * (1 + tt / 0.05)
        place(x, np.sin(2 * np.pi * np.cumsum(f) / SR) * np.hanning(len(tt)) * 0.4, rng.uniform(0.05, 0.4))
    return x


def collect_flower():
    # gentle two-note rise (a fifth), soft bells
    x = np.zeros(int(SR * 1.2))
    place(x, bell(784, 1.1, 0.4), 0.0)
    place(x, bell(1175, 1.0, 0.35), 0.07, 0.8)
    return x


def collect_feather():
    x = np.zeros(int(SR * 1.4))
    for i, f in enumerate((1319, 1568, 1976)):
        place(x, bell(f, 1.0, 0.3), i * 0.06, 0.7 - i * 0.15)
    air = band(noise(1.4), 3000, 8000) * env(int(SR * 1.4), 0.05, 0.25, 4) * 0.08
    return x + air


def checkpoint():
    dur = 2.2
    x = np.zeros(int(SR * dur))
    for i, f in enumerate((392, 494, 587, 784)):
        place(x, tone(f, dur - i * 0.08, ((1, 1), (2, 0.25), (3, 0.08)), attack=0.25, decay=0.9), i * 0.08, 0.6)
    return x


def lever():
    x = np.zeros(int(SR * 0.6))
    creak_t = t_axis(0.25)
    creak = np.sin(2 * np.pi * np.cumsum(180 + 60 * np.sin(2 * np.pi * 9 * creak_t)) / SR)
    creak *= band(noise(0.25), 200, 3000) * 0.3 + 0.7
    place(x, creak * np.hanning(len(creak_t)) * 0.35, 0.0)
    place(x, tone(140, 0.3, ((1, 1), (2.3, 0.5), (3.7, 0.2)), attack=0.001, decay=0.06), 0.22)
    place(x, band(noise(0.1), 500, 4000) * env(int(SR * 0.1), 0.001, 0.02, 6), 0.22, 0.6)
    return x


def plate(down):
    dur = 0.4
    f = 95 if down else 120
    x = tone(f, dur, ((1, 1), (2.2, 0.4), (3.1, 0.15)), attack=0.002, decay=0.08)
    x += band(noise(dur), 200, 2500, tilt=-0.5) * env(int(SR * dur), 0.002, 0.05, 6) * 0.5
    return x


def gate_move():
    dur = 1.1
    t = t_axis(dur)
    # hollow bamboo knocks plus a sliding rasp
    x = band(noise(dur), 300, 2500) * (0.3 + 0.2 * np.sin(2 * np.pi * 14 * t) ** 2) * np.sin(np.pi * t / dur)
    for k in range(7):
        place(x, tone(rng.uniform(260, 420), 0.15, ((1, 1), (2.7, 0.4)), attack=0.001, decay=0.03), k * 0.14 + rng.uniform(0, 0.04), 0.7)
    return x


def block_scrape():
    dur = 0.35
    t = t_axis(dur)
    x = band(noise(dur), 80, 1400, tilt=-0.6) * (0.6 + 0.4 * np.sin(2 * np.pi * 23 * t) ** 2)
    return x * np.sin(np.pi * t / dur)


def shrine_hum():
    dur = 1.7
    t = t_axis(dur)
    x = np.zeros_like(t)
    for f, a in ((196, 1.0), (294, 0.5), (392, 0.3)):
        x += a * np.sin(2 * np.pi * f * t * (1 + 0.04 * t / dur))
    return x * (t / dur) ** 1.5 * np.minimum(1, (dur - t) * 8)


def shrine_restore():
    dur = 3.0
    x = np.zeros(int(SR * dur))
    for i, f in enumerate((392, 494, 587, 740, 784, 988)):
        place(x, bell(f, 2.4, 0.9), i * 0.09, 0.55)
    shimmer = band(noise(dur), 5000, 9000) * env(int(SR * dur), 0.3, 0.7, 4) * 0.12
    return x + shimmer


def bridge_grow():
    dur = 2.2
    t = t_axis(dur)
    # creaking, stretching wood: low noise with granular cracks rising in density
    x = band(noise(dur), 60, 900, tilt=-0.8) * (0.3 + 0.7 * t / dur)
    for k in range(40):
        at = (k / 40) ** 0.8 * (dur - 0.1)
        place(x, band(noise(0.04), 400, 3500) * np.hanning(int(SR * 0.04)), at, rng.uniform(0.3, 0.8))
    return x * np.minimum(1, (dur - t) * 3)


def hurt():
    dur = 0.35
    x = tone(150, dur, ((1, 1), (1.5, 0.4)), attack=0.002, decay=0.1)
    x += band(noise(dur), 100, 1500) * env(int(SR * dur), 0.002, 0.05, 6) * 0.6
    return x


def ui_click():
    dur = 0.09
    return tone(900, dur, ((1, 1), (2.4, 0.3)), attack=0.001, decay=0.02) + band(noise(dur), 2000, 6000) * env(int(SR * dur), 0.0005, 0.008, 8) * 0.3


def birds_scatter():
    dur = 1.4
    x = np.zeros(int(SR * dur))
    for k in range(18):
        at = rng.uniform(0, 0.7)
        flap = band(noise(0.05), 500, 4000) * np.hanning(int(SR * 0.05))
        for r in range(rng.integers(3, 7)):
            place(x, flap, at + r * 0.06, rng.uniform(0.2, 0.5))
    for k in range(4):
        tt = t_axis(0.09)
        f = rng.uniform(2600, 3600) * (1 - 0.2 * tt / 0.09)
        place(x, np.sin(2 * np.pi * np.cumsum(f) / SR) * np.hanning(len(tt)) * 0.25, rng.uniform(0.05, 0.6))
    return x


def deer_flee():
    dur = 1.2
    x = np.zeros(int(SR * dur))
    for k in range(10):
        at = k * 0.1 + rng.uniform(0, 0.02)
        place(x, band(noise(0.06), 60, 1200, tilt=-0.6) * env(int(SR * 0.06), 0.001, 0.02, 6), at, 1 - k * 0.08)
    place(x, band(noise(0.5), 1500, 5000) * env(int(SR * 0.5), 0.01, 0.15, 4) * 0.3, 0.0)  # brush rustle
    return x


def chapter_complete():
    dur = 3.5
    x = np.zeros(int(SR * dur))
    for i, (f, at) in enumerate(((392, 0.0), (440, 0.35), (587, 0.7), (523, 1.15), (587, 1.5))):
        place(x, bell(f, 2.0, 0.7), at, 0.6)
    place(x, tone(196, 3.0, ((1, 1), (2, 0.3)), attack=0.6, decay=1.5), 0.0, 0.35)
    return x


def main():
    print("Ambience")
    save("Ambient/amb_forest_loop.wav", forest_ambience(), 0.5, fades=False)
    save("Ambient/amb_stream_loop.wav", stream_loop(), 0.5, fades=False)
    print("Effects")
    for i in range(4):
        save(f"SFX/footstep_soil_{i:02d}.wav", footstep(i), 0.6)
    save("SFX/jump.wav", jump(), 0.45)
    save("SFX/land.wav", land(), 0.7)
    save("SFX/splash.wav", splash(), 0.6)
    save("SFX/collect_flower.wav", collect_flower(), 0.6)
    save("SFX/collect_feather.wav", collect_feather(), 0.6)
    save("SFX/checkpoint.wav", checkpoint(), 0.6)
    save("SFX/lever.wav", lever(), 0.7)
    save("SFX/plate_down.wav", plate(True), 0.7)
    save("SFX/plate_up.wav", plate(False), 0.5)
    save("SFX/gate_move.wav", gate_move(), 0.6)
    save("SFX/block_scrape.wav", block_scrape(), 0.5)
    save("SFX/shrine_hum.wav", shrine_hum(), 0.45)
    save("SFX/shrine_restore.wav", shrine_restore(), 0.65)
    save("SFX/bridge_grow.wav", bridge_grow(), 0.6)
    save("SFX/hurt.wav", hurt(), 0.7)
    save("SFX/ui_click.wav", ui_click(), 0.5)
    save("SFX/birds_scatter.wav", birds_scatter(), 0.6)
    save("SFX/deer_flee.wav", deer_flee(), 0.6)
    save("SFX/chapter_complete.wav", chapter_complete(), 0.6)


if __name__ == "__main__":
    main()
