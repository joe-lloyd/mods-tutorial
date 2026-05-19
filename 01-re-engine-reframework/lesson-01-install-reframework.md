# RE Lesson 01 — Install REFramework, Run First Script

## Goal

REFramework loaded, menu opens with `Insert`, a custom Lua script prints to its console.

## Prereqs

- [Foundations 01](../00-foundations/01-platform-and-tools.md) checkpoint passed.
- RE2R installed and launchable.

## Steps

1. Open <https://github.com/praydog/REFramework/releases>. Find the latest release. Download the asset named `RE2.zip` (or whatever it's called for the current build — match the game's exe name).
2. Extract. Inside you'll see at least `dinput8.dll`. Copy it to the game install folder (the one with `re2.exe`). Right-click `re2.exe` → Properties → "Open file location" if you can't find it.
3. Launch RE2R via Steam normally. Sit through the intro to the main menu.
4. Press `Insert`. The REFramework window should appear.
5. Tabs of note: `Object Explorer`, `Hooks`, `ScriptRunner`. Click `ScriptRunner`. It should be empty.
6. In the game folder, navigate to `reframework/autorun/`. If `reframework/` doesn't exist, create it; then `autorun/` inside.
7. Create `hello.lua` with:

   ```lua
   log.info("[hello.lua] loaded")

   re.on_frame(function()
       -- runs every game frame, do nothing heavy here
   end)

   re.on_draw_ui(function()
       imgui.text("Hello from hello.lua")
   end)
   ```

8. In REFramework: `ScriptRunner` → `Reset Scripts`. Watch the console (`Logger` tab, or `re2_log.txt` next to the exe). You should see `[hello.lua] loaded`.
9. In the REFramework menu, scroll down — your `imgui.text` line should be rendering somewhere in the framework's UI.

## Checkpoint

- [ ] `Insert` opens the REFramework menu
- [ ] `hello.lua` appears in `ScriptRunner`'s loaded list
- [ ] `Hello from hello.lua` shows in the menu
- [ ] Console contains your `log.info` line

## Exercises

1. Add a second script `world.lua` that logs "world" on load. Confirm both load.
2. Make `hello.lua` print the elapsed game time every second (`os.clock()` is fine for now).
3. Intentionally write a syntax error. Reset scripts. Find where REFramework reports the error.

## Pitfalls

- **`dinput8.dll` ignored** — sometimes Steam's Proton/compatibility layers strip side-by-side DLLs. Verify you're running native Windows, not via Proton over Steam Play.
- **Script doesn't reload** — `Reset Scripts` is the only reliable refresh. Saving the file isn't enough.
- **Insert key conflicts** — some keyboards send Insert as a Fn combo. Rebind in `re_config.txt` if needed.

## Working version

[`scripts/01_hello.lua`](scripts/01_hello.lua)

## Next

[lesson-02-hello-imgui-window.md](lesson-02-hello-imgui-window.md)
