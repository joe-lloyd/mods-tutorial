# ER Lesson 08 — WeakAuras-Style Tracker (Capstone)

## Goal

Pull it all together. A polished overlay with:

- A user-editable list of tracked IDs (loaded from `buffs.json`).
- Icons (PNG textures) for each tracked buff.
- A radial / linear timer ring around each icon.
- Configurable layout: row near screen center, icon size, spacing, X/Y offset.
- Settings persisted to `buff_tracker.json` next to your DLL.
- F8 toggles the config UI; tracker itself is always visible while active.

## Prereqs

- Lessons 01–07 done.

## Architecture

```
buff_tracker/
├── config.cpp/.hpp     -- load/save JSON config + tracked-id list
├── icons.cpp/.hpp      -- load PNGs to ID3D11ShaderResourceView*; cache
├── tracker.cpp/.hpp    -- per-frame: filter buffs[] by tracked_ids, draw icons
├── overlay.cpp/.hpp    -- ImGui setup, config window, tracker draw call
├── buffs.cpp           -- already from lesson 07
├── pattern.cpp         -- already from lesson 06
├── d3d_hook.cpp        -- already from lessons 04–05
├── init.cpp
├── dllmain.cpp
└── log.cpp
```

## Data

`buffs.json` shipped alongside the DLL:

```json
[
  { "id": 4270, "name": "Golden Vow",                "icon": "icons/golden_vow.png",          "type": "duration" },
  { "id": 4250, "name": "Flame Grant Me Strength",   "icon": "icons/flame_strength.png",      "type": "duration" },
  { "id": 6960, "name": "Scarlet Rot Buildup",       "icon": "icons/rot.png",                 "type": "buildup"  }
]
```

`buff_tracker.json` saved at runtime:

```json
{
  "enabled": true,
  "x": 0.5,
  "y": 0.6,
  "icon_size": 48,
  "spacing": 8,
  "tracked_ids": [4270, 4250, 6960]
}
```

## Steps

1. Add a JSON library. **nlohmann/json** is single-header, drop into `include/`. Update CMakeLists to add `include/` to the include path.

2. Implement `config.cpp` to load/save the user config and to read `buffs.json`.

3. Implement `icons.cpp` using `stb_image.h` (single-header) to decode PNGs into `ID3D11Texture2D` + `ID3D11ShaderResourceView`. Cache by file path. Free on shutdown.

4. Implement `tracker.cpp`:

   ```cpp
   void tracker::draw(const Config& cfg, const BuffDb& db, const std::vector<game::SpEffectEntry>& active) {
       ImDrawList* dl = ImGui::GetForegroundDrawList();
       ImVec2 sz = ImGui::GetIO().DisplaySize;
       ImVec2 origin{ sz.x * cfg.x - (cfg.tracked_ids.size() * (cfg.icon_size + cfg.spacing) / 2.0f),
                      sz.y * cfg.y };

       int col = 0;
       for (int id : cfg.tracked_ids) {
           auto* def = db.find(id);
           if (!def) continue;

           auto it = std::find_if(active.begin(), active.end(),
                                  [&](auto& e){ return e.id == id; });
           bool is_active = (it != active.end());

           ImVec2 p{ origin.x + col * (cfg.icon_size + cfg.spacing), origin.y };
           ImVec2 p2{ p.x + cfg.icon_size, p.y + cfg.icon_size };

           ImU32 tint = is_active ? IM_COL32(255,255,255,255) : IM_COL32(80,80,80,180);
           dl->AddImage(def->texture, p, p2, {0,0}, {1,1}, tint);

           if (is_active && def->type == BuffType::Duration) {
               float frac = std::clamp(it->remaining / def->max_duration, 0.0f, 1.0f);
               dl->AddRectFilled({p.x, p2.y - 4}, {p.x + cfg.icon_size * frac, p2.y},
                                 IM_COL32(0,200,0,200));
               char buf[16];
               snprintf(buf, sizeof(buf), "%.0fs", it->remaining);
               dl->AddText({p.x + 2, p.y + 2}, IM_COL32(255,255,255,255), buf);
           }
           col++;
       }
   }
   ```

5. Wire it into `overlay::overlay_frame`: after reading buffs each frame, call `tracker::draw(...)`. The ImGui config window remains an opt-in panel for editing settings.

6. Build, install, launch. Apply Golden Vow. The icon should bright, with a counting-down green sliver underneath. After 80 seconds it dims.

## Checkpoint

- [ ] All tracked IDs in `buffs.json` show as dim icons by default.
- [ ] When an effect activates in-game, its icon brightens and a timer appears.
- [ ] Config window edits (X/Y/icon size/spacing) persist and reload on next launch.
- [ ] Adding a new ID + icon to `buffs.json` requires no rebuild — DLL reads it on init.
- [ ] No fps drop relative to vanilla (measure with `ImGui::GetIO().Framerate`).

## Stretch goals

1. **Hot-reload** of `buffs.json` (watch file mtime; reload on change).
2. **In-game editor**: dropdown of all SpEffect IDs (from a static dump) to add/remove from tracked list.
3. **Stack count** display for stacking buffs.
4. **Group rows**: split tracker into "buffs", "debuffs", "buildups" with separate positions.
5. **Sound cues**: WAV playback when a buff hits 5s remaining.

## Maintenance

When a patch breaks your offsets:

1. Run a fresh CE recon (Lesson 01 process) on the new build.
2. Update `eldenring_offsets.md`.
3. Re-run AOB scans — likely still valid because patterns key off opcodes.
4. Update `BUILD_HASH` constant so the DLL refuses to load against an unknown exe (safer than reading garbage memory).

## Wrap-up

You now have:

- A full Windows DLL toolchain.
- D3D11 hooking experience.
- ImGui muscle memory in two languages.
- Reverse-engineering routine for finding and stabilizing game globals.
- A working WeakAuras-style overlay.

This same architecture is reusable for the next Souls game, future RE titles (when REFramework lags behind a release), and pretty much any single-player Windows game without anti-cheat.
