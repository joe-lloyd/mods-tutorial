cmake_minimum_required(VERSION 3.20)
project(buff_tracker LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Point these at the right place on your machine.
set(MINHOOK_DIR "C:/Modding/libs/minhook" CACHE PATH "MinHook source dir")
set(IMGUI_DIR   "C:/Modding/libs/imgui"   CACHE PATH "Dear ImGui source dir")

add_subdirectory(${MINHOOK_DIR} minhook_build)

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

add_library(buff_tracker SHARED
    dllmain.cpp
    log.cpp
    init.cpp
    d3d_hook.cpp
    overlay.cpp
    pattern.cpp
    buffs.cpp
    config.cpp
    icons.cpp
    tracker.cpp
)

target_include_directories(buff_tracker PRIVATE
    ${CMAKE_SOURCE_DIR}/include
)

target_link_libraries(buff_tracker PRIVATE
    minhook
    imgui
    d3d11
    dxgi
    psapi
)

if (MSVC)
    target_compile_options(buff_tracker PRIVATE /W4 /permissive- /Zc:__cplusplus)
endif()
