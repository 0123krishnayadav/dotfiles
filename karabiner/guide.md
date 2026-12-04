# Karabiner (Hyper key)

`~/.config/karabiner` is linked to this folder. `karabiner.json` turns Caps Lock, and Right ⌘ with some letters, into Hyper (⌘⌥⌃⇧). Tapping either alone sends ⌘` (next window). What Hyper + a letter does is set in Hammerspoon ([hammerspoon/guide.md](../hammerspoon/guide.md)).

**Caps Lock + any letter** is Hyper already: nothing to change here.

**Right ⌘ + a new letter:** copy the rule for `f` (`"key_code": "f"` under `right_command`) in `karabiner.json`, change the letter in both places, and add it to the rule's description.

**Apply:** Karabiner reloads `karabiner.json` as soon as it's saved. Changes made in the Karabiner app are saved into this file too.

**Check:** Karabiner-EventViewer shows what each key sends.
