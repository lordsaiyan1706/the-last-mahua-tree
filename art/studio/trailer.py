"""
Cuts the trailer from films of the running game, in time with trailer_music.py (a bar is 72 frames).
    python3 art/studio/trailer.py <folder with the films> <music.wav> <out.mp4>
The films, 1920x1080 at 30 a second, words hidden, each: godot --path game --resolution 1920x1080 --write-movie <name>.avi --fixed-fps 30 ... -- --clean
    wake    scenes/chapter1.tscn   --demo=wake --zoom=1.5          songs   tests/chapter1.tscn  --songs
    chase   scenes/chapter1.tscn   --chase --light=3 --x=9440 --demo=chase
    deer    tests/chapter1.tscn  --songs --only=chasm
    gallop  tests/chapter3.tscn    --gallop                        river   tests/chapter2.tscn  --section
    glade   scenes/golden.tscn with showcase on
"""
import subprocess, sys, os
D, MUSIC, OUT = sys.argv[1:4]
FONT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../game/assets/fonts/Alegreya.ttf"))
CUTS = [("wake", 25, 216, 1), ("songs", 42, 144, 1), ("river", 96, 72, 1), ("river", 200, 72, 1), ("chase", 150, 144, 1), ("river", 1606, 72, 1), ("river", 2126, 72, 1), ("gallop", 66, 72, 1), ("gallop", 384, 72, 1), ("songs", 372, 72, 1), ("deer", 292, 72, 1), ("glade", 0, 216, 1.1)]
WORDS = [("The forest is fading.", 1.2, 4.2, 74, "h*0.80"), ("Every step brings it back.", 7.6, 10.6, 74, "h*0.80"), ("Do not stand still.", 17.2, 19.6, 74, "h*0.80"), ("The Last Mahua Tree", 36.6, 43.0, 150, "h*0.40"), ("Play the demo", 38.6, 43.0, 62, "h*0.58")]
if os.environ.get("CUTS"): CUTS = eval(os.environ["CUTS"])
names = sorted({c[0] for c in CUTS}); f = []
for i, (n, a, k, slow) in enumerate(CUTS):
    s, e = a / 30, (a + k / slow) / 30
    f.append(f"[{names.index(n)}:v]trim={s:.4f}:{e:.4f},setpts=(PTS-STARTPTS)*{slow},fps=30,tpad=stop_mode=clone:stop_duration=1,trim=end_frame={k},setsar=1,format=yuv420p[v{i}]")
    f.append(f"[{names.index(n)}:a]atrim={s:.4f}:{s + k / 30:.4f},asetpts=PTS-STARTPTS,apad,atrim=end={k / 30:.4f},afade=t=in:d=0.06,afade=t=out:st={k / 30 - .12:.3f}:d=0.12,volume={.0 if n == 'glade' else .22}[a{i}]")
f.append("".join(f"[v{i}][a{i}]" for i in range(len(CUTS))) + f"concat=n={len(CUTS)}:v=1:a=1[v][g]")
end = sum(c[2] for c in CUTS) / 30
t = "[v]" + f"fade=t=in:d=0.9,fade=t=out:st={end - 1.4:.2f}:d=1.4,eq=brightness=-0.07:saturation=1.08:enable='gte(t,36)'"
for w, a, b, size, y in WORDS:
    al = f"'if(lt(t,{a}),0,if(lt(t,{a}+0.7),(t-{a})/0.7,if(lt(t,{b}-0.6),1,if(lt(t,{b}),({b}-t)/0.6,0))))'"
    t += f",drawtext=fontfile='{FONT}':text='{w}':fontsize={size}:fontcolor=0xFBE7BE:x=(w-tw)/2:y={y}-th/2:alpha={al}:shadowcolor=black@0.75:shadowx=3:shadowy=4:borderw=2:bordercolor=black@0.35"
f.append(t + "[o]"); f.append(f"[{len(names)}:a]volume=1.0[m];[g][m]amix=inputs=2:duration=longest:normalize=0,alimiter=limit=0.8:level=0,atrim=end={end}[s]")
subprocess.run(["ffmpeg", "-v", "error", "-y"] + sum([["-i", f"{D}/{n}.avi"] for n in names], []) + ["-i", MUSIC, "-filter_complex", ";".join(f), "-map", "[o]", "-map", "[s]", "-c:v", "libx264", "-crf", "21", "-preset", "medium", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", OUT], check=True)
print("trailer", end, "s")
