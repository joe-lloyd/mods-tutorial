# Track 2 — Elden Ring WeakAuras-style Buff/Debuff Overlay

The capstone. A C++ DLL injected into Elden Ring (offline only via ModEngine2) that hooks D3D11's `Present` and draws an ImGui overlay near screen center showing tracked buffs, debuffs, and status buildups.

## What you're building, end state

- A DLL (`buff_tracker.dll`) loaded by ModEngine2.
- The DLL hooks `IDXGISwapChain::Present` to inject ImGui rendering.
- Every frame it walks Elden Ring's `WorldChrMan` → `PlayerIns` → `SpEffectManager` and reads the array of active status effects.
- It looks each SpEffect ID up in a static table (`buffs.json`) that maps IDs to icon paths, names, and "duration vs buildup" semantics.
- The user sees a row/grid of icons with timer rings near screen center, with an in-game config panel to choose which IDs to track.

## Why this is hard

You're doing reverse engineering + C++ Windows DLLs + DirectX hooking + ImGui rendering + game-specific data parsing simultaneously. Expect to be stuck. The lessons split the work into small, individually-verifiable steps.

## Lessons

1. [Cheat Engine recon — find the SpEffect array](lesson-01-cheat-engine-recon.md)
2. [C++ DLL toolchain + DllMain skeleton](lesson-02-cpp-dll-toolchain.md)
3. [MinHook + ModEngine2 injection](lesson-03-minhook-and-injection.md)
4. [D3D11 Present hook](lesson-04-d3d11-present-hook.md)
5. [Render ImGui from inside the hook](lesson-05-imgui-render.md)
6. [Pattern (AOB) scanning for stable globals](lesson-06-pattern-scan-aob.md)
7. [Read the live buff/debuff array](lesson-07-read-buff-array.md)
8. [Final: configurable WeakAuras-style tracker](lesson-08-weakauras-tracker.md)

## Hard rule

Every step in this track is **offline only**. Never launch via Steam. Always via `launchmod_eldenring.bat`. See [../00-foundations/04-safety-eac-bans.md](../00-foundations/04-safety-eac-bans.md).

## References you'll lean on

- `soulsmods` GitHub org — open-source ModEngine2, paramdex, and tooling.
- `Paramdex` — JSON-ish descriptions of every param table including SpEffect IDs.
- `EldenRingTool` & `ERR` source on GitHub — examples of how others structure offset tables.
- Praydog's REFramework source (C++) — model for clean DLL + ImGui + hooks even though it targets RE Engine.
