# Reference Docs

Bookmark these.

## Dear ImGui

- Header file is the reference: `imgui.h` in the [repo](https://github.com/ocornut/imgui).
- `imgui_demo.cpp` — show-every-widget demo. Read it; it teaches more than the wiki.
- [FAQ in the wiki](https://github.com/ocornut/imgui/wiki/FAQ) — read the "About IDs" section before doing anything in a loop.

## REFramework

- [REFramework wiki](https://cursey.github.io/reframework-book/) — Lua API reference, scripting examples.
- [Source on GitHub](https://github.com/praydog/REFramework) — when the docs are vague, read `ScriptUtility.cpp` and `APIProxy`.

## Elden Ring & FromSoftware

- [soulsmods/ModEngine2](https://github.com/soulsmods/ModEngine2) — README is the launcher's truth.
- [soulsmods/Paramdex](https://github.com/soulsmods/Paramdex) — every param table's row definitions for every Souls game, including SpEffect rows for Elden Ring.
- [ERR / EldenRingReforged](https://github.com/clayamore/ERR) — large mod codebase; useful to read for how others structure patterns and offsets.
- [Witchy BND](https://github.com/ividyon/WitchyBND) — pack/unpack FromSoftware archives if you ever go beyond UI.

## D3D11 / DXGI

- [Microsoft docs for IDXGISwapChain](https://learn.microsoft.com/en-us/windows/win32/api/dxgi/nn-dxgi-idxgiswapchain) — Present and ResizeBuffers contracts you must honor.
- [d3d11 sample tutorials](https://learn.microsoft.com/en-us/windows/win32/direct3d11/dx-graphics-overviews) — only needed when textures/shaders enter the picture.

## MinHook

- [TsudaKageyu/minhook](https://github.com/TsudaKageyu/minhook) — README has the entire API. ~10 functions total.

## Reverse engineering

- Cheat Engine's own tutorial (built-in, `Help → Tutorial`).
- [x64dbg user manual](https://help.x64dbg.com/en/latest/).
- [Sample patterns search & masking](https://github.com/learn-more/findpattern-bench) — bench of community pattern scanners; pick one you understand if mine in Lesson 06 doesn't suit you.

## C++ / build

- [CMake docs](https://cmake.org/cmake/help/latest/) — index by target_link_libraries, add_library.
- [Microsoft C++ runtime distribution](https://learn.microsoft.com/en-us/cpp/windows/redistributing-visual-cpp-files) — only relevant if you ship to others.
