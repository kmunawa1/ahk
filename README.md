# ahk

AutoHotkey v2 script for Visage PACS reading workstations. Installed copies update
themselves from GitHub Pages: https://kmunawa1.github.io/ahk/

## One-time install on a workstation

1. AutoHotkey v2 must be installed.
2. Save `main.ahk` as `Visage.ahk` in a permanent local folder (not Downloads, not email).
3. Run it once. It adds itself to Startup.
4. Exit and delete any old dated copies (`Visage_*.ahk`).
5. Enter the password the first time a login asks for it. It is stored only on that computer.

Updates: checked at launch and every 4 hours, installed when the computer is idle.
Ctrl+Alt+U checks right away.
