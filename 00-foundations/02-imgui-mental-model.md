# Foundations 02 — ImGui Mental Model

[← Prev: Platform & Tools](01-platform-and-tools.md) · [↑ Index](../README.md) · [Next: Memory & Pointers →](03-memory-and-pointers.md)

## Goal

Understand **immediate-mode GUI**. By the end you can read any ImGui code (Lua or C++) and predict what it draws without running it.

## Why this matters

Both halves of this course render their UI with [Dear ImGui](https://github.com/ocornut/imgui). REFramework exposes it via Lua. Your Elden Ring DLL will call it directly in C++. Same mental model, two languages.

## The core idea

Retained-mode UI (HTML/DOM, Qt, WPF): you **build a tree of widgets**, the framework keeps it around, you mutate it over time.

Immediate-mode UI (ImGui): every frame your code re-states the entire UI from scratch. There is no widget tree to keep in sync. If the function runs, the widget shows. If the condition becomes false next frame, the widget vanishes — no `.remove()` call, no destructor.

```cpp
// Pseudocode of a single frame
ImGui::Begin("Buffs");
if (player.hasGoldenVow) {
    ImGui::Text("Golden Vow: %.1fs", player.goldenVowRemaining);
}
ImGui::End();
```

If `hasGoldenVow` flips to false, the text simply isn't drawn that frame. No state to clear.

## What ImGui does for you

- **Layout** — `SameLine()`, `Indent()`, `Columns()`, tables. You don't compute pixel positions.
- **Input** — `IsItemHovered()`, `Button()` returns true the frame it's clicked.
- **State** — sliders, text inputs, etc. internally key off the widget **label string** (or an explicit ID via `PushID`). Two widgets with the same label collide. This bites everyone once.
- **Persistence** — window position / size are persisted in `imgui.ini` automatically.

## The render loop you'll plug into

In **REFramework**: register a callback with `re.on_frame()` or `re.on_draw_ui()`. REFramework owns the loop. You just submit widgets.

In **Elden Ring (your DLL)**: you hook `IDXGISwapChain::Present`. Every time the game finishes a frame, your hook fires. Inside it you build the ImGui frame and submit it before calling the original `Present`.

```text
[Game renders 3D] → [Your Present hook] → [ImGui::NewFrame → your widgets → ImGui::Render] → [original Present swaps buffers]
```

## Essentials worth memorizing

| Call | Effect |
| --- | --- |
| `Begin("Name") / End()` | Open/close a window. Pair them. |
| `Text("fmt", ...)` | Static label, printf-style |
| `Button("Click")` returns `bool` | True the frame it's clicked |
| `Checkbox("X", &flag)` | Reads/writes the bool |
| `SliderFloat("X", &val, 0, 1)` | Drag handle |
| `BeginChild / EndChild` | Scrollable sub-region |
| `PushStyleColor / PopStyleColor` | Temporary color overrides |
| `Image(textureID, size)` | Draw a texture. You'll use this for buff icons. |
| `GetForegroundDrawList()` | Draws on top of everything; use for HUD overlays that ignore windows |

## Reading exercise

Predict the output of this snippet without running it. Write your guess in `notes.md`, then run it in the next lesson.

```lua
re.on_draw_ui(function()
    if imgui.tree_node("Demo") then
        imgui.text("Hello")
        if imgui.button("Click me") then
            imgui.text("This line never shows. Why?")
        end
        imgui.tree_pop()
    end
end)
```

(Hint: think about when the button returns true and how many frames the inner text would render.)

## Pitfalls

- **Forgetting `End()` after `Begin()`** crashes most ImGui builds. Pair them like braces.
- **Variable label collisions** — two `Button("OK")` calls without `PushID` route clicks to whichever drew first. Suffix with `##unique` (`"OK##save"`) or use `PushID(i)` in loops.
- **Building widgets outside the frame callback** — calling ImGui from a thread that isn't the render thread = crash. Always submit from the registered callback.
- **Heavy work inside the frame** — pattern scans, file I/O, network calls will tank fps. Cache results, do them on a worker thread or once at init.

## Next

[03-memory-and-pointers.md](03-memory-and-pointers.md)
