# ER Lesson 02 — C++ DLL Toolchain + DllMain Skeleton

## Goal

A minimal x64 release DLL that, when loaded into any process, writes one line to a log file in `%TEMP%`. Built with CMake + MSVC on Windows. No game involved yet.

## Prereqs

- Visual Studio 2022 with the C++ workload installed.
- CMake (bundled with VS, or install standalone).

## Steps

1. Folder layout you'll grow:

   ```
   buff_tracker/
   ├── CMakeLists.txt
   ├── src/
   │   ├── dllmain.cpp
   │   └── log.cpp
   └── include/
       └── log.hpp
   ```

   The starter files are in [`src/`](src/) and [`CMakeLists.txt`](CMakeLists.txt) in this folder.

2. Open a Visual Studio "Developer Command Prompt for VS 2022", `cd` into `buff_tracker/`, then:

   ```bat
   cmake -S . -B build -A x64
   cmake --build build --config Release
   ```

3. Output: `build/Release/buff_tracker.dll`.

4. Test load without the game: in the Developer Cmd Prompt run

   ```bat
   rundll32.exe %CD%\build\Release\buff_tracker.dll,DummyExport
   ```

   You won't have `DummyExport`, so `rundll32` will error — but the OS will still call `DllMain` with `DLL_PROCESS_ATTACH`. Check `%TEMP%\buff_tracker.log` for a line proving `DllMain` ran.

## Source files

`src/dllmain.cpp`:

```cpp
#include <windows.h>
#include "../include/log.hpp"

BOOL APIENTRY DllMain(HMODULE module, DWORD reason, LPVOID reserved) {
    switch (reason) {
        case DLL_PROCESS_ATTACH:
            DisableThreadLibraryCalls(module);
            buff::log("DllMain DLL_PROCESS_ATTACH");
            break;
        case DLL_PROCESS_DETACH:
            buff::log("DllMain DLL_PROCESS_DETACH");
            break;
    }
    return TRUE;
}
```

`include/log.hpp`:

```cpp
#pragma once
#include <string_view>

namespace buff {
    void log(std::string_view msg);
}
```

`src/log.cpp`:

```cpp
#include "../include/log.hpp"
#include <windows.h>
#include <fstream>
#include <mutex>

namespace {
    std::mutex g_log_mutex;

    std::string log_path() {
        char temp[MAX_PATH];
        GetTempPathA(MAX_PATH, temp);
        return std::string(temp) + "buff_tracker.log";
    }
}

void buff::log(std::string_view msg) {
    std::scoped_lock lock(g_log_mutex);
    std::ofstream f(log_path(), std::ios::app);
    if (!f.is_open()) return;

    SYSTEMTIME st;
    GetLocalTime(&st);
    char ts[32];
    wsprintfA(ts, "[%02d:%02d:%02d.%03d] ",
              st.wHour, st.wMinute, st.wSecond, st.wMilliseconds);
    f << ts;
    f.write(msg.data(), (std::streamsize)msg.size());
    f << "\n";
}
```

`CMakeLists.txt`:

```cmake
cmake_minimum_required(VERSION 3.20)
project(buff_tracker LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_library(buff_tracker SHARED
    src/dllmain.cpp
    src/log.cpp
)

target_include_directories(buff_tracker PRIVATE include)

if (MSVC)
    target_compile_options(buff_tracker PRIVATE /W4 /permissive- /Zc:__cplusplus)
endif()
```

## Checkpoint

- [ ] `buff_tracker.dll` builds with no warnings.
- [ ] After `rundll32` invocation, `%TEMP%\buff_tracker.log` exists.
- [ ] The log line has a timestamp and the `DLL_PROCESS_ATTACH` message.

## Exercises

1. Add a `BUFF_VERSION` macro pulled from `CMakeLists.txt`. Log it on attach.
2. Switch to `std::filesystem::temp_directory_path()` for the log path.
3. Add an `OutputDebugStringA(msg.c_str())` mirror so DebugView captures logs live.

## Pitfalls

- **Debug build linking errors** — debug builds depend on `msvcp140d.dll`/`vcruntime140d.dll` not present on stripped systems. Always ship Release.
- **DllMain ban list** — never do heavy work in `DllMain`. No COM, no LoadLibrary of non-system DLLs, no synchronous network. Set a flag, spawn a thread later.
- **Architecture mismatch** — Elden Ring is x64. Building x86 will silently produce a DLL the game can't load.

## Next

[lesson-03-minhook-and-injection.md](lesson-03-minhook-and-injection.md)
