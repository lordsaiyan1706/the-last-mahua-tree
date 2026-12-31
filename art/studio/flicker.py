"""A flame that sinks and catches again (0.68): the first breath of the lamp being lit, short and soft.     python3 art/studio/flicker.py"""
import subprocess, os
from sfx_forest import *

if __name__ == "__main__":
    w = subprocess.run(["ffmpeg", "-v", "error", "-i", f"{OUT}/post_light.ogg", "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"], stdin=subprocess.DEVNULL, capture_output=True).stdout
    x = np.frombuffer(w, np.float32).reshape(-1, 2); e = sg.sosfiltfilt(sg.butter(2, 20, fs=SR, output="sos"), abs(x).max(1)); i = int(e.argmax())
    save("flicker", level(ends(x[max(0, i - int(.06 * SR)):i + int(.42 * SR)], .02, .28), -26, .30))
