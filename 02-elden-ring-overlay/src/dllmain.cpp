// Skeleton — grows lesson by lesson.
// Lesson 02: just logs attach/detach.
// Lesson 03: spawns init thread.

#include <windows.h>
#include "log.hpp"

namespace buff { void run_init(); }

static DWORD WINAPI init_thread(LPVOID) {
    Sleep(2000); // let the game boot before we touch anything
    buff::run_init();
    return 0;
}

BOOL APIENTRY DllMain(HMODULE module, DWORD reason, LPVOID /*reserved*/) {
    switch (reason) {
        case DLL_PROCESS_ATTACH:
            DisableThreadLibraryCalls(module);
            buff::log("DLL_PROCESS_ATTACH");
            CreateThread(nullptr, 0, init_thread, nullptr, 0, nullptr);
            break;
        case DLL_PROCESS_DETACH:
            buff::log("DLL_PROCESS_DETACH");
            break;
    }
    return TRUE;
}
