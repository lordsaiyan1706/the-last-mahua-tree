# Opening and menus

## The opening (about 37 seconds)
One unbroken shot inside the real first chapter, not a film file (`game/src/opening.gd`):
1. The Mahua in full bloom. *"The great Mahua had bloomed for longer than anyone could remember."*
2. Colour, leaves and flowers leave it. A deer runs. *"Then, one morning, it stopped."*
3. *"Its last petal went looking for someone."* It flies back over everything the player is about to cross.
4. It comes down to the girl's hand. The title appears and the player has control, with no cut.

Space, E or Esc skips it. It plays for a new journey and from **Chapters, Watch the opening**. The three lines are mine, from the story
outline in the design document: **[REVIEW]**.

## Title screen
Continue (when a journey exists), New journey (asks first if one exists), Chapters, Settings, Leave.
Both chapters are open to everyone while the game is in development.

## Pause (Esc, or Start on a gamepad)
Continue, Return to the last light, Restart chapter (asks first), Settings (sound, full screen, controls), Main menu.
The game also pauses by itself when another window comes in front.

## Saving
Each light saves. `user://journey.cfg` holds each chapter separately and which chapter comes next.

## Test
```bash
godot --headless --fixed-fps 60 --path game -s res://tests/menus.gd
```
