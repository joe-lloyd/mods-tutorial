# Foundations 01 — Platform & Tools

[← Index](../README.md) · [↑ Index](../README.md) · [Next: ImGui Mental Model →](02-imgui-mental-model.md)

## Goal

Have a working Windows modding environment with all baseline tools installed and verified. By the end you can launch each target game, attach a debugger or memory inspector, and confirm you can read live values.

## Prereqs

- Windows 10 or 11 machine (or dual-boot/VM). 16 GB RAM minimum, GPU strong enough to run Elden Ring at 60 fps so frame hooks are stable.
- Steam copies of: Elden Ring, Resident Evil 2 Remake, Resident Evil 3 Remake, Resident Evil Requiem.
- Admin rights on the Windows account (needed for DLL injection later).

## Tools to install

### Universal

| Tool | Purpose | Source |
| --- | --- | --- |
| 7-Zip | Unpacks every mod archive | 7-zip.org |
| Notepad++ or VS Code | Editing INI/Lua/JSON configs | code.visualstudio.com |
| Git for Windows | Version control of your mod folders | git-scm.com |
| Cheat Engine 7.5+ | Memory inspection, value scanning, struct dissection | cheatengine.org |
| Process Hacker / System Informer | Inspect loaded DLLs, threads, handles | systeminformer.sourceforge.io |
| HxD | Hex editor for binary inspection | mh-nexus.de/en/hxd |

### Resident Evil (RE Engine)

| Tool | Purpose |
| --- | --- |
| REFramework | Lua scripting + ImGui overlay host. The whole RE half of this course runs inside it. |
| Fluffy Mod Manager 5000 | Optional, manages drag-drop mods for RE games |

REFramework is per-game. Download the build matching the executable name: `re2.exe`, `re3.exe`, `reRequiem.exe` (or whatever Requiem ships with — check the REFramework releases page when you reach Lesson 1).

### Elden Ring

| Tool | Purpose |
| --- | --- |
| ModEngine2 | Safe loader; injects mods without touching the EAC-protected exe |
| Seamless Co-op | Separate launcher; also routes around EAC. You only need this if you ever want online play with mods, otherwise ModEngine2 is enough |
| Visual Studio 2022 Community (Desktop C++ workload) | Build the DLL you'll write |
| Windows SDK + DirectX headers | D3D11 hooking |
| MinHook | Function-hooking library; you'll link this into your DLL |
| Dear ImGui (docking branch) | The UI library that draws your overlay |
| x64dbg | Disassembler/debugger for when pattern scans break |
| ERR Param Editor / Yapped Rune Bear | Read game param tables to map status IDs to names. Reference only — you won't write to params. |

## Steps

1. Install everything in the **Universal** table.
2. Launch each game once vanilla. Confirm it runs, alt-tab back. Make a manual save in each and copy the save folder somewhere safe (`%APPDATA%\\EldenRing\\`, `%APPDATA%\\re2`, etc.).
3. Install REFramework for **RE2R only** for now. Drop `dinput8.dll` next to `re2.exe`. Launch RE2R, press `Insert`. If the REFramework menu opens, you're done.
4. Install ModEngine2. Extract to a folder like `C:\\Modding\\ModEngine2\\`. Open `config_eldenring.toml`, leave defaults. Run `launchmod_eldenring.bat`. Game should boot in offline mode. Verify by checking the multiplayer menu shows you offline.
5. Install Visual Studio 2022 with "Desktop development with C++" workload. Reboot if it asks.
6. Open Cheat Engine, attach to RE2R while it's running, search for your current health value. Take the hit, narrow the result. You should land on one address. Write that address in your `notes.md` — it's throwaway, but the exercise proves the toolchain works.

## Checkpoint

- [ ] All tools installed
- [ ] All four games boot vanilla
- [ ] REFramework menu opens in RE2R
- [ ] ModEngine2 launches Elden Ring offline
- [ ] You can find a live value in Cheat Engine

## Exercises

1. In Cheat Engine, find the **ammo count** for the handgun in RE2R. Save it as a cheat table.
2. In RE2R, with REFramework open, browse `Object Explorer` → `app.ropeway.PlayerManager`. Just navigate. Don't change anything.
3. Watch ModEngine2's console output while Elden Ring loads. Note which DLLs it lists. Look up two of them.

## Pitfalls

- **Steam overlay conflicts** with some DLL injectors. If a hook crashes the game, disable Steam overlay for that title and retry.
- **EAC update** — Elden Ring re-enables EAC after every patch. Always re-run ModEngine2 from its launcher, never from the Steam play button.
- **Windows Defender** flags Cheat Engine and any injector DLL. Add your modding folder to Defender exclusions; do not disable Defender globally.
- **REFramework version drift** — when a game patches, REFramework may break for a few days. Pin the game branch (`-betadepot`) on Steam if mid-project.

## Next

[02-imgui-mental-model.md](02-imgui-mental-model.md)
