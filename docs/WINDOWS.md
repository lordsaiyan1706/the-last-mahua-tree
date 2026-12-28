# The Windows version

`game/export_presets.cfg`, preset "Windows": the whole game in one file, 64-bit, with its icon and name. Windows 10 or 11.

```bash
godot --headless --path game --export-release "Windows" out/TheLastMahuaTree.exe
```

- Starts in full screen the first time; F11 or Alt+Enter switches, and Settings remembers it.
- Keyboard or controller. Saves are in `%APPDATA%\Godot\app_userdata\The Last Mahua Tree`.
- Needs Vulkan or Direct3D 12; without either Godot falls back to OpenGL.
- **Not signed:** Windows shows "Windows protected your PC" the first time. A signing certificate (paid) removes it. Steam does its own checking.
- Checked 28 Dec 2026 by running the real file under Wine on Linux with a software graphics card: title, opening, all scenes, keyboard, F11. **Not yet run on a real Windows computer**; its sound could not be checked, and Wine's old controller library (dinput8) had to be switched off there: an empty Godot program needs that too.
