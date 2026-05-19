# Track 1 — RE Engine via REFramework

Lua + ImGui modding for RE2R, RE3R, and RE Requiem. Hot-reload, low ceremony, instant feedback. Best place to start.

## Why REFramework

[REFramework](https://github.com/praydog/REFramework) is a community DLL that loads into RE Engine games. It exposes:

- An ImGui menu pressable with `Insert`.
- A Lua scripting host. Scripts live in `<gamefolder>/reframework/autorun/` and reload on demand.
- Reflection over the game's managed object graph — you can browse fields, call methods, hook functions in pure Lua.

So you write Lua that pokes the live engine and draws ImGui widgets. No compiler, no injector to write.

## Lessons

1. [Install REFramework + first script](lesson-01-install-reframework.md)
2. [Hello ImGui window](lesson-02-hello-imgui-window.md)
3. [Find the player object & read health](lesson-03-find-player-via-scripting.md)
4. [Build a custom HUD widget](lesson-04-build-custom-hud.md)
5. [Toggle, position, persist settings](lesson-05-toggleable-overlay.md)

## Scripts

Working examples for each lesson are in [`scripts/`](scripts/). Copy them to `<game>/reframework/autorun/` to test.

## Targets

Each lesson is written against **RE2R** (`re2.exe`) because it has the most public reverse-engineering notes. Once you finish, port the same script to RE3R, then to Requiem. Object names change slightly between games; that's the point of the porting exercise.
