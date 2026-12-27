# The public demo and the trailer

![Last frame of the trailer](../art/concepts/trailer/poster.webp)

## The demo
The opening and all of Chapter 1, then a thank-you screen with what was found. Mac (Apple and Intel), Windows, Linux. Built by:
```bash
sh release/build_demo.sh
```
- Later chapters are **not in the files**, and neither is Baghdev's drawing.
- It keeps its own save (`demo.cfg`), so it never touches a real journey.
- To try it inside Godot: `MAHUA_DEMO=1 godot --path game`

### Before strangers get it
| | Why |
|---|---|
| **The village and its wall paintings in the opening** | still waiting for your corrections **[REVIEW]** |
| The wisdom line "What is held too tightly cannot fly." | mine, not a Gond proverb **[REVIEW]** |
| Play it on a real Mac and a real Windows computer | only the Linux version has been run, on a machine without a graphics card or sound |
| Apple and Windows warnings on first start | the demo is not signed. Removing the Mac warning needs Apple's paid developer programme |

## The trailer
Every picture is the running game, played by the automated player, with words hidden. Music: `art/studio/trailer_music.py`. Cut: `art/studio/trailer.py`.
It also shows Chapters 2, 3 and 4, which are not in the demo. The village is left out until you have corrected it.
