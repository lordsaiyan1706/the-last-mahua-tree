# Android

The whole game, for phones with a 64-bit ARM chip (nearly all since 2017) and Android 7 or newer.

## Playing with thumbs
| | |
|---|---|
| Left half of the glass | put the thumb down anywhere and lean |
| A | jump; hold it in the air to glide |
| X | touch; it appears only where there is something to touch |
| B, RB, Y | strike, rush, light or remember; each appears once she has learned it |
| Top right corner, or the phone's back button | pause |

## Building it
Needs Godot's export templates, the Android SDK (build-tools 35, platform 35), Java 17 or newer, and a signing key, all set in Godot under *Editor Settings, Export, Android*.
```bash
godot --headless --path game --export-debug "Android" export/TheLastMahuaTree.apk
```
The APK is not kept in the repository (about 170 MB). It is signed with a throwaway debug key: good for testing, **not for the Play Store**. That needs a release key only you hold, and an app bundle (AAB).

## Tested, and not
Finger events are tested automatically (`game/tests/touch.gd`). **It has never run on a real phone.** Speed, heat, sound and how the buttons feel are unknown until you try it. If it is slow: Settings, Graphics, Quality, low.

**Before sending a build:** make a release build for the desktop with the same `exclude_filter` and start it. The editor finds files that a build has left out, so only a build shows what is missing.

## Long screens
Phones are often 20:9. They never see wider than a 16:9 computer does: the picture comes closer until the glass is full, and in play a phone comes 15% closer still (`closer()` and `_nearness()` in `game/src/world.gd`). Two places keep more height, because what matters there is tall: the Watcher's field in Chapter 5 and the three trials in Chapter 6. Cinematics and the title follow the same rule, with thinner bars and a soft dusk behind the words.

## Two versions on one phone
The preset *Android beside* builds the same game as a separate app, "Mahua Painted" (`game.lastmahuatree.painted`). It installs next to the normal one, with its own saves, so two versions can be compared. The normal preset, *Android*, updates the normal app.
