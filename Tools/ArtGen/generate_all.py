"""
Regenerates every procedural placeholder sprite into Assets/Art and writes
Assets/Art/art_manifest.json, which the Unity importer (MahuaArtImporter) reads for
pixels-per-unit, pivot, 9-slice borders and wrap mode.

Usage:  python3 Tools/ArtGen/generate_all.py        (from the repo root; needs Pillow)
"""
import json
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
ART = os.path.join(ROOT, "Assets", "Art")

import traveller
import environment as env
import chapter1 as ch1
import ui

manifest = {}


def save(img, rel, ppu=128, pivot=(0.5, 0.5), border=None, wrap="clamp", full_rect=False):
    path = os.path.join(ART, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, optimize=True)
    entry = {"ppu": ppu, "pivot": list(pivot), "wrap": wrap, "fullRect": full_rect}
    if border:
        entry["border"] = list(border)  # left, bottom, right, top (px)
    manifest["Assets/Art/" + rel.replace(os.sep, "/")] = entry
    print("  ", rel)


def main():
    t0 = time.time()
    print("Traveller frames")
    anims = {}
    for name, (fn, fps) in traveller.ANIMATIONS.items():
        frames = fn()
        anims[name] = {"fps": fps, "frames": len(frames), "loop": name not in ("Jump", "Land", "Hurt", "Interact")}
        for i, f in enumerate(frames):
            save(f, f"Characters/Traveller/{name}/traveller_{name.lower()}_{i:02d}.png", ppu=150, pivot=(0.5, 8 / 256))

    print("Environment")
    save(env.soil_fill(), "Tilesets/Forest/soil_fill.png", wrap="repeat", full_rect=True)
    save(env.grass_top(), "Tilesets/Forest/grass_top.png", pivot=(0.5, 1.0), wrap="repeat", full_rect=True)
    save(env.branch_platform(), "Tilesets/Forest/branch_platform.png", pivot=(0.5, 1 - 8 / 56), wrap="repeat", full_rect=True)
    save(env.log_platform(), "Props/Forest/log_platform.png", pivot=(0.5, 1 - 10 / 80))
    save(env.vine(), "Props/Forest/vine.png", wrap="repeat", full_rect=True)
    save(env.water_tile(), "Tilesets/Forest/water_body.png", wrap="repeat", full_rect=True)
    save(env.water_surface(), "Tilesets/Forest/water_surface.png", pivot=(0.5, 1 - 14 / 40), wrap="repeat", full_rect=True)
    save(env.thorns(), "Props/Forest/thorns.png", pivot=(0.5, 0.0), wrap="repeat", full_rect=True)
    save(env.checkpoint_stone(False), "Props/Forest/checkpoint_stone_inactive.png", pivot=(0.5, 0.0))
    save(env.checkpoint_stone(True), "Props/Forest/checkpoint_stone_active.png", pivot=(0.5, 0.0))
    save(env.flower_collectible(), "Props/Collectibles/mahua_flower.png")
    save(env.feather(), "Props/Collectibles/feather.png")

    print("Parallax layers")
    save(env.sky(), "Backgrounds/Forest/bg_0_sky.png", ppu=100, wrap="repeat", full_rect=True)
    save(env.far_trees(), "Backgrounds/Forest/bg_1_far_trees.png", ppu=100, wrap="repeat", full_rect=True)
    save(env.mid_trees(), "Backgrounds/Forest/bg_2_mid_trees.png", ppu=100, wrap="repeat", full_rect=True)
    save(env.foreground_foliage(), "Backgrounds/Forest/fg_foliage.png", ppu=100, pivot=(0.5, 0.0), wrap="repeat", full_rect=True)
    save(env.mahua_hero_tree(), "Environments/Forest/mahua_tree_hero.png", ppu=100, pivot=(0.5, 0.0))

    print("Chapter 1")
    save(ch1.hut(0), "Environments/Forest/hut_a.png", ppu=100, pivot=(0.5, 12 / 512))
    save(ch1.hut(1), "Environments/Forest/hut_b.png", ppu=100, pivot=(0.5, 12 / 512))
    save(ch1.mahua_bare_tree(), "Environments/Forest/mahua_tree_bare.png", ppu=100, pivot=(0.5, 20 / 1024))
    save(ch1.lever(False), "Props/Puzzles/lever_off.png", pivot=(0.5, 6 / 256))
    save(ch1.lever(True), "Props/Puzzles/lever_on.png", pivot=(0.5, 6 / 256))
    save(ch1.pressure_plate(False), "Props/Puzzles/pressure_plate_up.png", pivot=(0.5, 0.5))
    save(ch1.pressure_plate(True), "Props/Puzzles/pressure_plate_down.png", pivot=(0.5, 0.5))
    save(ch1.pushable_block(), "Props/Puzzles/pushable_block.png")
    save(ch1.bamboo_gate(), "Props/Puzzles/bamboo_gate.png")
    save(ch1.pattern_shrine(False), "Props/Puzzles/pattern_shrine_faded.png", pivot=(0.5, 8 / 384))
    save(ch1.pattern_shrine(True), "Props/Puzzles/pattern_shrine_vivid.png", pivot=(0.5, 8 / 384))
    for i in range(3):
        save(ch1.root_bridge_segment(i), f"Props/Puzzles/root_bridge_{i}.png", pivot=(0.5, 1 - 12 / 96))
    save(ch1.interact_prompt(), "UI/interact_prompt.png", ppu=128)
    for i, f in enumerate(ch1.deer_graze()):
        save(f, f"Characters/Wildlife/Deer/deer_graze_{i:02d}.png", pivot=(0.5, 8 / 256))
    save(ch1.deer_alert(), "Characters/Wildlife/Deer/deer_alert.png", pivot=(0.5, 8 / 256))
    for i, f in enumerate(ch1.deer_run()):
        save(f, f"Characters/Wildlife/Deer/deer_run_{i:02d}.png", pivot=(0.5, 8 / 256))
    for name in ("perch", "peck", "up", "mid", "down"):
        save(ch1.bird(name), f"Characters/Wildlife/Bird/bird_{name}.png")

    print("VFX")
    save(env.soft_dot(), "VFX/soft_dot.png", ppu=128)
    save(env.soft_dot(32, (0xD6, 0xA2, 0x3C)), "VFX/soft_dot_mustard.png", ppu=128)
    save(env.leaf_particle(), "VFX/leaf.png", ppu=128)

    print("UI")
    save(ui.panel(), "UI/panel_frame.png", ppu=100, border=(48, 48, 48, 48))
    save(ui.button(), "UI/button_frame.png", ppu=100, border=(40, 40, 40, 40))
    save(ui.pill(), "UI/pill_frame.png", ppu=100, border=(48, 40, 48, 40))
    save(ui.heart(True), "UI/heart_full.png", ppu=100)
    save(ui.heart(False), "UI/heart_empty.png", ppu=100)
    save(ui.pause_icon(), "UI/icon_pause.png", ppu=100)
    save(env.flower_collectible(), "UI/icon_flower.png", ppu=100)
    save(env.feather(glow=False), "UI/icon_feather.png", ppu=100)
    save(ui.slider_track(), "UI/slider_track.png", ppu=100, border=(16, 16, 16, 16))
    save(ui.slider_fill(), "UI/slider_fill.png", ppu=100, border=(12, 12, 12, 12))
    save(ui.knob(), "UI/slider_knob.png", ppu=100)
    save(ui.toggle_box(), "UI/toggle_box.png", ppu=100)
    save(ui.toggle_check(), "UI/toggle_check.png", ppu=100)
    save(ui.divider(), "UI/divider.png", ppu=100)

    with open(os.path.join(ART, "art_manifest.json"), "w") as f:
        json.dump({"sprites": [dict(path=k, **v) for k, v in sorted(manifest.items())],
                   "animations": [dict(name=k, **v) for k, v in anims.items()]}, f, indent=1)
    print(f"Done: {len(manifest)} sprites in {time.time() - t0:.1f}s")


if __name__ == "__main__":
    main()
