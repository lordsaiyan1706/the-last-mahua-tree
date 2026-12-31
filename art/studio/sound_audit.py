"""Measures every sound in the game and writes docs/SOUND_REGISTER.md: length, loudness, peak, faults, where it comes from, and whether it may be sold.
It cannot say whether a sound is beautiful: that needs ears.      python3 art/studio/sound_audit.py"""
import json, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import numpy as np
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); D = f"{ROOT}/game/assets/sound"; BOOK = f"{ROOT}/art/sfx/prompts.json"
BEDS = set(re.findall(r'&"(\w+)"', re.search(r"const BEDS.*", open(f"{ROOT}/game/src/sound.gd").read())[0]))
made = {n: k for k, v in (json.load(open(BOOK)) if os.path.exists(BOOK) else {}).items() for n in v.get("files", [])}
wild = {"peafowl_far": "Indian peafowl", "koel": "Asian koel", "hawkcuckoo": "common hawk-cuckoo", "cuckoo": "Indian cuckoo", "coppersmith": "coppersmith barbet", "bulbul": "red-vented bulbul", "magpie_robin": "oriental magpie-robin", "shama": "white-rumped shama", "oriole": "Indian golden oriole", "treepie": "rufous treepie", "dove": "spotted dove", "drongo": "greater racket-tailed drongo", "tailorbird": "common tailorbird", "squirrel": "palm squirrel", "flameback": "black-rumped flameback", "kingfisher": "white-throated kingfisher", "waterhen": "white-breasted waterhen", "lapwing": "red-wattled lapwing", "skitterfrog": "common skittering frog", "toad": "Asian common toad", "babbler": "jungle babbler", "coucal": "greater coucal", "junglefowl": "grey junglefowl", "puffthroat": "puff-throated babbler", "iora": "common iora", "francolin": "grey francolin", "serpenteagle": "crested serpent-eagle", "kite": "black kite", "owlet": "jungle owlet", "spotted_owlet": "spotted owlet", "scops": "Indian scops-owl", "nightjar": "Indian nightjar", "jungle_nightjar": "jungle nightjar", "rockchat": "brown rock chat", "indianrobin": "Indian robin", "hoopoe": "Eurasian hoopoe", "sunbird": "purple sunbird", "parakeet": "rose-ringed parakeet", "whistlingthrush": "Malabar whistling-thrush"}
OLD_SFX = ("root_up", "root_down", "lid_", "post_light", "briar", "gust", "screen", "canes_bow", "ridge_wind", "canes_sing", "grass_", "wood_")
MUSIC = ("whole", "prologue", "story_", "theme", "spirit", "dance", "ride", "hum", "chase", "battle", "returns", "wall")


def measure(f):
    n = f[:-4]; x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", f"{D}/{f}", "-f", "f32le", "-ac", "1", "-ar", "44100", "-"], capture_output=True).stdout, np.float32); t = subprocess.run(["ffmpeg", "-hide_banner", "-i", f"{D}/{f}", "-af", "apad=pad_dur=1,ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr
    lufs = float(re.findall(r"I:\s+(-?[\d.]+|-inf) LUFS", t)[-1].replace("-inf", "-99")); peak = 20 * np.log10(abs(x).max() + 1e-9); fault = []
    if peak > -.05: fault.append("peak at the limit")
    if abs(x.mean()) > .01: fault.append("off centre")
    loop = n in BEDS or n.startswith("air_")
    if loop:
        a, b = x[:2205], x[-2205:]; jump = abs(x[0] - x[-1]) / (np.abs(np.diff(x)).max() + 1e-9); la, lb = (20 * np.log10(np.sqrt((q ** 2).mean()) + 1e-9) for q in (a, b))
        if jump > 1.5: fault.append("jump at the seam")
        if abs(la - lb) > 6: fault.append(f"seam {abs(la - lb):.0f} dB apart")
    else:
        lead = np.argmax(abs(x) > .02 * abs(x).max()) / 44100
        if lead > .06: fault.append(f"starts {lead * 1000:.0f} ms late")
    src = f"real recording, India: {wild[re.sub(chr(95) + r"[0-9]+$", "", n)]} (CREDITS.md)" if re.sub(r"_\d+$", "", n) in wild else "ElevenLabs voice, paid plan" if n.startswith("voice_") else (f"ElevenLabs Music v2.5, paid plan: `{made[n]}`" if n in ("score_wood", "score_deep", "score_tree", "score_petal", "found") or n.startswith(("score_", "arrive_")) or n in ("home", "glide", "wonder", "leave") else f"ElevenLabs Sound Effects v3, paid plan: `{made[n]}`" if n in made else ("ElevenLabs Sound Effects v3, paid plan" if n.startswith(OLD_SFX) else ("cut from the lead's ElevenLabs songs, paid plan" if n.startswith(MUSIC) else ("cut from `post_light` (`art/studio/flicker.py`)" if n == "flicker" else "our own code (`art/studio/sound.py`)"))))
    return n, len(x) / 44100, lufs, peak, os.path.getsize(f"{D}/{f}") // 1024, "loop" if loop else "short" if len(x) < 44100 * 8 else "scene", src, ", ".join(fault)


if __name__ == "__main__":
    with ThreadPoolExecutor(4) as p: R = sorted(p.map(measure, [f for f in os.listdir(D) if f.endswith(".ogg")]))
    out = ["# Sound register", "", "Written by `python3 art/studio/sound_audit.py`; do not edit by hand. Measured, not listened to.", "", f"{len(R)} files, {sum(r[4] for r in R) / 1024:.1f} MB. Every file may be sold under the terms read on 29 Dec 2026 ([ASSET_REGISTER.md](ASSET_REGISTER.md)).", "", "| Sound | Seconds | LUFS | Peak dB | kB | Kind | From | Found |", "|---|---|---|---|---|---|---|---|"]
    out += [f"| {n} | {d:.2f} | {l:.1f} | {p_:.1f} | {k} | {t} | {s} | {w} |" for n, d, l, p_, k, t, s, w in R]; open(f"{ROOT}/docs/SOUND_REGISTER.md", "w").write("\n".join(out) + "\n")
    print(len(R), "files"); [print(f"{r[0]:14} {r[1]:6.2f}s {r[2]:6.1f} LUFS  {r[7]}") for r in R if r[7]]
