"""The storyteller, as he was recorded. The lead's rule, 28 Dec 2026: do not alter this voice. So it is only cut into its lines at the pauses, and each
recording is turned up by one fixed amount: no filter, no echo, no other speed or pitch, no compressor; his whispers stay whispers.
Recordings: art/voice, made with ElevenLabs, voice "Vedant - Deep, Warm, Expressive".    python3 voice.py"""
import os, re, subprocess, tempfile
import numpy as np
from scipy.io import wavfile

HERE = os.path.dirname(os.path.abspath(__file__)); OUT = f"{HERE}/../../game/assets/sound"
PEAK = 0.89                              # the loudest moment of each recording; all else follows
# the line's name, and where it starts and ends in the recording, in seconds
CUTS = {
    "opening": [("0", 0, 5.4), ("1", 6.6, 10.75), ("2", 11.6, 16.25), ("3", 17.05, 21.2), ("4", 22.01, 24.95), ("5", 25.75, 27.65), ("6", 28.45, 31.75), ("7", 32.6, 35.25), ("8", 36.05, 38.25), ("9", 38.95, 42.1)],
    "chapter3": [("3_0", .1, 6.3), ("3_1", 7.08, 13.9), ("3_2", 14.7, 16.1), ("3_3", 16.82, 24.95), ("3_4", 25.2, 31.3), ("3_5", 31.41, 36.5), ("3_6", 36.51, 39.6)],
    "chapter2": [("10", .1, 4.5), ("11", 5.53, 13.1), ("2_0", 14.1, 18.0), ("2_1", 18.98, 23.5), ("2_2", 23.97, 26.5), ("2_3", 27.15, 31.4), ("2_4", 32.07, 38.8), ("2_5", 39.33, 43.35), ("2_6", 43.73, 46.0)],
    "chapter4": [("4_0", .25, 8.1), ("4_1", 8.54, 15.0), ("4_2", 15.42, 18.1), ("4_3", 18.72, 22.9), ("4_4", 23.36, 25.9), ("4_5", 26.42, 32.8), ("4_6", 33.01, 35.7), ("4_7", 36.1, 40.4)],
    "story_a": [("12", .05, 5.0), ("2_7", 5.83, 11.2), ("2_8", 11.87, 15.35), ("3_7", 15.82, 18.55), ("4_8", 18.77, 21.6), ("4_9", 21.98, 23.5), ("4_10", 23.87, 27.36)],
    "story_b": [("5_0", .05, 3.3), ("5_1", 4.2, 6.0), ("6_0", 6.83, 10.7), ("6_1", 11.43, 13.35), ("6_2", 13.82, 16.8), ("6_3", 17.38, 22.35), ("6_4", 22.88, 25.04)],
    "lamp_road": [("l_0", 0, 5.85), ("l_1", 6.72, 10.15), ("l_2", 10.9, 14.85), ("l_3", 15.45, 20.85), ("l_4", 21.5, 26.35), ("l_5", 27.0, 31.1), ("l_6", 31.7, 33.7)],
    "ridge": [("r_0", 0, 7.4), ("r_1", 8.4, 13.15), ("r_2", 13.5, 17.25), ("r_3", 17.75, 20.4), ("r_4", 21.15, 23.35), ("r_5", 23.95, 26.5)],
}
for name, lines in CUTS.items():
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{HERE}/../voice/{name}.mp3", "-c:a", "pcm_f32le", w.name], check=True); SR, x = wavfile.read(w.name)
    gain = PEAK / abs(x).max(); print(f"{name}: turned up {20 * np.log10(gain):.1f} dB")
    for key, a, b in lines:
        s = x[int(a * SR):int(b * SR)] * gain; f = int(.015 * SR); ramp = np.linspace(0, 1, f) if s.ndim == 1 else np.linspace(0, 1, f)[:, None]; s[:f] *= ramp; s[-f:] *= ramp[::-1]
        with tempfile.NamedTemporaryFile(suffix=".wav") as w:
            wavfile.write(w.name, SR, s.astype(np.float32)); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "7", f"{OUT}/voice_{key}.ogg"], check=True)
            told = subprocess.run(["ffmpeg", "-hide_banner", "-i", w.name, "-af", "apad=pad_dur=1,ebur128", "-f", "null", "-"], capture_output=True, text=True).stderr
        print("  voice_%-4s %.2f s  %s LUFS   edges %.3f %.3f" % (key, len(s) / SR, re.findall(r"I:\s+(-?[\d.]+) LUFS", told)[-1], abs(s[:int(.05 * SR)]).max(), abs(s[-int(.05 * SR):]).max()))
