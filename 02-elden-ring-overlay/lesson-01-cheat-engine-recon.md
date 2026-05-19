# ER Lesson 01 — Cheat Engine Recon: Find the Buff Array

## Goal

Manually locate, in a running offline-modded Elden Ring, the address of the player's `SpEffectManager` and the layout of one buff entry. You won't write code yet — you're collecting the field map your DLL will rely on later.

## Prereqs

- Foundations 1–4 done.
- ModEngine2 installed and launching Elden Ring offline.

## Steps

1. Launch Elden Ring via `launchmod_eldenring.bat`. Confirm "Offline play" in the bottom corner.
2. Load any character into the open world. Save first.
3. Open Cheat Engine. `File → Open Process → eldenring.exe`.
4. Find your HP. `4 Bytes`, value = current HP. Take damage, narrow until 1 result. Right-click → `Find out what writes to this address`. Aggro something so HP changes. The instruction window will show `mov [rax+0x138], ecx` or similar — note the **offset** (`0x138`).
5. Take the register the instruction wrote to (e.g. `rax`). Pointer-scan from the address. CE produces a list of pointer paths. Find one rooted at `eldenring.exe + 0x...` with 3–5 hops. That's the path to `PlayerIns`.
6. Apply Golden Vow (or any flask-buffable spell). Confirm in Cheat Engine the buff is active in-game.
7. Right-click `PlayerIns` (the base address you've now stabilized) → `Dissect data/structures`. Expand by setting struct size to 0x1000. Scroll. Look for:
   - 4 floats that are 0–1 ratios — those are status bars (rot, frost, etc.).
   - A `pointer` field at some offset that, when followed, leads to a struct with `count`, `capacity`, and an inline array — that's your candidate `SpEffectManager`.
8. Follow the pointer. Dissect the target struct. You're looking for an array of `{int32 sp_effect_id, float remaining, float ?, int32 stack}` records. The exact layout varies; reverse it by:
   - Applying a buff with a known ID (Golden Vow is `4270`).
   - Searching the struct for that ID. The hit tells you the record's first field.
   - Walking forward 4 bytes at a time, observing which value ticks down — that's `remaining`.
9. Write the offsets into [`offsets/eldenring_offsets.md`](offsets/eldenring_offsets.md) (create the file). Format:

   ```
   eldenring.exe + 0x???????? -> +0x?? -> ... -> PlayerIns
   PlayerIns + 0x138    : float current_hp
   PlayerIns + 0x???    : float* sp_effect_manager
   SpEffectManager + 0x???   : int32 count
   SpEffectManager + 0x???   : SpEffectEntry array[count]
   SpEffectEntry size       : ?? bytes
   SpEffectEntry + 0x00     : int32 sp_effect_id
   SpEffectEntry + 0x??     : float remaining_seconds
   ```

   The exact bytes will differ for your build. This is *your* map.

## Checkpoint

- [ ] You can damage yourself and watch HP change in CE.
- [ ] You can apply Golden Vow and see `4270` appear in the dissect view at a deterministic offset.
- [ ] You have a written list of every offset you'll need.
- [ ] The pointer path from `eldenring.exe + base` to `PlayerIns` is saved as a CE pointer scan.

## Exercises

1. Repeat for **scarlet rot buildup** (a buildup is a float 0..1 on `PlayerIns`, separate from the SpEffect entry that fires when it caps).
2. Find one buff that has a stack count (e.g. Crimson Tear) and confirm `stack` field location.
3. Apply Golden Vow twice in different ways (talisman + spell? — vanilla doesn't allow double, so try Flask + Golden Vow). Watch the entries to confirm whether two SpEffect IDs occupy the array simultaneously.

## Pitfalls

- **DS3 nostalgia traps** — Elden Ring's struct layout is *not* the same as DS3. Don't trust DS3 cheat tables verbatim.
- **CE's pointer scanner is slow** — limit max level to 4, max offset to 0x2000, single thread. Save the scan results before running again.
- **Patches invalidate your scan** — write down the exact game build (`eldenring.exe` File Properties → Details → File version) next to your offsets. When the game patches, you'll need to redo Step 5.

## Next

[lesson-02-cpp-dll-toolchain.md](lesson-02-cpp-dll-toolchain.md)
