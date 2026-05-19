# ER Lesson 03 — MinHook + Inject Via ModEngine2

## Goal

Get your DLL loaded into a live (offline) Elden Ring process, with [MinHook](https://github.com/TsudaKageyu/minhook) initialized. Hook one trivial Windows API (`MessageBoxA`) to prove hooking works inside the game's address space.

## Prereqs

- Lesson 02 checkpoint.

## Concepts

**MinHook** is a tiny library for inline x64 function hooking. You give it a target function address and a replacement, it overwrites the prologue with a jmp and returns you a trampoline so you can still call the original. It's the standard hook engine for most game mods because it's small, license-friendly (BSD), and stable on x64.

**ModEngine2** loads your DLL by inspecting `config_eldenring.toml` for an `external_dlls` list. It uses a tested side-loading method that EAC's offline path doesn't trip on.

## Steps

1. Clone MinHook somewhere reusable:

   ```bat
   git clone https://github.com/TsudaKageyu/minhook.git C:\Modding\libs\minhook
   ```

2. Update your `CMakeLists.txt`:

   ```cmake
   add_subdirectory(C:/Modding/libs/minhook minhook_build)
   target_link_libraries(buff_tracker PRIVATE minhook)
   ```

3. Add a thread spawn in `DllMain` (`DLL_PROCESS_ATTACH`):

   ```cpp
   CreateThread(nullptr, 0, [](LPVOID) -> DWORD {
       Sleep(2000); // let the game finish its own init
       buff::run_init();
       return 0;
   }, nullptr, 0, nullptr);
   ```

4. Add `src/init.cpp` with a MinHook smoke test:

   ```cpp
   #include "../include/log.hpp"
   #include <windows.h>
   #include <MinHook.h>

   using MessageBoxA_t = int(WINAPI*)(HWND, LPCSTR, LPCSTR, UINT);
   static MessageBoxA_t orig_MessageBoxA = nullptr;

   static int WINAPI hk_MessageBoxA(HWND h, LPCSTR text, LPCSTR caption, UINT flags) {
       buff::log("MessageBoxA called — hook works");
       return orig_MessageBoxA(h, text, caption, flags);
   }

   namespace buff {
       void run_init() {
           if (MH_Initialize() != MH_OK) { log("MH_Initialize failed"); return; }
           if (MH_CreateHookApi(L"user32", "MessageBoxA",
                                (LPVOID)&hk_MessageBoxA,
                                (LPVOID*)&orig_MessageBoxA) != MH_OK) {
               log("MH_CreateHookApi failed");
               return;
           }
           if (MH_EnableHook(MH_ALL_HOOKS) != MH_OK) {
               log("MH_EnableHook failed");
               return;
           }
           log("MinHook initialized + MessageBoxA hooked");

           MessageBoxA(nullptr, "test", "buff_tracker", MB_OK);
       }
   }
   ```

   Declare `void buff::run_init();` in `log.hpp` or a new header.

5. Build Release x64. Copy `build/Release/buff_tracker.dll` into your ModEngine2 mod folder, e.g. `ModEngine2/mods/buff_tracker.dll`.

6. Edit `config_eldenring.toml`. Find the `[extension.mod_loader]` section. Add:

   ```toml
   [[extension.mod_loader.load_external_dll]]
   path = "mods/buff_tracker.dll"
   optional = false
   ```

7. Run `launchmod_eldenring.bat`. Game should boot, after 2s a `test` MessageBox appears proving the hook fired. Check `%TEMP%\buff_tracker.log` for `MinHook initialized + MessageBoxA hooked`.

## Checkpoint

- [ ] `buff_tracker.dll` loads under Elden Ring (visible in Process Hacker → `eldenring.exe` → Modules).
- [ ] Log file shows MinHook init line.
- [ ] MessageBox appears once.
- [ ] Game continues running after closing the box.

## Exercises

1. Replace the `Sleep(2000)` with a check that loops until `GetModuleHandleA("d3d11.dll")` returns non-null — that's a robust "game is initialized" signal.
2. Add `MH_RemoveHook` + `MH_Uninitialize` in `DLL_PROCESS_DETACH`.
3. Hook `CreateFileA` and log every filename Elden Ring opens for 30 seconds. (Yes, the log will be huge.)

## Pitfalls

- **Game crashes immediately** — usually means you built debug or x86. Verify File Properties → Details → File version stamp.
- **Log line never appears** — DLL didn't load. Check ModEngine2's own log next to its exe; it tells you when an `external_dll` path is wrong.
- **MessageBox blocks forever** — Elden Ring renders fullscreen exclusive; the box might be behind the game window. Alt-tab to find it.

## Next

[lesson-04-d3d11-present-hook.md](lesson-04-d3d11-present-hook.md)
