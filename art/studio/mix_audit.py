"""Looks at the whole sound of a run of Chapter 1, as the game mixed it (tests/chapter1.tscn -- --listen, with --write-movie).
    python3 art/studio/mix_audit.py run.avi run.log out.png
It draws the spectrum over the road, what music and which animals, and checks: clipping, loudness, rests, repeated animals. It cannot say whether it is beautiful."""
import subprocess, sys, re
import numpy as np
import scipy.signal as sg
from PIL import Image, ImageDraw
avi, log, png = sys.argv[1:4]
m = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", avi, "-ac", "2", "-ar", "44100", "-f", "f32le", "-"], capture_output=True).stdout, np.float32).reshape(-1, 2); mono = m.mean(1); T = len(mono) / 44100
R = [l.strip().split("|") for l in open(log, errors="ignore") if l.startswith("listen|")]; R = [dict(t=float(r[1]), x=int(r[2]), piece=r[3], music=float(r[4]), who=[w for w in r[5].split(",") if w], beds=dict((b.split("=")[0], float(b.split("=")[1])) for b in r[6].split(",") if b), what=r[7], life=float(r[8])) for r in R]
W, Hs = 2000, 260; c = Image.new("RGB", (W, Hs + 330), (18, 20, 18)); d = ImageDraw.Draw(c); n = 4096; f, t, Z = sg.stft(mono, 44100, nperseg=n, noverlap=n - max(64, len(mono) // W)); A = 20 * np.log10(abs(Z) + 1e-7); fi = np.geomspace(60, 14000, Hs); I = np.array([np.interp(fi, f, A[:, i]) for i in range(A.shape[1])]).T[::-1]; c.paste(Image.fromarray(((np.clip(I, -95, -30) + 95) / 65 * 255).astype(np.uint8)).resize((W, Hs)).convert("RGB"), (0, 0))
X = lambda s: int(s / T * W); lev = [20 * np.log10(np.sqrt((mono[i:i + 44100] ** 2).mean()) + 1e-6) for i in range(0, len(mono) - 44100, 44100)]
d.line([(X(i + .5), Hs + 60 - int((l + 60) * 1.2)) for i, l in enumerate(lev)], fill=(250, 220, 120)); C = {"score_wood": (120, 200, 120), "score_deep": (110, 140, 220), "score_tree": (220, 150, 90), "score_petal": (255, 220, 120), "found": (240, 120, 200)}
row = 0
for a, b in zip(R, R[1:]):
    if a["music"] > .01: d.rectangle((X(a["t"]), Hs + 72 + 22 - int(22 * min(1, a["music"] / .8)), X(b["t"]), Hs + 94), fill=C.get(a["piece"], (150, 150, 150)))
    if a["what"]: d.rectangle((X(a["t"]), Hs + 98, X(b["t"]), Hs + 102), fill=(200, 60, 40) if a["what"] == "fade" else (120, 120, 120))
    for w in a["who"]: d.text((X(a["t"]), Hs + 108 + row * 11), w, fill=(210, 230, 200)); row = (row + 1) % 12
last = -1
for r in R:
    if int(r["t"]) % 20 == 0 and int(r["t"]) != last: last = int(r["t"]); d.text((X(r["t"]), Hs + 250), f"{last}s\nx{r['x']}", fill=(255, 255, 0))
B = sorted({b for r in R for b in r["beds"]}); 
for k, b in enumerate(B[:10]):
    for a, e in zip(R, R[1:]):
        v = a["beds"].get(b, 0)
        if v > .02: d.line((X(a["t"]), Hs + 282 + k * 5, X(e["t"]), Hs + 282 + k * 5), fill=tuple(int(60 + 180 * min(1, v)) for _ in "rgb"), width=3)
c.save(png)
said = [(r["t"], w) for r in R for w in r["who"]]; gaps = np.diff([s for s, _ in said]) if len(said) > 1 else [0]; e = subprocess.run(["ffmpeg", "-hide_banner", "-i", avi, "-vn", "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr
print(f"{T:.0f} s, {re.findall(r'I: +(-?[0-9.]+) LUFS', e)[-1]} LUFS, true peak {re.findall(r'Peak: +(-?[0-9.]+)', e)[-1]} dB, samples at the ceiling {(abs(m) > .98).mean() * 100:.4f} %, between left and right {np.corrcoef(m.T)[0, 1]:.2f}")
print("beds from top:", B[:10]); walking = [r for r in R if not r["what"]]; print(f"music in {100 * np.mean([r['music'] > .02 for r in walking]):.0f} % of the walking; pieces: {[k for i, k in enumerate([r['piece'] for r in R]) if k and (i == 0 or R[i - 1]['piece'] != k)]}")
print(f"{len(said)} calls of {len({w for _, w in said})} kinds; pauses {min(gaps):.0f} to {max(gaps):.0f} s, middle {np.median(gaps):.0f}; twice running: {sum(a[1] == b[1] for a, b in zip(said, said[1:]))}"); print("music during the chase:", max([r["music"] for r in R if r["what"] == "fade"] or [0]))
