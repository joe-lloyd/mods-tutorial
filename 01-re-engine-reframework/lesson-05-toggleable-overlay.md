# RE Lesson 05 — Toggle, Persist, Hotkey

## Goal

Wrap your HUD into a real mini-mod: toggle on/off with a hotkey, save settings to disk, restore on next launch.

## Prereqs

- Lesson 04 checkpoint.

## Concepts

REFramework exposes:

- `json.dump_file(path, table)` / `json.load_file(path)` — persistence to `reframework/data/`.
- `reframework:is_key_down(vk)` — read a virtual-key code.
- Per-frame callbacks for input.

## Steps

1. Move the `config` table from Lesson 04 into a separate file and add load/save:

   ```lua
   local CONFIG_PATH = "custom_hud_config.json"

   local default_config = {
       enabled = true,
       x = 0.5,
       y = 0.85,
       width = 240,
       height = 18,
       toggle_key = 0x76, -- F7
   }

   local function load_config()
       local loaded = json.load_file(CONFIG_PATH)
       if not loaded then return default_config end
       for k, v in pairs(default_config) do
           if loaded[k] == nil then loaded[k] = v end
       end
       return loaded
   end

   local function save_config(cfg)
       json.dump_file(CONFIG_PATH, cfg)
   end

   local config = load_config()
   ```

2. Add the hotkey edge-detection (only react on key-down transition, not while held):

   ```lua
   local prev_key = false
   local function poll_toggle()
       local now = reframework:is_key_down(config.toggle_key)
       if now and not prev_key then
           config.enabled = not config.enabled
           save_config(config)
       end
       prev_key = now
   end

   re.on_frame(function()
       poll_toggle()
       if not config.enabled then return end
       -- ... existing HUD draw ...
   end)
   ```

3. In `re.on_draw_ui`, change the existing sliders to save after each edit:

   ```lua
   local changed
   changed, config.x = imgui.slider_float("X", config.x, 0.0, 1.0, "%.2f")
   if changed then save_config(config) end
   -- same pattern for other sliders
   ```

4. Add a `Reset to defaults` button:

   ```lua
   if imgui.button("Reset defaults") then
       config = {}
       for k, v in pairs(default_config) do config[k] = v end
       save_config(config)
   end
   ```

5. Reset scripts. Test: edit a slider, close game, relaunch — settings should persist. Press F7 to toggle.

## Checkpoint

- [ ] `reframework/data/custom_hud_config.json` exists and updates as you edit
- [ ] F7 toggles the HUD (single press, not held repeat)
- [ ] Settings survive game restart
- [ ] `Reset defaults` works

## Exercises

1. Add a "key rebind" UI: button "Press a key…" that listens for the next key-down and saves it as `toggle_key`.
2. Add multiple "profiles" (a dropdown of named configs).
3. Port the whole script to RE3R. List every line that needed changing.

## Pitfalls

- **`is_key_down` returns held state** — without edge detection you'll toggle dozens of times per second.
- **JSON path is relative to `reframework/data/`** — REFramework creates that folder; don't hardcode an absolute path.
- **Save spam** — if you save on every frame a slider is held, you'll write hundreds of times. Save on `changed` only (which is true only on the frame the value actually changed).

## Working version

[`scripts/05_hud_full.lua`](scripts/05_hud_full.lua)

## Where to next

You've built a real, configurable HUD mod. Three options:

1. **Polish this:** turn it into a buff/debuff tracker by exploring RE2R's status-effect manager. The RE Engine equivalent of Elden Ring's SpEffect is `app.ropeway.PoisonController`, `app.ropeway.BleedingController`, etc. Iterate on Lesson 03's discovery flow.
2. **Port to RE3R / RE Requiem.** Each game's object graph differs. Pick one, redo Lessons 3–5.
3. **Switch to Elden Ring:** [../02-elden-ring-overlay/lesson-01-cheat-engine-recon.md](../02-elden-ring-overlay/lesson-01-cheat-engine-recon.md)

ImGui muscle memory is now solid; the Elden Ring track will feel familiar even though the language shifts to C++.
