# ER Lesson 07 — Read the Live SpEffect Array

## Goal

In `hk_Present`, every frame, read the player's active SpEffect IDs and remaining durations and list them in your ImGui window.

## Prereqs

- Lesson 06 checkpoint.
- Your `offsets/eldenring_offsets.md` from Lesson 01.

## Concepts

Pointer walk:

```
WorldChrMan (global from scan)
    -> +offset_main_player : PlayerIns*
PlayerIns
    -> +offset_sp_effect_mgr : SpEffectManager*
SpEffectManager
    -> +offset_entries : SpEffectEntry[]
    -> +offset_count   : int32
```

Each `SpEffectEntry` has at minimum:

```cpp
struct SpEffectEntry {
    int32_t id;            // matches a row in the SpEffect param table
    int32_t pad;
    float remaining_sec;   // counts down to 0
    // ...more fields you discovered in CE
};
```

You don't trust this layout verbatim — you trust your Lesson-01 notes for this build.

## Steps

1. Define a header `include/game_types.hpp`:

   ```cpp
   #pragma once
   #include <cstdint>

   namespace game {
       struct SpEffectEntry {
           int32_t id;
           int32_t _pad0;
           float   remaining;
           float   _unk;
           int32_t stack;
           // pad to your measured entry size
       };
   }
   ```

   Adjust to whatever your CE recon told you.

2. Add `src/buffs.cpp`:

   ```cpp
   #include "../include/game_types.hpp"
   #include "../include/log.hpp"
   #include <vector>

   namespace buff {

   extern uintptr_t g_world_chr_man;

   constexpr uintptr_t OFFS_MAIN_PLAYER       = 0x10EF8; // example
   constexpr uintptr_t OFFS_SP_EFFECT_MGR     = 0x190;
   constexpr uintptr_t OFFS_SP_EFFECT_ENTRIES = 0x10;
   constexpr uintptr_t OFFS_SP_EFFECT_COUNT   = 0x18;
   constexpr size_t    SP_EFFECT_ENTRY_SIZE   = sizeof(game::SpEffectEntry);

   bool read_active_buffs(std::vector<game::SpEffectEntry>& out) {
       out.clear();
       if (!g_world_chr_man) return false;

       auto player = *(uintptr_t*)(g_world_chr_man + OFFS_MAIN_PLAYER);
       if (!player) return false;
       auto mgr = *(uintptr_t*)(player + OFFS_SP_EFFECT_MGR);
       if (!mgr) return false;

       int32_t count = *(int32_t*)(mgr + OFFS_SP_EFFECT_COUNT);
       auto entries = *(uintptr_t*)(mgr + OFFS_SP_EFFECT_ENTRIES);
       if (!entries || count <= 0 || count > 256) return false;

       out.reserve(count);
       for (int32_t i = 0; i < count; ++i) {
           auto* e = (game::SpEffectEntry*)(entries + i * SP_EFFECT_ENTRY_SIZE);
           out.push_back(*e);
       }
       return true;
   }

   } // namespace buff
   ```

3. In your ImGui overlay frame, replace the placeholder content:

   ```cpp
   static std::vector<game::SpEffectEntry> buffs;
   if (buff::read_active_buffs(buffs)) {
       ImGui::Text("Active effects: %d", (int)buffs.size());
       if (ImGui::BeginTable("buffs", 3)) {
           ImGui::TableSetupColumn("ID");
           ImGui::TableSetupColumn("Remaining");
           ImGui::TableSetupColumn("Stack");
           ImGui::TableHeadersRow();
           for (auto& b : buffs) {
               ImGui::TableNextRow();
               ImGui::TableNextColumn(); ImGui::Text("%d", b.id);
               ImGui::TableNextColumn(); ImGui::Text("%.1fs", b.remaining);
               ImGui::TableNextColumn(); ImGui::Text("%d", b.stack);
           }
           ImGui::EndTable();
       }
   } else {
       ImGui::Text("No player / no effects");
   }
   ```

4. Apply Golden Vow (ID 4270 vanilla) and a flask buff (ID e.g. 4250 for Crimson Tears effect). The table should show those IDs with counting-down remainders.

## Checkpoint

- [ ] Table populates when you have active buffs.
- [ ] Numbers count down at real-time rate.
- [ ] Walking through a fog wall doesn't crash (player pointer flips during reload — your nil-checks handle it).
- [ ] Logging the IDs you see lines up with the SpEffect IDs in Paramdex.

## Exercises

1. Add a CSV-import for SpEffect names: `id,display_name`. Map IDs to readable text.
2. Color rows by `remaining`: green > 30s, yellow > 10s, red ≤ 5s.
3. Make the array read every 2 frames instead of every frame. Measure CPU usage difference (it'll be negligible — but you've now learned how to budget reads).

## Pitfalls

- **Bad offsets crash the game** — dereferencing a wrong pointer can write into protected memory if you read with a wrong pattern. Always read, never write. Wrap reads in `IsBadReadPtr` only as a last resort (it's deprecated; better to validate via SEH `__try/__except` if you must).
- **Hot reload of offsets** — when patches break things, you want to edit offsets without rebuilding. Move them to a JSON file loaded at init.
- **Threading** — ModEngine2 has worker threads. Don't share `buffs` vector across threads without a mutex.

## Next

[lesson-08-weakauras-tracker.md](lesson-08-weakauras-tracker.md)
