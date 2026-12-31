"""The music of 0.72. Every piece was made by ElevenLabs Music v2.5 with the wood's piece of Chapter 1 as its reference, so the falling call of the Mahua (A F D) goes through all of them,
on other instruments in every place: felt piano at dusk, cello in the well, two flutes in the bamboo. No guitar, no bells, no voices, no drums. Quiet: it visits, and leaves again.
Prompts and ids: art/sfx/prompts.json. Recordings: art/music.    python3 art/studio/overhaul_music.py [name ...]"""
from chapters_audio import *


def save_(n, x):                                         # a little smaller than the rest: there is much of it
    with tempfile.NamedTemporaryFile(suffix=".wav") as w: wavfile.write(w.name, SR, x.astype(np.float32)); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "3.5", f"{OUT}/{n}.ogg"], check=True)
    print(f"{n:16s} {len(x) / SR:6.1f} s  {lufs(x):6.1f} LUFS  peak {20 * np.log10(abs(x).max()):5.1f}")


def out(n, x, want, peak=.60): save_(n, limit(x * 10 ** ((want - lufs(x)) / 20), peak))
def length(n): return len(load(f"../music/{n}")) / SR
def rest(n, a=1.0, most=97.5): return a, min(most, length(n) - .3)


PIECES = dict(score_lamps=-25, score_stairs=-24, score_ridge=-23, score_garden=-26, score_well=-24, score_river_b=-23.5, score_bamboo_b=-24, score_night_b=-26, score_ruin_b=-24.5)
SHORT = dict(arrive_dusk=(12, -25), arrive_river=(15, -24), arrive_bamboo=(12, -25), arrive_ridge=(17, -23), arrive_night=(15, -26), arrive_ruin=(12, -25), arrive_heart=(15, -24), leave=(20, -23), wonder=(9.5, -25))
if __name__ == "__main__":
    want_ = sys.argv[1:]; do = lambda n: not want_ or n in want_
    for n, l in PIECES.items():
        if do(n): a, b = rest(n); out(n, even(song(n, a, b, 3.0, min(7.0, (b - a) * .2)), .6), l)
    if do("score_cave"): a, b = rest("score_cave", 1.0, 64.0); out("score_cave", even(song("score_cave", a, b, 3.0, 8.0), .6), -26)
    if do("home"): a, b = rest("home", .2, 99.5); out("home", song("home", a, b, .3, 6.0), -20, .75)
    for n, (s, l) in SHORT.items():
        if do(n): x = load(f"../music/{n}"); e = abs(x).max(1); a = max(0.0, np.argmax(e > .02 * e.max()) / SR - .05); b = min(a + s, len(x) / SR - .02); x = song(n, a, b, .06, min(4.5, (b - a) * .4)); x = sg.sosfilt(sg.butter(1, 2600, "low", fs=SR, output="sos"), x, 0) if n == "wonder" else x; out(n, x, l)
    if do("glide"): x = high(load("../music/glide"), 180); x = even(x[int(2 * SR):int(42 * SR)], .8, 4.0); out("glide", loop(x, 5.0), -27, .5)
