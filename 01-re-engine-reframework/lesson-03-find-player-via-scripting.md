# RE Lesson 03 — Find the Player, Read Health

## Goal

Locate the player object via REFramework's reflection, read live HP each frame, display it in your window.

## Prereqs

- Lesson 02 checkpoint.

## Concepts

RE Engine games use a managed object system. REFramework reflects it: every object has a type name, fields, and methods you can call from Lua. `sdk.get_managed_singleton(name)` fetches a global singleton; `obj:get_field("Name")` reads a field; `obj:call("MethodName", args...)` invokes a method.

Player health in RE2R lives behind:

`app.ropeway.PlayerManager` (singleton) → `get_CurrentPlayer()` → component lookup for `app.ropeway.SurvivorCharacter` or `app.ropeway.player.HitPointController` → field `_DefaultHitPoint` (max) and a current value field.

Names drift between game versions. Use `Object Explorer` to verify before coding.

## Steps

1. Open REFramework, `Object Explorer` → `Singletons` → find `app.ropeway.PlayerManager`. Click through. Note method names (`get_CurrentPlayer`, `getPlayerContextRef`, etc.) and field names.
2. Create `reframework/autorun/03_player.lua`:

   ```lua
   local hp_now, hp_max = -1, -1

   local function update_hp()
       local pm = sdk.get_managed_singleton("app.ropeway.PlayerManager")
       if not pm then return end

       local player = pm:call("get_CurrentPlayer")
       if not player then return end

       -- HitPointController lives as a component on the player GameObject
       local hp_ctrl = player:call("getComponent(System.Type)",
           sdk.typeof("app.ropeway.player.HitPointController"))
       if not hp_ctrl then return end

       hp_now = hp_ctrl:call("get_CurrentHitPoint") or hp_ctrl:get_field("_CurrentHitPoint")
       hp_max = hp_ctrl:get_field("_DefaultHitPoint")
   end

   re.on_frame(function()
       update_hp()

       local visible = imgui.begin_window("Player HP", true, 0)
       if visible then
           imgui.text(string.format("HP: %s / %s", tostring(hp_now), tostring(hp_max)))
           if type(hp_now) == "number" and type(hp_max) == "number" and hp_max > 0 then
               imgui.progress_bar(hp_now / hp_max, nil, string.format("%d/%d", hp_now, hp_max))
           end
       end
       imgui.end_window()
   end)
   ```

3. Reset scripts. Start a game (not the main menu — player doesn't exist there). Take damage. The bar should drop.

## Checkpoint

- [ ] Window shows current HP and max HP
- [ ] Numbers update in real time
- [ ] Window gracefully shows `nil` while in menus

## Exercises

1. Add a `print` (via `log.info`) when HP drops by more than 20 in one frame — that's a "big hit" event.
2. Read the player's current weapon. Find the path via `Object Explorer` first.
3. Move the HP read off every frame: only call `update_hp()` every 5 frames. Confirm the displayed value visibly stutters; that's your evidence that polling rate matters.

## Pitfalls

- **Singleton not loaded in main menu** — `get_managed_singleton` returns nil before a game session starts. Always nil-check.
- **Field name vs method name** — RE Engine fields often have both a backing field (`_CurrentHitPoint`) and a getter (`get_CurrentHitPoint`). Either works; pick the getter for compatibility across patches.
- **Game patches rename things** — when Capcom patches the game, types shift. Object Explorer is your source of truth, not Stack Overflow answers from 2 years ago.

## Working version

[`scripts/03_player.lua`](scripts/03_player.lua)

## Next

[lesson-04-build-custom-hud.md](lesson-04-build-custom-hud.md)
