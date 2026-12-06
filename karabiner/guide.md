# Karabiner (Hyper key)

**Not installed anymore:** Hammerspoon does this now ([hammerspoon/app_keys.lua](../hammerspoon/app_keys.lua)). The config stays here in case you go back: add `karabiner` to `TOOLS` in `setup.sh` and `cask "karabiner-elements"` to the Brewfile, then turn off the Caps Lock and Right ⌘ part of `app_keys.lua`.

`~/.config/karabiner` is linked to this folder. `karabiner.json` turns Caps Lock, and Right ⌘ with some letters, into Hyper (⌘⌥⌃⇧). Tapping either alone sends ⌘` (next window). What Hyper + a letter does is set in Hammerspoon ([hammerspoon/guide.md](../hammerspoon/guide.md)).

Everything is one rule in `karabiner.json` (`profiles` → `complex_modifications` → `rules` → `manipulators`), a list of key changes. The first one that matches a key press wins.

| Manipulator | Does |
|---|---|
| `caps_lock` | Caps Lock held = Hyper, alone = ⌘` |
| `right_command` | Right ⌘ alone = ⌘`, held = Right ⌘ |
| `b`, `t`, `v`, `f` with `right_command` | Right ⌘ + that letter = Hyper + the letter (the app keys in `hammerspoon/app_keys.lua`) |
| `s` with `right_command` | The same, for an app key set on one Mac only (`~/.config/hammerspoon/local.lua`). Not `c`: Right ⌘ + C stays Copy |
| `g` with `right_command`, and `g` with all four | Right ⌘ + G and Hyper G = Hyper B |

## Add a key

**Caps Lock + a letter:** nothing to do here, every letter is Hyper already. Give it an action in Hammerspoon.

**Right ⌘ + a new letter** (only the letters listed above work): add this to `manipulators`, next to the `f` one, with your letter in both `key_code`s (here `m`):

```js
{
  "from": { "key_code": "m", "modifiers": { "mandatory": ["right_command"] } },
  "to": [{ "key_code": "m", "modifiers": ["left_command", "left_control", "left_option", "left_shift"] }],
  "type": "basic"
},
```

Then add the letter to the rule's `description`.

**A letter that acts as another** (like G = B): both `from`s, Right ⌘ and Hyper, with the other letter in `to` (here K = B):

```js
{
  "from": { "key_code": "k", "modifiers": { "mandatory": ["right_command"] } },
  "to": [{ "key_code": "b", "modifiers": ["left_command", "left_control", "left_option", "left_shift"] }],
  "type": "basic"
},
{
  "from": { "key_code": "k", "modifiers": { "mandatory": ["command", "control", "option", "shift"] } },
  "to": [{ "key_code": "b", "modifiers": ["left_command", "left_control", "left_option", "left_shift"] }],
  "type": "basic"
},
```

**Any other change** (swap two keys, a function key): Karabiner-Elements → Settings → Simple Modifications. It saves into `karabiner.json`, so commit it like any edit.

Key names (`key_code`): Karabiner-EventViewer shows the name of each key you press.

## Apply and check

**Apply:** Karabiner reloads `karabiner.json` as soon as it's saved. A typo makes it ignore the file: Karabiner-Elements → Log shows why.

**Check:** `./setup.sh --check` (the JSON parses), then press the keys in Karabiner-EventViewer: Hyper shows as `left_command`, `left_control`, `left_option`, `left_shift` plus the letter.
