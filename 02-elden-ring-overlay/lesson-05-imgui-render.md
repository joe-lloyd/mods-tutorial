# ER Lesson 05 — Render ImGui From Inside the Present Hook

## Goal

A draggable ImGui window visible on top of the running game, drawn by your DLL. Press a hotkey to toggle it.

## Prereqs

- Lesson 04 checkpoint.

## Concepts

Dear ImGui has D3D11 + Win32 backend headers. You need to:

1. Get the swap chain's `ID3D11Device` and `ID3D11DeviceContext`.
2. Get the swap chain's window handle (`GetClientRect` of the HWND inside `Present`).
3. Replace the game's WndProc with a wrapper that feeds keyboard/mouse to ImGui first (so the window is interactive).
4. Initialize ImGui's D3D11 + Win32 backends.
5. Each frame: `NewFrame → submit widgets → Render`, all inside `hk_Present` before calling `orig_Present`.

## Steps

1. Add Dear ImGui as a sub-folder:

   ```bat
   git clone https://github.com/ocornut/imgui.git C:\Modding\libs\imgui
   ```

   Use the `docking` branch — multi-viewport is sometimes useful later.

2. Update `CMakeLists.txt`:

   ```cmake
   set(IMGUI_DIR C:/Modding/libs/imgui)
   add_library(imgui STATIC
       ${IMGUI_DIR}/imgui.cpp
       ${IMGUI_DIR}/imgui_demo.cpp
       ${IMGUI_DIR}/imgui_draw.cpp
       ${IMGUI_DIR}/imgui_tables.cpp
       ${IMGUI_DIR}/imgui_widgets.cpp
       ${IMGUI_DIR}/backends/imgui_impl_dx11.cpp
       ${IMGUI_DIR}/backends/imgui_impl_win32.cpp
   )
   target_include_directories(imgui PUBLIC ${IMGUI_DIR} ${IMGUI_DIR}/backends)
   target_link_libraries(buff_tracker PRIVATE imgui)
   ```

3. Add `src/overlay.cpp` that wraps the present hook:

   ```cpp
   #include "../include/log.hpp"
   #include <imgui.h>
   #include <backends/imgui_impl_dx11.h>
   #include <backends/imgui_impl_win32.h>
   #include <d3d11.h>

   extern IMGUI_IMPL_API LRESULT ImGui_ImplWin32_WndProcHandler(HWND, UINT, WPARAM, LPARAM);

   static bool g_initialized = false;
   static bool g_show = true;
   static WNDPROC g_orig_wndproc = nullptr;
   static ID3D11Device* g_device = nullptr;
   static ID3D11DeviceContext* g_ctx = nullptr;
   static ID3D11RenderTargetView* g_rtv = nullptr;
   static HWND g_hwnd = nullptr;

   static LRESULT CALLBACK hk_wndproc(HWND h, UINT m, WPARAM w, LPARAM l) {
       if (ImGui_ImplWin32_WndProcHandler(h, m, w, l)) return 1;
       return CallWindowProcA(g_orig_wndproc, h, m, w, l);
   }

   static void init_imgui(IDXGISwapChain* sc) {
       if (FAILED(sc->GetDevice(__uuidof(ID3D11Device), (void**)&g_device))) return;
       g_device->GetImmediateContext(&g_ctx);

       DXGI_SWAP_CHAIN_DESC d;
       sc->GetDesc(&d);
       g_hwnd = d.OutputWindow;

       ID3D11Texture2D* back = nullptr;
       sc->GetBuffer(0, __uuidof(ID3D11Texture2D), (void**)&back);
       g_device->CreateRenderTargetView(back, nullptr, &g_rtv);
       back->Release();

       IMGUI_CHECKVERSION();
       ImGui::CreateContext();
       ImGui::StyleColorsDark();
       ImGui_ImplWin32_Init(g_hwnd);
       ImGui_ImplDX11_Init(g_device, g_ctx);

       g_orig_wndproc = (WNDPROC)SetWindowLongPtrA(g_hwnd, GWLP_WNDPROC, (LONG_PTR)hk_wndproc);
       g_initialized = true;
       buff::log("ImGui initialized");
   }

   namespace buff {
       void overlay_frame(IDXGISwapChain* sc) {
           if (!g_initialized) init_imgui(sc);

           // F8 toggle (edge-detected)
           static bool prev = false;
           bool now = (GetAsyncKeyState(VK_F8) & 0x8000) != 0;
           if (now && !prev) g_show = !g_show;
           prev = now;

           if (!g_show) return;

           ImGui_ImplDX11_NewFrame();
           ImGui_ImplWin32_NewFrame();
           ImGui::NewFrame();

           ImGui::Begin("buff_tracker");
           ImGui::Text("Hello from inside Elden Ring");
           ImGui::Text("Frame: %.1f fps", ImGui::GetIO().Framerate);
           ImGui::End();

           ImGui::Render();
           g_ctx->OMSetRenderTargets(1, &g_rtv, nullptr);
           ImGui_ImplDX11_RenderDrawData(ImGui::GetDrawData());
       }
   }
   ```

4. In `hk_Present`, call `buff::overlay_frame(sc);` before `orig_Present`.

5. Build, install, launch via ModEngine2. Press F8 — window should appear. Drag, resize, click. Press F8 again to hide.

## Checkpoint

- [ ] Window draws on top of Elden Ring.
- [ ] Mouse interacts with the window (cursor visible inside it).
- [ ] F8 toggles visibility.
- [ ] No frame stuttering when the window is open.

## Exercises

1. Add `ImGui::Image` displaying a static texture (e.g. a 64x64 .png loaded via `D3DX11CreateShaderResourceViewFromFile` or `stb_image` + `CreateTexture2D`).
2. Add a slider that scales the ImGui style: `ImGui::GetStyle().ScaleAllSizes(s)`.
3. Trap mouse cursor: when overlay is open, force `ShowCursor(TRUE)` so the player can click widgets even if the game hides the cursor.

## Pitfalls

- **Resize crashes** — when the user changes resolution, the RTV becomes invalid. Hook `ResizeBuffers` too: release RTV before original, recreate after. (Vtable index 13 for `IDXGISwapChain::ResizeBuffers`.)
- **Input fights** — without the WndProc hook, ImGui won't see clicks. Confirm `WantCaptureMouse` is true when hovering your window.
- **Calling ImGui in DLL_PROCESS_DETACH** — by then the render thread is gone. Don't try to draw on shutdown; just `ImGui_ImplDX11_Shutdown` / `ImGui_ImplWin32_Shutdown` / `ImGui::DestroyContext`.

## Next

[lesson-06-pattern-scan-aob.md](lesson-06-pattern-scan-aob.md)
