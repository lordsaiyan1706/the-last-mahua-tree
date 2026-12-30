"""The animals of Chapter 1 (0.43) and, since 0.47, of all other levels. Real recordings, made in India, of species that live in central Indian forest; every one confirmed by naturalists on iNaturalist
("research grade") and free to use in a game that is sold: CC BY (with credit) or CC0. Who recorded what: art/wild/book.json, docs/CREDITS.md.
Cut, cleaned of wind and traffic (band, and a gate made from the recording's own quiet), one phrase each. Chosen by spectrogram, not by ear.
    python3 art/studio/wildlife.py"""
import json, sys
from sfx_forest import *
WILD = os.path.abspath(f"{os.path.dirname(os.path.abspath(__file__))}/../wild")
# name: (recording, from, to, low Hz, high Hz)          what is said about each: docs/CHAPTER_1_AUDIO.md
CUTS = {
    "peafowl_far": [("peafowl_216311609", .15, 1.30, 420, 6000), ("peafowl_326637676", 1.25, 2.55, 650, 7000), ("peafowl_326637676", 2.95, 4.25, 650, 7000)],
    "koel": [("koel_326637710", 5.0, 13.7, 700, 3600), ("koel_326637710", 15.0, 19.4, 700, 3600), ("koel_326637701", 22.2, 28.4, 700, 3600)],
    "hawkcuckoo": [("hawkcuckoo_79167350", .2, 5.6, 1000, 5000), ("hawkcuckoo_79167350", 4.1, 7.48, 1000, 5000), ("hawkcuckoo_148874632", .3, 4.6, 1000, 5000)],
    "cuckoo": [("cuckoo_344625801", 2.5, 6.7, 700, 2400), ("cuckoo_344625801", 9.4, 14.1, 700, 2400), ("cuckoo_352658105", 1.2, 5.2, 700, 2400)],
    "coppersmith": [("coppersmith_145881997", 1.6, 6.8, 600, 1500), ("coppersmith_145881997", 9.4, 13.2, 600, 1500)],
    "bulbul": [("bulbul_302483737", 1.2, 2.6, 1400, 7000), ("bulbul_302483737", 14.0, 15.3, 1400, 7000), ("bulbul_303050631", 11.0, 13.6, 1400, 7000), ("bulbul_303050631", 27.2, 31.2, 1400, 7000)],
    "magpie_robin": [("robin_274291482", 1.0, 3.3, 1500, 9000), ("robin_274291482", 6.8, 8.7, 1500, 9000), ("robin_349474295", 7.5, 9.1, 1500, 9000), ("robin_349474295", 12.1, 13.8, 1500, 9000)],
    "shama": [("shama_187875445", 10.2, 14.8, 900, 7500), ("shama_187875445", 21.5, 26.2, 900, 7500)],
    "oriole": [("oriole_266190836", 1.0, 2.6, 900, 5000), ("oriole_266190836", 7.6, 8.9, 900, 5000), ("oriole_266190836", 15.8, 17.0, 900, 5000)],
    "treepie": [("treepie_254823426", 6.9, 8.7, 380, 1500), ("treepie_254823426", 13.6, 16.1, 380, 1500)],
    "dove": [("dove_257773204", .3, 6.1, 420, 1500), ("dove_257773204", 26.7, 32.4, 420, 1500)],
    "drongo": [("drongo_142597385", 5.9, 7.9, 900, 8000), ("drongo_142597385", 14.6, 16.4, 900, 8000)],
    "tailorbird": [("tailorbird_277962520", .2, 3.1, 2600, 9000)],
    "squirrel": [("squirrel_296693749", 10.2, 13.2, 2200, 12000), ("squirrel_296693749", 15.7, 19.0, 2200, 12000)],
    "flameback": [("flameback_266514703", 3.0, 4.7, 1400, 9000), ("flameback_266514703", 10.2, 11.4, 1400, 9000)],
    # the other levels (0.47)          docs/SOUND_OF_THE_CHAPTERS.md
    "kingfisher": [("kingfisher_216312625", 1.25, 2.75, 2000, 9000), ("kingfisher_216312625", 4.55, 6.1, 2000, 9000), ("kingfisher_251963489", 3.55, 4.6, 2000, 9000)],
    "waterhen": [("waterhen_305737687", 1.3, 4.6, 850, 1500), ("waterhen_305737687", 5.4, 8.9, 850, 1500)],
    "lapwing": [("lapwing_326637667", 3.7, 4.9, 1700, 9000), ("lapwing_276585943", 4.4, 5.8, 1900, 9000), ("lapwing_276585943", 6.5, 7.9, 1900, 9000)],
    "skitterfrog": [("skitterfrog_72247095", .62, 1.35, 1300, 4200), ("skitterfrog_72247095", 2.28, 2.8, 1300, 4200)],
    "toad": [("toad_96372359", 3.1, 6.3, 600, 4300), ("toad_96372359", 5.8, 9.3, 600, 4300)],
    "babbler": [("babbler_332451721", 3.0, 4.8, 1700, 9000), ("babbler_332451721", 6.0, 7.8, 1700, 9000), ("babbler_332451721", 12.7, 13.8, 1700, 9000)],
    "coucal": [("coucal_213583090", 7.2, 10.2, 300, 620)],
    "junglefowl": [("junglefowl_198147157", 4.5, 7.5, 1100, 5200)],
    "puffthroat": [("puffthroat_224566626", 8.4, 9.5, 1700, 4300), ("puffthroat_224566626", 11.9, 13.1, 1700, 4300)],
    "iora": [("iora_344624974", .3, 2.3, 2500, 3900), ("iora_344624974", 3.9, 6.0, 2500, 3900), ("iora_344624974", 11.5, 13.5, 2500, 3900)],
    "francolin": [("francolin_146600087", 1.8, 4.9, 1900, 3200), ("francolin_146600087", 4.9, 7.8, 1900, 3200)],
    "serpenteagle": [("serpenteagle_339919770", .7, 2.6, 1300, 7000), ("serpenteagle_79166963", 1.0, 2.6, 1300, 7000)],
    "kite": [("kite_312158765", .5, 2.2, 1500, 8000), ("kite_246099762", .3, 1.8, 1600, 5500)],
    "owlet": [("owlet_210290739", 4.9, 8.8, 600, 2300), ("owlet_210290739", 8.8, 11.3, 600, 2300)],
    "spotted_owlet": [("spottedowlet_85258085", 9.6, 12.7, 900, 7000), ("spottedowlet_85258085", 12.9, 14.5, 900, 7000)],
    "scops": [("scops_340473984", 4.0, 4.7, 500, 2300), ("scops_340473984", 8.1, 8.8, 500, 2300), ("scops_340473984", 12.0, 12.8, 500, 2300)],
    "nightjar": [("nightjar_83800226", 1.36, 2.33, 1200, 3000)],
    "jungle_nightjar": [("nightjar2_70615910", 2.0, 5.2, 450, 2300), ("nightjar2_70615910", 8.1, 11.6, 450, 2300)],
    "rockchat": [("rockchat_272079468", 1.5, 4.5, 2000, 8000), ("rockchat_272079468", 8.1, 10.2, 2000, 8000), ("rockchat_272079468", 13.6, 15.8, 2000, 8000), ("rockchat_272079468b", 20.0, 23.3, 2000, 8000)],
    "indianrobin": [("indianrobin_147321575", .35, 1.2, 2700, 9000), ("indianrobin_147321575", 3.0, 3.65, 2700, 9000), ("indianrobin_147321575", 4.5, 5.5, 2700, 9000)],
    "hoopoe": [("hoopoe_209034365", 7.8, 8.7, 420, 760), ("hoopoe_209034365", 13.9, 15.0, 420, 760)],
    "sunbird": [("sunbird_249907406", 9.0, 11.4, 2700, 9500)],
    "parakeet": [("parakeet_70436963", 2.4, 4.0, 1100, 9000), ("parakeet_70436963", 9.7, 11.2, 1100, 9000)],
    "whistlingthrush": [("whistlingthrush_142596394", 2.9, 6.1, 1000, 3300), ("whistlingthrush_208648368", 10.1, 12.0, 1000, 3300), ("whistlingthrush_208648368", 17.4, 19.2, 1000, 3300)],
}


def calm(x, lo, hi, a, b, floor=.05):
    """Band, then a gate per tone: what is no louder than the recording's own quiet goes. The edges of the gate are soft in time and pitch, or it would burble."""
    i0 = max(0, int((a - 2.5) * SR)); x = x[i0:int((b + 2.5) * SR)]; a, b = a - i0 / SR, b - i0 / SR; y = sg.sosfiltfilt(sg.butter(4, (lo, hi), "band", fs=SR, output="sos"), x); n = 1024; f, t, Z = sg.stft(y, SR, nperseg=n, noverlap=n - 256); P = abs(Z)
    still = P.sum(0) > P.sum(0).max() * 1e-3; quiet = np.percentile(P[:, still], 35, axis=1, keepdims=True) + 1e-9          # not where the recorder itself had cut the sound
    g = np.clip((P / quiet - 2.2) / 4.0, 0, 1); g = sg.convolve2d(g, np.outer(np.hanning(7), np.hanning(9)) / np.outer(np.hanning(7), np.hanning(9)).sum(), "same"); g = floor + (1 - floor) * np.clip(g * 1.7, 0, 1)
    _, y = sg.istft(Z * g, SR, nperseg=n, noverlap=n - 256); return y[int(a * SR):int(b * SR)]


def one(name, k, src, a, b, lo, hi):
    x = load(f"../wild/{src}").mean(1); y = calm(x, lo, hi, a, b); e = np.sqrt(np.convolve(y ** 2, np.ones(1323) / 1323, "same")); on = np.where(e > e.max() * .07)[0]; y = y[max(0, on[0] - int(.05 * SR)):on[-1] + int(.22 * SR)]
    y = np.repeat(y[:, None], 2, 1); y = ends(y, .03, .18); lift = np.sqrt((y ** 2).mean()); save(f"{name}_{k}", level(y, -23, .42))


if __name__ == "__main__":
    for n, L in CUTS.items():
        if len(sys.argv) < 2 or n in sys.argv[1:]: [one(n, k, *c) for k, c in enumerate(L)]
