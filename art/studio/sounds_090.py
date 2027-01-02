"""Sounds of 0.90. The Hornbill Tree: he, she, their chick, his bill in the wood, the flight. The storm anew: no thunder and no roar but a forest that is torn loose, a wooden horn far
away that answers itself, and drums made of clay, skin and bamboo. The air under her scarf anew: opening, slow, fast, turning, letting go. ElevenLabs Sound Effects v3 and Music v2.5, paid plan;
prompts: art/sfx/prompts.json. Nothing here is a recording of Gondi music, and none of it says so. Chosen by measuring, not by ear.      python3 art/studio/sounds_090.py [only]"""
from chapters_audio import *

ONLY = sys.argv[1:]
q = lambda n: not ONLY or any(n.startswith(o) for o in ONLY)
def part(n, a, b, f=.02, g=.12): x = load(f"w90_{n}"); x = x[int(a * SR):int(b * SR)]; return ends(x, f, min(g, (b - a) * .45))
def put(n, x, want, peak=.6):
    if q(n): save(n, limit(x * 10 ** ((want - lufs(np.concatenate([x, np.zeros((SR, 2))]))) / 20), peak))
def bed(n, x, want, peak=.5):
    if q(n): save(n, limit(x * 10 ** ((want - lufs(x)) / 20), peak))
def soft(x, hz): return sg.sosfilt(sg.butter(2, hz, "low", fs=SR, output="sos"), x, 0)
def slower(x, by): n = int(len(x) * by); u = np.linspace(0, len(x) - 1, n); i = np.arange(len(x)); return np.stack([np.interp(u, i, x[:, c]) for c in (0, 1)], 1)          # longer and deeper, as from a greater body
def both(a, b, at, g=1.0): n = max(len(a), int(at * SR) + len(b)); y = np.zeros((n, 2)); y[:len(a)] += a; y[int(at * SR):int(at * SR) + len(b)] += b * g; return y
def even_out(x, strength=.7): return even(x, strength, 3.0)


# ------------------------------------------------ the birds
w0, w1 = part("beat_0", 4.85, 5.85, .16, .45), part("beat_1", 2.75, 3.70, .16, .42)
put("wing_beat_0", soft(slower(w0, .62), 2600), -25); put("wing_beat_1", soft(slower(w1, .62), 2600), -25); put("wing_beat_2", soft(slower(w0, .70), 2200), -25)
put("wing_pass", both(soft(slower(w1, 1.25), 3000), soft(slower(w0, .9), 2400), .42, .7), -19); put("wing_open", both(soft(slower(w0, 1.1), 2600), part("open_3", 4.60, 5.15, .05, .2), .22, .5), -19)
put("horn_cry", slower(part("scream_0", 1.74, 2.78, .03, .2), 1.18), -20); put("horn_scream", both(slower(part("scream_0", 2.90, 3.88, .02, .2), 1.30), slower(part("scream_1", 3.60, 4.40, .02, .2), 1.30), .95, .9), -18)
put("horn_cry_far", far(slower(part("scream_0", .92, 2.78, .03, .2), 1.15), 1500), -26)
put("horn_soft", slower(part("pair_1", 5.08, 6.95, .03, .25), 1.10), -23); put("hen_call", both(part("pair_1", 1.88, 2.20, .02, .1), part("pair_1", 6.36, 6.95, .02, .15), .5), -23)
put("horn_land", both(slower(w1, .55), part("hit_3", .83, 1.20, .004, .2), .24, .5), -22)
# the chick: small, but not shrill. Its calls lie at 3400 Hz; sung lower by a third they please, and do not sting
for k, (n, a, b) in enumerate((("chick_2", .62, 1.03), ("chick_2", 1.90, 2.40), ("chick_2", 4.20, 4.60), ("chick_3", 2.00, 2.40), ("chick_2", 6.24, 6.64))): put(f"chick_peep_{k}", soft(slower(part(n, a, b, .01, .1), 1.45), 3800), -27, .4)
put("chick_happy", soft(both(both(slower(part("chick_2", 4.20, 4.60, .01, .1), 1.5), slower(part("chick_2", .62, 1.03, .01, .1), 1.35), .42), slower(part("chick_2", 1.90, 2.40, .01, .1), 1.3), .80), 3800), -26, .4)
put("chick_wings", soft(high(part("down_1", 3.45, 4.15, .03, .25), 160), 3800), -28, .4)
# ------------------------------------------------ bill and wood
put("horn_knock", bright(part("hit_3", .83, 1.20, .002, .2), 260, 2.0), -19); put("horn_hit", both(bright(part("hit_2", .37, 1.0, .002, .3), 260, 1.8), part("hit_0", 2.14, 3.02, .002, .35), .01, 1.5), -15, .8)
put("burr_out", soft(both(part("burr_1", 5.05, 5.38, .005, .1), part("open_2", 3.62, 4.70, .15, .5), .16, 1.6), 5200), -23)
# ------------------------------------------------ the storm. Her chaser has no throat: it is the wood itself, and the wind in it
if q("fade"): bed("fade", loop(even_out(both(both(soft(load("w90_storm_0"), 1500), high(load("w90_storm_3"), 50), 0, .7), load("w90_storm_2"), 0, .35)[:int(27.6 * SR)], .5), 2.5), -24.5)
if q("air_fade"): bed("air_fade", loop(even_out(high(load("w90_storm_1"), 240)[:int(27.6 * SR)], .5), 2.5), -18)
for k, (n, a, b) in enumerate((("horn_0", .1, 4.5), ("horn_1", .1, 4.3), ("horn_2", .1, 4.6), ("horn_3", .1, 4.5))):
    x = bright(part(n, a, b, .5, 1.3), 330, 1.7)
    if k == 2: put("storm_wakes", both(x, high(part("storm_1", 11, 18, 1.6, 3.5), 200), 1.2, 1.1), -17)
    else: put(f"storm_call_{k if k < 2 else 2}", far(x, 1300), -24)
if q("chase"):
    x = load("w90_chase_1"); x = high(x, 48); x = x - .62 * soft(x, 130); x = bright(x, 700, 2.2)
    e = np.sqrt((x[:len(x) // 240 * 240].reshape(-1, 480) ** 2).mean(1)); e = np.maximum(np.diff(np.log(e + 1e-3)), 0); a = int(.6 * 200); w = 900          # where its drums fall again as at the beginning: there it can go round without a stumble
    best = max(range(int(55 * 200), len(e) - w - 20), key=lambda i: float((e[i:i + w] * e[a:a + w]).sum())); print("chase goes round after", (best - a) / 200, "s")
    s0, s1, n = int(a * SR / 200), int(best * SR / 200), int(.5 * SR); u = np.linspace(0, np.pi / 2, n)[:, None]; y = x[s0:s1].copy(); y[:n] = y[:n] * np.sin(u) + x[s1:s1 + n] * np.cos(u); save("chase", limit(y * 10 ** ((-18 - lufs(y)) / 20), .6))
# ------------------------------------------------ the flight
if q("flight"): x = load("w90_flight_0"); x = high(x, 45); x = x - .5 * soft(x, 130); x = ends(x[:int(74.5 * SR)], .1, 2.0); save("flight", limit(x * 10 ** ((-17 - lufs(x)) / 20), .75))
# ------------------------------------------------ the air under her scarf
for k, (n, a, b) in enumerate((("open_1", .44, .95), ("open_3", 1.20, 1.85), ("open_1", 2.42, 3.00))): put(f"glide_open_{k}", soft(ends(slower(part(n, a, b, .10, .25), 1.25), .12, .3), 3200), -24)
if q("glide_air"): bed("glide_air", loop(even_out(soft(high(load("w90_slow_3"), 110), 1700), .8), 2.5), -24)
if q("glide_fast"): bed("glide_fast", loop(even_out(soft(high(load("w90_fast_1"), 110), 2400), .85), 2.5), -23)
put("glide_turn_0", soft(part("open_2", .50, 1.60, .25, .5), 2200), -28); put("glide_turn_1", soft(part("open_2", 3.60, 4.70, .25, .5), 2200), -28)
put("glide_close_0", soft(part("open_2", 7.75, 8.60, .08, .5), 2000), -28); put("glide_close_1", soft(slower(part("open_0", 3.55, 3.95, .05, .25), 1.5), 2000), -28)
# ------------------------------------------------ The Hidden Sky
warm = lambda a, b, by=1.0: ends(slower(part("wakes_1", a, b, .2, .5), by), .15, .5)
put("swarm", both(soft(high(slower(part("down_1", 3.3, 4.3, .1, .4), .8), 200), 4200), bright(warm(3.0, 4.6, .55), 300, 2.2), 0, .22), -25)
put("bell_takes", both(soft(slower(part("cap_1", 3.20, 3.48, .005, .1), 1.5), 2600), bright(warm(3.4, 5.4, .62), 300, 2.0), .12, .30), -24)
put("cap_open", soft(slower(part("cap_1", 5.06, 5.40, .005, .12), 1.35), 2600), -26); put("cap_shut", soft(slower(part("cap_0", 3.3, 4.1, .03, .2), 1.25), 1900), -30)
put("shy_shut", soft(slower(part("roots_0", 4.34, 5.98, .05, .2), 1.15), 3600), -22); put("shy_open", soft(slower(both(part("roots_1", 4.10, 5.65, .05, .2), part("roots_1", 6.06, 6.72, .03, .2), .9, .8), 1.15), 3000), -24)
put("root_wakes", bright(part("wakes_1", .6, 10.5, .5, 3.5), 260, 1.8), -19)
for n, a, b in (("hidden", .3, 61.0), ("hidden_wakes", 63.4, 109.0)):
    if q(n): x = high(load("w90_hidden_0"), 50); x = ends(x[int(a * SR):int(b * SR)], .4, 4.0); save(n, limit(x * 10 ** ((-19 - lufs(x)) / 20), .7))
