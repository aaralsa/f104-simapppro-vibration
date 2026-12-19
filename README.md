# F-104 Starfighter — WinWing Vibration Support

Adds the **F-104** (Aerges' Starfighter, flyable as the F-104G) to WinWing
SimAppPro's vibration system for DCS World. WinWing doesn't support it yet,
so it doesn't appear in SimAppPro. The setup is small and fully reversible.

> Fan project — not affiliated with WinWing or Aerges, and no WinWing or
> Aerges files are included. Everything is set up from files already in
> **your own** installation.

## Install

1. Click the green **Code** button (top of this page) → **Download ZIP**, and
   extract it anywhere.
2. Double-click **`install.bat`**.
   - If Windows shows a blue "Windows protected your PC" box, click
     **More info → Run anyway** (it appears for any unsigned download).
   - The script first shows you a summary of what it will change and waits
     for you to press Enter.
   - Windows will then show an administrator (UAC) prompt — that's needed to
     edit one SimAppPro file inside Program Files. A backup of that file is
     made automatically first.
3. SimAppPro restarts by itself. Select **DCS** on the vibration page — the
   **F-104** tile is now in the aircraft row.

Prefer a terminal? `powershell -ExecutionPolicy Bypass -File .\install.ps1`
from the extracted folder does the same thing.

Want more buffet, earlier? Switch your device to **Advanced** in SimAppPro
and drag the curves around in the built-in editor.

## Is this safe?

Healthy question — random scripts from the internet *should* make you pause.
Here's exactly what's going on, and how to check it yourself:

- **The script is ~140 lines and open for you to read.** Right-click
  `install.ps1` → **Edit** opens it in Notepad. Every step is commented in
  plain English.
- **It downloads nothing and sends nothing.** No internet access, no
  telemetry, no accounts. It only copies files that are already on your PC.
- **It doesn't touch DCS or your F-104 module at all.** All changes are on
  the SimAppPro side.
- **The one real change** is adding "F-104" to the aircraft list inside a
  SimAppPro file (`app.asar`). The original is saved as `app.asar.bak` right
  next to it before anything is modified. (Technical note: the entry it
  replaces, `"MiG-29G":["MiG-29G"]`, is keyed on a module folder name that DCS
  installs don't have — the MiG-29G is reached through the separate Flaming
  Cliffs entry, which is untouched.)
- **Why the admin prompt?** That one file lives in `C:\Program Files (x86)`,
  which Windows protects. That's the only reason.
- **Why does Windows warn me about the script?** Windows shows a warning for
  *any* PowerShell script that isn't digitally signed by a company. Hobby
  projects like this one aren't signed — the warning is about the signature,
  not the contents.

## Undo / uninstall

Everything is reversible in two minutes:

1. Close SimAppPro. In `C:\Program Files (x86)\SimAppPro\resources\`, delete
   `app.asar` and rename `app.asar.bak` back to `app.asar`.
2. Delete the `F-104G` folder in:
   - `C:\Program Files (x86)\SimAppPro\resources\app.asar.unpacked\Events\DynamicVibrationMotor\DCS\`
   - `%APPDATA%\SimAppPro\ShakeEffect\default\DCS\` and `...\active\DCS\`

## Good to know

- **SimAppPro updates undo this** (updates replace the files we change). Fix:
  run `install.bat` again — takes 30 seconds. Any curves you tuned yourself
  are kept safe in `%APPDATA%` and survive both updates and re-installs.
- It works alongside the F-14B(U) and F-100D installers — each one uses a
  different slot in the aircraft list, so all three can be installed together.
- If WinWing ships official F-104 support one day, the installer notices
  and steps aside automatically.
- Flying these too? Same treatment here:
  [f14bu-simapppro-vibration](https://github.com/aaralsa/f14bu-simapppro-vibration) and
  [f100d-simapppro-vibration](https://github.com/aaralsa/f100d-simapppro-vibration).

## Credits

- Research and testing: aaralsa
- Reverse engineering done with Claude (Anthropic)
- Thanks to Aerges for the Starfighter and WinWing for hardware that shakes

*Curious how it all works under the hood? See
[TECHNICAL.md](https://github.com/aaralsa/f100d-simapppro-vibration/blob/main/TECHNICAL.md)
in the F-100D repo for the full write-up of SimAppPro's vibration internals —
everything there applies here too, except the F-104 needs no detection stub
(its module folder already sits where SimAppPro scans).*
