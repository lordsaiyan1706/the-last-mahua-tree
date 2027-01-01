"""0.86, asked for by the lead: the opening song is the old one again (songs.py, until 0.83), and so is the village remembered. Only the hand drum under the walking villagers is gone:
its "tum tat tum" stood in front of the tune. What rings (strings, flute, voices) is kept, what strikes is taken out of the same recording.     python3 art/studio/music_086.py"""
import numpy as np
from scipy.ndimage import median_filter
from scipy.signal import stft, istft, butter, sosfiltfilt
from songs import lay, loop, load, save, SR

even = lambda x: x / np.sqrt((x ** 2).mean()) * .1


def ringing(x, strikes=.05, low=.06):
    """Takes the strokes out. In a picture of the sound a tone is a line that lies, a stroke one that stands. strikes: what is left of them; low: what is left of a stroke below 260 Hz, where the drum lives."""
    out = []
    n, hop = 4096, 1024
    both = [stft(x[:, c], SR, nperseg=n, noverlap=n - hop)[2] for c in (0, 1)]
    a = sum(abs(z) for z in both) / 2
    lies, stands = median_filter(a, (1, 31)), median_filter(a, (41, 1))
    tone = lies ** 2 / (lies ** 2 + (1.15 * stands) ** 2 + 1e-12)
    hz = np.arange(a.shape[0]) * SR / n
    floor = np.where(hz < 260, low, strikes)[:, None]
    mask = floor + (1 - floor) * tone
    # the drum's own tone rings too: below 200 Hz nothing may be louder than what was there a moment before
    deep = hz < 200; mask[deep] *= np.clip(median_filter(a[deep], (1, 61)) / (a[deep] + 1e-9), 0, 1) ** .8
    mask *= (.34 + .66 / (1 + np.exp(-(hz - 165) / 18)))[:, None]                # and the deepest octaves, where its "tum" is, step back
    for z in both: out.append(istft(z * mask, SR, nperseg=n, noverlap=n - hop)[1][:len(x)])
    y = np.stack(out, 1); return np.pad(y, ((0, max(0, len(x) - len(y))), (0, 0)))


if __name__ == "__main__":
    theme, dance, spirits = (even(load(n)) for n in ("theme", "dance", "spirits")); calm = ringing(dance); calm = calm / np.sqrt((calm ** 2).mean()) * np.sqrt((dance ** 2).mean()) * .9
    save("prologue", lay(126.0, (spirits, 0, 0, 13, .8, 1.5, 4), (calm, 0, 21.5, 37.2, .8, 4, .7), (theme, 0, 62.6, 62, 1.0, 1.0, 5)), -21)
    save("dance", loop(calm, 3.0))
