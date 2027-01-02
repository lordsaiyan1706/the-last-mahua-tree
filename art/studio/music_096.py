"""The lead's own track (art/music/lead_memory.mp3, 2 Jan 2027) in the opening, in every memory and at the end (0.96). It is eleven melodies over one low D, with rests between them.
No melody is ever cut: each is laid whole where the picture wants it, and the low D goes on between.       python3 art/studio/music_096.py"""
from chapters_audio import *
import subprocess, tempfile
with tempfile.NamedTemporaryFile(suffix=".wav") as w_: subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{HERE}/../music/lead_memory.mp3", "-ac", "2", "-ar", str(SR), "-c:a", "pcm_f32le", w_.name], check=True); SONG = wavfile.read(w_.name)[1].astype(np.float32)
# where each melody begins, and where its last note has faded into the low D
M = dict(a=(16.35, 25.6), b=(28.75, 37.6), c=(42.3, 51.2), d=(56.3, 65.8), e=(71.8, 80.4), f=(83.3, 95.6), g=(98.3, 107.6), h=(115.8, 126.0), i=(128.8, 138.0), j=(144.8, 153.2), k=(159.55, 168.0))
LOW = (136.9, 144.4)                                          # nothing but the low D


def ramp_(n, up): u = np.linspace(0, np.pi / 2, max(2, n))[:, None]; return np.sin(u) if up else np.cos(u)
def low(seconds):
    """The low D for as long as it is wanted: laid end to end, one melting into the next."""
    p = SONG[int(LOW[0] * SR):int(LOW[1] * SR)]; f = int(1.6 * SR); n = int(seconds * SR); out = np.zeros((n + len(p), 2)); at = 0
    while at < n: q = p.copy(); q[:f] *= ramp_(f, True) if at else 1; q[-f:] *= ramp_(f, False); out[at:at + len(q)] += q; at += len(q) - f
    return out[:n]


def lay(seconds, parts, still=(), up=.6, off=2.5):
    """parts: (melody, when). still: (from, to): nothing at all there, not even the low D."""
    n = int(seconds * SR); bed = low(seconds); hole = np.ones((n, 1)); out = np.zeros((n, 2)); f, g = int(.35 * SR), int(1.0 * SR)
    for k, at in parts:
        a, b = M[k]; q = SONG[int(a * SR):int(b * SR)].copy(); i = int(at * SR); q = q[:n - i]; q[:f] *= ramp_(f, True); q[-g:] *= ramp_(g, False); out[i:i + len(q)] += q
        h = np.zeros((len(q), 1)); h[:f] = ramp_(f, False); h[-g:] = ramp_(g, True); hole[i:i + len(q)] = np.minimum(hole[i:i + len(q)], h)
    out += bed * hole; env = np.ones((n, 1))
    for a, b in still: i, j, e = int(a * SR), int(b * SR), int(1.2 * SR); env[i:j] = 0; env[i - e:i] *= ramp_(e, False); env[j:j + e] *= ramp_(e, True)
    out *= env; u, d = int(up * SR), int(off * SR); out[:u] *= ramp_(u, True); out[-d:] *= ramp_(d, False); return out


def put(n, x, want): y = high(x, 40); save(n, limit(y * 10 ** ((want - lufs(y)) / 20), .8))


if __name__ == "__main__":
    # the opening (opening.gd): the wall; she hums, alone; the lane in the good days; the great tree; at 58 it dies, and it is still; what that does; 92 the petal flies; 113 her hand
    put("prologue", lay(126.0, [("a", 1.2), ("d", 22.2), ("b", 32.4), ("e", 41.8), ("c", 49.2 + .3), ("g", 67.2), ("j", 78.2), ("f", 91.6), ("h", 104.0), ("k", 114.6)], [(12.2, 20.8), (59.0, 65.4)], off=3.5), -21)
    # she rests under the tree (morning.gd), once from beginning to end
    put("whole", lay(76.2, [("a", .5), ("d", 10.6), ("f", 21.0), ("h", 34.2), ("i", 45.2), ("g", 55.2), ("k", 65.6)], up=.3), -19)
    # the last scene (story.gd _ending): the families come home; the corner is painted, her brush knocks at 15.4; years later; and, over the name of the game, one more
    put("story_7", lay(44.0, [("b", .5), ("e", 9.8 - .2), ("f", 21.0), ("k", 35.4 + .6)], off=2.0), -20)
    # The Stepped Well: the year without rain, and one jar
    put("story_w", lay(44.0, [("g", .8), ("i", 11.0), ("j", 21.2), ("c", 30.6)], off=4.0), -22)
    # all of the place alive again, from the top of the tower (tower.gd)
    put("tower_then", lay(27.0, [("f", .25), ("h", 12.8)], up=.1, off=3.0), -19)
    # a memory (sound.gd RECALLS): one melody each time, from its first note
    at, out, where = 0.0, [], []
    for k in "dbfehacigkj": a, b = M[k]; x = SONG[int(a * SR):int(b * SR)].copy(); f = int(.12 * SR); g = int(.6 * SR); x[:f] *= ramp_(f, True); x[-g:] *= ramp_(g, False); where.append(round(at, 2)); out.append(x); at += len(x) / SR
    put("dance", np.concatenate(out), -20); print("RECALLS", where)
