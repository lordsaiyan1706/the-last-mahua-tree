"""The two sounds of the menus (0.51): a fingertip on hollow wood when another word is chosen, the pads of the fingers on a small wooden hand drum when it is taken.
Single strokes: only her grandmother's knock comes in pairs. ElevenLabs Sound Effects v3, paid plan; prompts: art/sfx/prompts.json. Chosen by measuring, not by ear.
    python3 art/studio/menu_sounds.py"""
from hands import *

if __name__ == "__main__":
    for k, n in enumerate("abd"): save(f"menu_move_{k}", level(mono(low(bright(high(ends(about(load(f"menu_wood_{n}"), .03, .22), .003, .14), 90), 260, 2.0), 2400)), -30, .20))
    for k, n in enumerate("bcd"): save(f"menu_choose_{k}", level(round_(mono(low(bright(high(ends(about(load(f"menu_drum_{n}"), .03, .42, 60), .003, .26), 65), 200, 2.0), 2000)), .15), -25, .36))
