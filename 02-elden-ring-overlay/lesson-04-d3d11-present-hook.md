# ER Lesson 04 — Hook `IDXGISwapChain::Present`

## Goal

Intercept every frame Elden Ring presents. Log "frame N" once per second to prove the hook fires from inside the game's render thread.

## Prereqs

- Lesson 03 checkpoint.

## Concepts

The render loop ends with the GPU presenting the back buffer. On Windows that's `IDXGISwapChain::Present`. Hooking it gives you a callback **after** the game has drawn its frame and **before** the OS shows it — the ideal slot for an overlay.

`Present` is a C++ virtual method on a COM interface, so its address isn't a flat symbol. You get it by:

1. Creating a dummy swap chain (so DXGI hands you a real `IDXGISwapChain*`).
2. Reading the vtable: `void** vtable = *(void***)swapchain;`.
3. Index 8 is `Present` (standard COM layout: 3 IUnknown + 5 IDXGIObject/IDXGIDeviceSubObject methods).
4. Destroy the dummy. The vtable address is the same as the game's swap chain because the runtime shares it.

## Steps

1. Add D3D11/DXGI to your link line. In `CMakeLists.txt`:

   ```cmake
   target_link_libraries(buff_tracker PRIVATE minhook d3d11 dxgi)
   ```

2. Add `src/d3d_hook.cpp`:

   ```cpp
   #include "../include/log.hpp"
   #include <windows.h>
   #include <d3d11.h>
   #include <dxgi.h>
   #include <MinHook.h>
   #include <atomic>

   using Present_t = HRESULT (STDMETHODCALLTYPE*)(IDXGISwapChain*, UINT, UINT);
   static Present_t orig_Present = nullptr;
   static std::atomic<uint64_t> g_frame{0};

   static HRESULT STDMETHODCALLTYPE hk_Present(IDXGISwapChain* sc, UINT sync, UINT flags) {
       uint64_t n = ++g_frame;
       if (n % 60 == 0) buff::log("frame " + std::to_string(n));
       return orig_Present(sc, sync, flags);
   }

   namespace buff {
       bool hook_present() {
           // dummy swapchain to read the vtable
           HWND hwnd = GetForegroundWindow();
           if (!hwnd) hwnd = GetDesktopWindow();

           DXGI_SWAP_CHAIN_DESC scd{};
           scd.BufferCount = 1;
           scd.BufferDesc.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
           scd.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
           scd.OutputWindow = hwnd;
           scd.SampleDesc.Count = 1;
           scd.Windowed = TRUE;
           scd.SwapEffect = DXGI_SWAP_EFFECT_DISCARD;

           D3D_FEATURE_LEVEL fl;
           ID3D11Device* dev = nullptr;
           ID3D11DeviceContext* ctx = nullptr;
           IDXGISwapChain* sc = nullptr;

           HRESULT hr = D3D11CreateDeviceAndSwapChain(
               nullptr, D3D_DRIVER_TYPE_HARDWARE, nullptr, 0,
               nullptr, 0, D3D11_SDK_VERSION,
               &scd, &sc, &dev, &fl, &ctx);
           if (FAILED(hr) || !sc) { log("dummy swapchain failed"); return false; }

           void** vtable = *(void***)sc;
           void* present_addr = vtable[8];
           log("Present at " + std::to_string((uintptr_t)present_addr));

           sc->Release();
           ctx->Release();
           dev->Release();

           if (MH_CreateHook(present_addr, (LPVOID)&hk_Present,
                             (LPVOID*)&orig_Present) != MH_OK) return false;
           if (MH_EnableHook(present_addr) != MH_OK) return false;
           log("Present hooked");
           return true;
       }
   }
   ```

3. Replace the MessageBox smoke test in `run_init` with `hook_present();`. Keep MH_Initialize.

4. Build + drop into ModEngine2 + launch. Check the log. After loading into the world you should see `frame 60`, `frame 120`, ...

## Checkpoint

- [ ] `frame N` lines appear in the log at a steady rate.
- [ ] Game runs without stutter or crash.
- [ ] Logging stops cleanly when you quit.

## Exercises

1. Compute fps in the hook (compare `QueryPerformanceCounter` between calls). Log fps once per second.
2. Conditionally only run the hook body when the foreground window is `eldenring.exe`'s window — useful when you want overlay only while focused.
3. Inspect what happens if the hook returns the original `Present`'s result XOR something wrong — confirm the game is robust to a return-value glitch.

## Pitfalls

- **Index 8 wrong** — if you ever target a different DX runtime or hooking from a different driver path, indices shift. 8 is correct for IDXGISwapChain on Windows 10/11 with D3D11.
- **Re-entrancy** — your log writes through `std::ofstream`. On a hot frame path that's slow. Cache, batch, or use `OutputDebugString`.
- **Crash on game exit** — Present may be called after your DLL detach starts. Add `MH_DisableHook` on `DLL_PROCESS_DETACH` and a flag-guard inside `hk_Present`.

## Next

[lesson-05-imgui-render.md](lesson-05-imgui-render.md)
