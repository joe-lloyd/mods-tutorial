# Game Modding Curriculum

Personal learning track for UI/HUD modding in **Elden Ring**, **Resident Evil 2 Remake**, **Resident Evil 3 Remake**, and **Resident Evil Requiem**. Focus: building new or modified UI elements (HUDs, trackers, overlays). No 3D model / asset replacement yet.

## End Goals

1. **Elden Ring** — a WeakAuras-style buff/debuff tracker rendered near the screen center. Tracks selected status effects (Golden Vow, Flame Grant Me Strength, scarlet rot buildup, frostbite, etc.) with icons + duration bars.
2. **RE2R / RE3R / RE Requiem** — custom HUD widgets (TBD). First milestone: a working ImGui overlay window driven by live game state (health, ammo, enemy info).

## Platform Reality Check

- Both engines run on Windows. Modding toolchains (REFramework, ModEngine2, MinHook, Cheat Engine, Visual Studio, MSVC) are Windows-native.
- This repo lives on macOS — use it for **writing**, **note-taking**, and **version control**. Run actual game tests on a Windows machine (dual boot, separate PC, or VM with GPU passthrough).
- Cross-compiling a Windows DLL from macOS is possible (clang + mingw-w64) but harder to debug. Recommend doing the C++ work on Windows once you reach that lesson.

## Safety Rules (read before lesson 1)

- **Elden Ring is online and runs Easy Anti-Cheat (EAC).** Any injected DLL while online = permanent ban. Always launch the modded game **offline** through ModEngine2's launcher or Seamless Co-op's launcher. Never start the vanilla `eldenring.exe` while modded.
- RE Engine games (RE2R, RE3R, Requiem) have no EAC. REFramework is safe in single-player. Online co-op modes (if present) — still disable mods.
- Back up save files before every session. Save corruption from a bad memory read is real.
- Treat every memory address as version-specific. A game patch can move every pointer. Use pattern scanning (AOB) when you graduate beyond Cheat Engine.

## Curriculum Order

| # | Folder | What you learn | Why this order |
| --- | --- | --- | --- |
| 0 | `00-foundations/` | ImGui mental model, process memory, pointers, AOB scanning, EAC rules | Concepts shared by both targets. Read once, reference forever. |
| 1 | `01-re-engine-reframework/` | Lua scripting inside REFramework, ImGui windows, reading RE Engine objects, building a custom HUD | Fastest feedback loop. Hot-reload Lua, no compiler. Builds ImGui muscle memory. |
| 2 | `02-elden-ring-overlay/` | C++ DLL, MinHook, D3D11 Present hook, ImGui injection, pattern scanning, buff array parsing, final WeakAuras-style tracker | Hardest path. Do this after REFramework or you'll burn out. |

Each lesson folder contains a `lesson-NN-*.md` file with:

- **Goal** — what you'll have at the end.
- **Prereqs** — links to earlier lessons.
- **Steps** — numbered, do-it-now actions.
- **Checkpoint** — how you know it worked.
- **Exercises** — extensions to cement the skill.
- **Pitfalls** — common failure modes.

## Working Rhythm

- One lesson per session. Don't skip ahead — every later lesson assumes the earlier checkpoint passed.
- Keep a `notes.md` in each lesson folder. Write what broke and how you fixed it. Future-you will need it.
- Commit after every checkpoint. Mod work is fragile; git is your undo button.
- When stuck >30min: read the linked official docs, then ask in the relevant community Discord (links in `resources/communities.md`).

## Table of Contents

### Part 0 — Foundations

1. [Platform & Tools](00-foundations/01-platform-and-tools.md)
2. [ImGui Mental Model](00-foundations/02-imgui-mental-model.md)
3. [Memory, Pointers, AOB Scanning](00-foundations/03-memory-and-pointers.md)
4. [Safety, EAC, Bans](00-foundations/04-safety-eac-bans.md)

### Part 1 — RE Engine via REFramework

- [Track overview](01-re-engine-reframework/README.md)

1. [Install REFramework, first script](01-re-engine-reframework/lesson-01-install-reframework.md)
2. [Hello ImGui window](01-re-engine-reframework/lesson-02-hello-imgui-window.md)
3. [Find the player, read health](01-re-engine-reframework/lesson-03-find-player-via-scripting.md)
4. [Build a custom HUD widget](01-re-engine-reframework/lesson-04-build-custom-hud.md)
5. [Toggle, persist, hotkey](01-re-engine-reframework/lesson-05-toggleable-overlay.md)

### Part 2 — Elden Ring WeakAuras-style Overlay

- [Track overview](02-elden-ring-overlay/README.md)

1. [Cheat Engine recon](02-elden-ring-overlay/lesson-01-cheat-engine-recon.md)
2. [C++ DLL toolchain](02-elden-ring-overlay/lesson-02-cpp-dll-toolchain.md)
3. [MinHook + injection](02-elden-ring-overlay/lesson-03-minhook-and-injection.md)
4. [D3D11 Present hook](02-elden-ring-overlay/lesson-04-d3d11-present-hook.md)
5. [Render ImGui in-game](02-elden-ring-overlay/lesson-05-imgui-render.md)
6. [Pattern (AOB) scanning](02-elden-ring-overlay/lesson-06-pattern-scan-aob.md)
7. [Read the buff array](02-elden-ring-overlay/lesson-07-read-buff-array.md)
8. [Capstone: WeakAuras tracker](02-elden-ring-overlay/lesson-08-weakauras-tracker.md)

### Appendices

- [Reference docs](resources/docs.md)
- [Communities](resources/communities.md)

## Reading order

Every lesson has a `← Prev · ↑ Index · Next →` nav line near the top. Follow `Next →` end-to-end and you read the whole book linearly. `↑ Index` always returns here.

## Start

[Foundations 01 — Platform & Tools](00-foundations/01-platform-and-tools.md)
