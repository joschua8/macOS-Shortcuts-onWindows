# macOS Shortcuts on Windows

Use your Mac muscle memory on Windows. This [AutoHotkey v2](https://www.autohotkey.com) script turns the Windows key into a real **Cmd** key and Alt into **Option**, so `Cmd+C`, `Cmd+L`, `Cmd+T`, `Cmd+Q`, `Cmd+Tab`, `Option+←` and friends behave like on macOS, in every application.

Unlike most similar scripts, it also handles `Cmd+L` (focus the address bar). Normally Windows reserves `Win+L` for locking the screen and no script can override it.

## How it works

1. **Driver-level remap.** The installer adds a Windows [Scancode Map](https://learn.microsoft.com/en-us/windows-hardware/drivers/hid/keyboard-and-mouse-class-drivers#scan-code-mapper-for-keyboards) that makes the left Windows key report as `F13` and the right one as `F14`. Windows never sees a Windows key, so it can no longer hijack combinations like `Win+L`.
2. **AutoHotkey script.** `MacShortcuts.ahk` treats `F13`/`F14` as Cmd and translates every Cmd combination into its Windows equivalent (mostly `Ctrl+…`).
3. **Autostart.** A scheduled task starts the script with elevated rights at logon, so the shortcuts also work in admin windows without a UAC prompt each time.

Tapping Cmd on its own still opens the Start menu.

## Installation

1. Download or clone this repository.
2. Double-click **`install.cmd`** and accept the admin prompt.
   - Installs AutoHotkey v2 via `winget` if it is missing.
   - Copies the script to `%LOCALAPPDATA%\MacShortcuts`.
   - Registers the `MacShortcuts` scheduled task and starts it.
   - Adds the key remap (an existing Scancode Map is never overwritten).
3. **Restart your PC.** The key remap only takes effect after a reboot.

## Uninstall

Double-click **`uninstall.cmd`**, then restart. It stops the script, removes the scheduled task, the installed files and the key remap.

> ⚠️ While the remap is installed, the Cmd/Windows key only works when the script is running. Use the uninstaller to get the plain Windows key back.

## Shortcuts

### Cmd (Windows key)

| Shortcut | Action |
|---|---|
| `Cmd` (tap alone) | Start menu |
| `Cmd + any letter/digit/punctuation` | `Ctrl + same key` (copy, paste, address bar, new tab, save, find, zoom, …) |
| `Cmd + Shift + key` | `Ctrl + Shift + key` |
| `Cmd + Shift + Z` | Redo (`Ctrl+Y`) |
| `Cmd + Q` | Quit app (`Alt+F4`, ignored on the desktop) |
| `Cmd + H` / `Cmd + M` | Minimize window |
| `Cmd + Tab` / `Cmd + Shift + Tab` | App switcher |
| `Cmd + Space` | Start menu search (Spotlight) |
| `Cmd + ←` / `→` | Start / end of line (with Shift: select) |
| `Cmd + ↑` / `↓` | Start / end of document (with Shift: select) |
| `Cmd + Backspace` | Delete to start of line |
| `Cmd + [` / `]` | Browser back / forward (German layout: `Cmd+Ü` / `Cmd+Ä`) |
| `Cmd + Shift + [` / `]` | Previous / next tab |
| `Cmd + Option + ←` / `→` | Previous / next tab |
| `Cmd + Option + I` / `J` / `C` | Browser developer tools / console / inspect element |
| `Cmd + Option + Esc` | Task Manager (Force Quit) |
| `Cmd + Option + Space` | Open File Explorer (Finder) |
| `Cmd + Shift + 3` | Full-screen screenshot (saved to *Pictures\Screenshots*) |
| `Cmd + Shift + 4` | Screenshot of a region (Snipping Tool) |
| `Cmd + Shift + 5` | Screen recording (Snipping Tool) |
| `Ctrl + Cmd + Q` | Lock screen |
| `Ctrl + Cmd + F` | Full screen (`F11`) |
| `Ctrl + Cmd + Space` | Emoji picker |
| `Ctrl + Cmd + ←` / `→` | Switch virtual desktop |

### Option (Alt)

| Shortcut | Action |
|---|---|
| `Option + ←` / `→` | Move by word (with Shift: select) |
| `Option + Backspace` / `Delete` | Delete word |

### App-specific

| Where | Shortcut | Action |
|---|---|---|
| File Explorer / Desktop | `Cmd + Backspace` | Move to Recycle Bin |
| File Explorer | `Cmd + ↑` / `Cmd + ↓` | Parent folder / open |
| Terminals (Windows Terminal, console, mintty) | `Cmd + C` / `V` / `T` / `W` / `F` / `N` | `Ctrl+Shift+…` (copy without sending Ctrl+C) |

### Original Windows shortcuts

All original `Win + key` shortcuts are still available as **`Ctrl + Alt + Cmd + key`**, for example `+E` (Explorer), `+R` (Run), `+D` (desktop), `+V` (clipboard history) and the arrow keys (window snapping).

## Pause

Press **`Ctrl + Alt + Esc`** or use the tray icon menu to pause the script, for example for gaming. While paused, Cmd acts like a normal Windows key. The tray menu also has a *key history* entry for troubleshooting.

## Notes

- Tested with Windows 11 and AutoHotkey v2.0.
- Built for a keyboard where Cmd sits on the Windows key, such as a Mac keyboard used on Windows. On a standard PC keyboard, Alt is next to the space bar instead.
- Comments inside the script are in German.

## License

[MIT](LICENSE)
