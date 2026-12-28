# Asset library

Every painted piece, by kind. Files stay in the folder of the chapter that first used them (`game/assets/environment/<folder>/`), because scenes, saves and the build refer to those paths. `_far`, `_mid` and `_soft` copies for distance and lens are made from the same drawing and are not listed.

| Kind | Pieces |
|---|---|
| **Trees** (32) | `chapter2`: mahua_root, snag; `chapter3`: clump, crown; `chapter6`: heart_asleep, heart_awake, inner, limb; `foes`: heart_open, heart_shut; `golden`: canopy_a, canopy_b, canopy_c, mahua_crown, mahua_flowers, mahua_leaves, mahua_leaves_dry, mahua_wood, root_arch, sapling, stump, tree_a, tree_b, tree_c, trunk_a, trunk_b, trunk_c; `story`: tree |
| **Foliage** (19) | `bloom`: sprouts; `chapter1`: gate, vine; `chapter2`: reed; `chapter3`: tip; `chapter4`: bough, moonstem; `chapter5`: roots_on; `golden`: bough, bush, fern, tuft |
| **Flowers** (9) | `chapter1`: crook, crook_light, flower; `chapter2`: lily, lotus; `chapter4`: moonflower; `golden`: petal, seed_lamp |
| **Platforms and ground** (172) | `chapter1`: bridge, ground, platform; `chapter2`: ground, raft, wellroot; `chapter3`: deck, ground; `chapter4`: ground, step; `chapter5`: ground, slab_now, slab_then, span_now, span_then; `chapter6`: beam, ground, pan, perch; `golden`: fallen_log, ground; `village`: earth, earth_0_art, earth_1_art, earth_2_art, earth_3_art, earth_4_art, earth_5_art, earth_6_art |
| **Rocks and ruins** (18) | `chapter1`: pattern_asleep, pattern_awake, scarf_asleep, scarf_awake, stone; `chapter2`: river_asleep, river_awake, wellwall; `chapter5`: cube, door, gateway_now, gateway_then, hut, pillar, plate |
| **Mushrooms** (3) | `chapter1`: spring; `golden`: mushrooms |
| **Creatures** (27) | `bloom`: bird, butterfly, deer, fish; `chapter1`: birds, deer; `chapter2`: elder, fish, turtle; `chapter3`: bright_moth, firefly, pale_moth, stalk; `foes`: bark, butterfly, choked, choked_arm, husk, moth, pike, thorn; `story`: grandmother, grandmother_leans, moth; `village`: cow, elder, hen |
| **Backgrounds** (7) | `golden`: ridge; `village`: mural_birds, mural_deer, mural_people, mural_tree, mural_wall |
| **Village and people** (43) | `chapter1`: feather; `chapter3`: fallen, painted_cane, pole, rope; `foes`: slash; `golden`: leaf; `story`: bamboo, bowl, boy, canes, girl, little_girl, patterns, river, sketch, water, wind; `village`: boy, carrier, carrier_b, child, cot, fence, gatherer, gatherer_b, house, house_0_art, house_1_art, house_2_art, kothi, lamp, leaving, leaving_child, leaving_man, mat, mat_empty, painter, pots, shed, waiting |
| **Characters** | `game/assets/characters`: traveller, baghdev |
| **Particles and light** | petal, leaf, firefly (`golden`, `chapter3`); mist, rays, air, vignette, rain, warm air (`game/shaders`) |

To repaint a piece: `python3 art/studio/<golden, chapter1 to 6, foes, bloom, village, story>.py <part of its name>`, then `python3 art/studio/scene_chapterN.py` if its size changed.
