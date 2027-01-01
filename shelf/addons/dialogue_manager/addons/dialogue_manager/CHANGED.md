# Changed by us

This is Dialogue Manager 4.3.0 by Nathan Hoad and contributors (MIT, see LICENSE), from https://github.com/nathanhoad/godot_dialogue_manager at 48d7f71bb4607bbba5a04ec5303ccc2713d8f9cf.

- `settings.gd`, line 184: `check_for_updates = false` instead of `true`. As it came, it asked GitHub for a new version by itself at every start of the editor, also in every import without a screen. Who wants that can switch it on again in the window of the add-on.
- Left out: all `*.cs` files and the three scenes that only C# games use (`ExampleBalloon.tscn`, `SmallExampleBalloon.tscn`, `DialogueLabel.tscn` with capital letters).

Everything else is as it came.
