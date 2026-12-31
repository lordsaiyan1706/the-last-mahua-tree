# Light and shadow

0.50, 31 Dec 2026. `game/src/light.gd`, `shaders/depth.gdshader`, `mist`, `vignette`, `gaze`. The paint, the places and the characters are the same; what changed is how light falls on them.

## What was wrong
Every level was looked at from beginning to end. The painting was good, but almost everything had the same milky middle value: the earth, a third of the picture, was as bright as the way she walks, and lamps glowed without lighting anything.

## Three rules
| | |
|---|---|
| **What shines, lights** | every lamp, pool of sun, carried firefly, moonbeam and the Watcher's eye is painted into one small picture (320 by 180) of what the camera sees. All paint and all mist look it up once. A hundred lights cost as much as one |
| **Shadow has the colour of its place** | only the darks move; what is light stays light. Umber in Chapter 1, river green in 2, bamboo green in 3, blue nights in 4, cold stone in 5, the red dark inside the tree in 6 (`PLACES` in light.gd). Where it is dark already they stay open, so that a storm can be seen on a telephone |
| **The eye stays with her** | the earth sinks into shadow below the way. Not under water, not in a scene, not when the camera shows her something |

## The Watcher
Its light is a shaft with dust drifting in it (`gaze.gdshader`), soft at the edges and as wide as the danger is. It lights the ground, the plants, the mist and her; the pillars she can hide behind throw a shadow away from it. A thin veil of it lies in front of the huts too, for where it looks must be plain to see. It grows red as it notices her. In a memory it takes light away. What it does, how it moves and how it is painted were not touched.

## For new places
Nothing to do: lamps are found. A level with other lights has a function `lights()` (chapter4.gd, garden.gd). A painting that would end in a straight line: `crest` (top), `sink` (foot), `flank` (sides) of the depth shader.

## Cost
Measured on one machine without a graphics card, against 0.49: Chapters 1 and 5 are 12 to 17% faster, Chapter 3 6 to 8% slower. The light was paid for by no longer asking still things about the wind, and by skipping the empty part of every picture. **Not measured on a telephone.**

## Left as it was, because it is good
The paintings, the characters, wildlife and wind, the camera, the menus and the signs on the screen.
