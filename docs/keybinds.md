# Keybinds

All of these are global KDE shortcuts unless noted. The plasma-manager set
lives in `home/configs/sharedPlasma.nix`; the ydotool ones in
`home/configs/ydotoolShortcuts.nix`; the terminal one in
`home/homeModules/wezterm.nix`.

| Shortcut | Action | Defined in |
|---|---|---|
| `Meta+F1` | launch WezTerm | `wezterm.nix` |
| `Meta+S` | application launcher | `sharedPlasma.nix` |
| `Meta+Up` | maximize window | `sharedPlasma.nix` |
| `Shift+Alt+F4` | close window | `sharedPlasma.nix` |
| `Ctrl+Shift+Esc` | Mission Center | `sharedPlasma.nix` |
| `Meta+Ctrl+Up` | move mouse up (100 px) | `ydotoolShortcuts.nix` |
| `Meta+Ctrl+Down` | move mouse down (100 px) | `ydotoolShortcuts.nix` |
| `Meta+Ctrl+Left` | move mouse left (100 px) | `ydotoolShortcuts.nix` |
| `Meta+Ctrl+Right` | move mouse right (100 px) | `ydotoolShortcuts.nix` |
| `Meta+Ctrl+Shift+Up/Down/Left/Right` | move mouse 10 px | `ydotoolShortcuts.nix` |
| `Print` | left click | `ydotoolShortcuts.nix` |
| `Menu` | right click | `ydotoolShortcuts.nix` |

Notes:

- The ydotool binds execute the `ydotool` binary; `modules/ydotool.nix` enables
  the daemon and puts the user in the `ydotool`/`uinput` groups. A fresh login
  is needed after the groups change.
- `Meta+F1` is the terminal; KDE's `Switch to Desktop 1` was moved back to
  `Ctrl+F1` because the two collided.
- KDE's own defaults stay in place (e.g. `Meta+1` = activate task-manager
  entry 1).
- Remaps in `modules/evremap.nix`: `LeftAlt+LeftCtrl` → `RightAlt`,
  `Meta+LeftCtrl` → `Alt+LeftCtrl`, on the internal keyboard.
