# RE Lesson 02 — Hello ImGui Window

## Goal

A free-floating ImGui window that the player can see during gameplay (not inside the REFramework menu). Draggable, with a button, a checkbox, and a slider — all wired to Lua state.

## Prereqs

- Lesson 01 checkpoint.

## Steps

1. Create `reframework/autorun/02_window.lua`:

   ```lua
   local state = {
       open = true,
       show_extra = false,
       speed = 1.0,
       click_count = 0,
   }

   re.on_draw_ui(function()
       -- on_draw_ui draws into the REFramework menu, not the screen.
       -- We use on_frame + imgui.begin_window to get a standalone window.
   end)

   re.on_frame(function()
       if not state.open then return end

       local visible, opened = imgui.begin_window("My HUD", state.open, 0)
       state.open = opened
       if visible then
           imgui.text(string.format("Clicks: %d", state.click_count))
           if imgui.button("Click me") then
               state.click_count = state.click_count + 1
           end

           local changed, new_val = imgui.checkbox("Show extra", state.show_extra)
           if changed then state.show_extra = new_val end

           if state.show_extra then
               imgui.indent(12)
               local s_changed, s_val = imgui.slider_float("Speed", state.speed, 0.0, 5.0, "%.2f")
               if s_changed then state.speed = s_val end
               imgui.unindent(12)
           end
       end
       imgui.end_window()
   end)
   ```

2. Save, `Reset Scripts` in REFramework.
3. Close the `Insert` menu. The "My HUD" window should still be visible on screen. Drag it to test.
4. Click the button. Counter increments. Toggle the checkbox. Slider appears/disappears.

## Checkpoint

- [ ] Standalone window renders while playing
- [ ] Button click increments counter
- [ ] Checkbox shows/hides the slider
- [ ] Slider updates `state.speed` (print it in `log.info` to verify)
- [ ] Closing the window via its `X` sets `state.open = false` and stops drawing

## Exercises

1. Add an `imgui.input_text("Label", state.label)` and remember the typed value.
2. Use `imgui.push_style_color` + `imgui.pop_style_color` to make the counter text turn red after 10 clicks.
3. Read the REFramework Lua API docs for `imgui.same_line()`. Put the checkbox on the same row as the button.

## Pitfalls

- **`imgui.begin_window` returns two values** — `visible` (is it actually being drawn this frame, e.g. not collapsed) and `opened` (the X-button state). Easy to swap these and break the close behavior.
- **Calling ImGui outside `on_frame`/`on_draw_ui`** crashes the process — REFramework only sets up the ImGui context inside those callbacks.
- **Style stack leaks** — every `push_style_color` needs a matching `pop_style_color`. Mismatch corrupts later frames.

## Working version

[`scripts/02_window.lua`](scripts/02_window.lua)

## Next

[lesson-03-find-player-via-scripting.md](lesson-03-find-player-via-scripting.md)
