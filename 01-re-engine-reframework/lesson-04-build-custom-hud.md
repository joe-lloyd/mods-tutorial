# RE Lesson 04 — Build a Custom HUD Widget

## Goal

A persistent, non-window HUD element rendered on top of the game world (no titlebar, no resize). Shows HP as a colored bar near a configurable screen position.

## Prereqs

- Lesson 03 checkpoint.

## Concepts

`imgui.begin_window` makes a chrome'd window. For HUD-style overlays you want **ImGui's foreground draw list** — primitives drawn on top of everything with no window framing.

REFramework Lua exposes `draw.*` for screen-space primitives. It also lets you create a "fake" window with no decorations using window flags.

## Steps

1. Create `reframework/autorun/04_hud.lua`:

   ```lua
   local config = {
       x = 0.5,  -- 0..1 fraction of screen width
       y = 0.85, -- 0..1 fraction of screen height
       width = 240,
       height = 18,
   }

   local hp_now, hp_max = 0, 1

   local function update_hp()
       local pm = sdk.get_managed_singleton("app.ropeway.PlayerManager")
       if not pm then return end
       local player = pm:call("get_CurrentPlayer")
       if not player then return end
       local hp_ctrl = player:call("getComponent(System.Type)",
           sdk.typeof("app.ropeway.player.HitPointController"))
       if not hp_ctrl then return end
       hp_now = hp_ctrl:get_field("_CurrentHitPoint") or 0
       hp_max = hp_ctrl:get_field("_DefaultHitPoint") or 1
   end

   local function lerp_color(t)
       -- green at full, red at empty
       local r = math.floor((1 - t) * 255)
       local g = math.floor(t * 200)
       return 0xFF000000 + r + (g * 256)
   end

   re.on_frame(function()
       update_hp()

       local sw, sh = imgui.get_display_size().x, imgui.get_display_size().y
       local x = sw * config.x - config.width / 2
       local y = sh * config.y
       local t = math.max(0, math.min(1, hp_now / hp_max))

       -- background bar
       draw.filled_rect(x, y, config.width, config.height, 0xAA000000)
       -- fill
       draw.filled_rect(x, y, config.width * t, config.height, lerp_color(t))
       -- border
       draw.outline_rect(x, y, config.width, config.height, 0xFFFFFFFF)
       -- text
       draw.text(string.format("%d / %d", hp_now, hp_max),
           x + config.width / 2 - 20, y + 1, 0xFFFFFFFF)
   end)

   -- separate config window via the Insert menu
   re.on_draw_ui(function()
       if imgui.tree_node("Custom HUD") then
           local changed
           changed, config.x = imgui.slider_float("X", config.x, 0.0, 1.0, "%.2f")
           changed, config.y = imgui.slider_float("Y", config.y, 0.0, 1.0, "%.2f")
           changed, config.width = imgui.slider_int("Width", config.width, 50, 600)
           changed, config.height = imgui.slider_int("Height", config.height, 8, 64)
           imgui.tree_pop()
       end
   end)
   ```

2. Reset scripts. Start a game session. The HUD bar should be on screen, centered horizontally, near the bottom.
3. Open REFramework menu (`Insert`), open `ScriptRunner` or your script's tree node, drag the X/Y sliders. The bar moves live.

## Checkpoint

- [ ] HP bar renders without a window frame
- [ ] Color shifts green → red as HP drops
- [ ] X/Y sliders reposition it live
- [ ] Width/height sliders resize it live

## Exercises

1. Add a smooth animation: the visible bar value lerps toward the true value over ~0.2s instead of snapping. Hint: keep a `displayed_hp` local, lerp each frame: `displayed_hp = displayed_hp + (hp_now - displayed_hp) * 0.2`.
2. Pulse the bar's border red for one second after taking damage. Track previous HP between frames.
3. Add a second bar below for **stamina** or **bullets** (you'll need to find the right object path).

## Pitfalls

- **`draw.text` font** — small and not anti-aliased. For final polish, render a styled `imgui.begin_window` with `ImGuiWindowFlags_NoDecoration | NoInputs | NoBackground` instead.
- **Coordinates flipped** — `imgui.get_display_size()` is in framebuffer pixels; on HiDPI setups this is usually the native resolution, not the desktop scaled size.
- **Bar visible in menus** — draw also runs while paused/in menus. Gate the draw with `if hp_max > 0 then ... end` so it hides cleanly.

## Working version

[`scripts/04_hud.lua`](scripts/04_hud.lua)

## Next

[lesson-05-toggleable-overlay.md](lesson-05-toggleable-overlay.md)
