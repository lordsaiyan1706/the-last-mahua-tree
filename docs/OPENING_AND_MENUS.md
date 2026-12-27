# Opening and menus

## The opening (1 minute 44 seconds)
Played by the game itself, not a film file (`game/src/opening.gd`), and timed to music written for it.

| Seconds | Picture | Words |
|---|---|---|
| 0 | a village wall is painted before our eyes; its birds leave the wall | *In the villages at the forest's edge, every wall told a story.* |
| 11 | the painted village at dawn: gathering, carrying, painting, children running | *Before the sun was up, the women went out for the Mahua's flowers.* / *The flowers were food, and sweetness, and seed for the next year.* |
| 32 | up into the crowns | *And deep in the forest stood the oldest Mahua of them all.* |
| 38 | the great tree in bloom | |
| 49 | it fades | *Then, one morning, it stopped.* |
| 56 | the colour runs out of the village, house by house; empty baskets under the tree | *The colour went out of the walls.* / *No flowers fell. The baskets stayed empty.* |
| 69 | night; families walk away; the lamps go out one by one | *One by one, the families left.* |
| 75 | she touches the grey wall, and goes toward the forest | *One girl walked the other way.* |
| 82 | the last petal flies over the whole first chapter, to her hand; the title; play begins | *The tree's last petal went looking for her.* |

Space, E or Esc skips it. The lines and the consequences shown are mine: **[REVIEW]**. What the village is based on: [VILLAGE_RESEARCH.md](VILLAGE_RESEARCH.md).

## Title screen
Continue (when a journey exists), New journey (asks first if one exists), Chapters, Settings, Leave.
Both chapters are open to everyone while the game is in development.

## Pause (Esc, or Start on a gamepad)
Continue, Return to the last light, What the forest taught (everything she has learned), Restart chapter (asks first), Settings (sound, full screen, controls), Main menu.
The game also pauses by itself when another window comes in front.

## Saving
Each light saves. `user://journey.cfg` holds each chapter separately and which chapter comes next.

## Test
```bash
godot --headless --fixed-fps 60 --path game -s res://tests/menus.gd
```

## The title song: "The Last Flower"
Written for this game in `art/studio/theme.py`: a close, unhurried nylon guitar with paired strings and much silence, then a bamboo flute and a soft drum, then the guitar alone. 2 min 54 s, and it loops. The instruments are built from physics in `art/studio/strings.py`; nothing is sampled.

| | |
|---|---|
| The wish | the feeling of the guitar in The Last of Us, with a Gondi touch. The mood only: no melody of that game is used |
| The Gondi touch | bamboo flute, and drums modelled on the mandar and timki, which sources name for Gond Karma and Saila dancing |
| Left out on purpose | the **bana**. Pardhan Gonds play it to call Bada Dev, so it is not imitated here |
| **[REVIEW]** | the rhythm and tune are invented, not a Karma or Saila song. A Gond flute or mandar player, paid and credited, would make it true |

Sources: [The Pardhan people of Dindori](https://www2.oberlin.edu/faculty/rknight/pardhan.htm), [Karma and Saila at the tribal museum](https://www.dailypioneer.com/2021/state-editions/kabir-gayaki--tribal-dance-performed-at-mpstm.html), [Jangarh Kalam, Udayan Vajpeyi](https://andershus.fr/articles/Jangarh%20Kalam%20-%20Udyan%20Vajpeyi.pdf).
