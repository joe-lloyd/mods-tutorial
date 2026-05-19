# Foundations 03 — Memory, Pointers, AOB Scanning

[← Prev: ImGui Mental Model](02-imgui-mental-model.md) · [↑ Index](../README.md) · [Next: Safety & EAC →](04-safety-eac-bans.md)

## Goal

Understand how to find game data in a running process and reach it reliably across patches. By the end you can: open Cheat Engine, find a value, follow pointer chains, dissect a struct, and write a stable Array-Of-Bytes (AOB) signature.

## Process address space (short version)

- Every process has a virtual address space. The game's `.exe` is loaded at a base address (usually `0x140000000` for x64 PE on Windows, but ASLR slides it).
- The exe is split into segments: `.text` (code), `.rdata` (constants), `.data` (mutable globals), `.bss`. Player state lives on the heap, referenced via globals or registers.
- A 64-bit pointer is 8 bytes, little-endian. `48 8B 0D ?? ?? ?? ??` is the byte signature for `mov rcx, [rip+disp32]` — you'll see this pattern often when the game loads a global.

## Static vs dynamic addresses

When you find HP in Cheat Engine, you get a **dynamic** address — it changes every launch. To stabilize:

1. Right-click → `Find out what writes to this address`. Run damage. CE shows the instruction that wrote. The instruction reads from a register, e.g. `mov [rcx+0x138], eax` — HP is at offset `0x138` of whatever `rcx` points to. That's the **player struct base + 0x138**.
2. Repeat: find what writes to `rcx`. Walk back until you hit a global or a register loaded from an instruction at a fixed offset in `.text`.
3. The static path becomes: `[exe_base + 0x3A1B2C0] → +0x68 → +0x138 = HP`. Stored as a CE "pointer scan" result.

## Why pointer chains break

A game patch can move:

- The global address (the `0x3A1B2C0` part).
- The struct layout (the offsets).

Offsets shift less than global addresses. To make a mod survive patches:

- Find a **unique instruction pattern** in `.text` that references the global (an AOB signature). At runtime, scan `.text` for the pattern, read the relative offset, compute the global. Now you don't care if the exe is bigger — you find the global by what touches it, not where it lives.
- Store offsets as named constants. When a patch shifts them, you change one number, not a whole chain.

## AOB (Array Of Bytes) signature basics

A signature is a sequence of bytes from the game's `.text`, with wildcards for parts that vary (relative addresses, immediates that change per build).

Example signature for "function that ticks player buffs" might look like:

```text
48 89 5C 24 ?? 48 89 74 24 ?? 57 48 83 EC 20 48 8B F9 E8 ?? ?? ?? ?? 48 8B D8
```

`??` = wildcard. The first stable opcodes form a fingerprint unique to that function.

**Rules of thumb:**

- Aim for 16–32 bytes of signature with as few wildcards as possible.
- Verify uniqueness — your scanner should find exactly 1 match in the loaded module. Two matches = signature too short.
- Avoid bytes that come from compiler choices (volatile stack offsets) — prefer opcodes and immediates that encode the function's logic.

You'll write a scanner in C++ in the Elden Ring track. For now, recognize the concept.

## Cheat Engine workflow you'll actually use

1. Attach to game.
2. First scan: `4 bytes`, exact value = your current health.
3. Take damage. Next scan with new value.
4. Repeat until ~1–10 results.
5. Right-click result → `Pointer scan for this address`. Save the resulting pointer paths.
6. To explore the struct: right-click → `Dissect data/structures`. CE shows surrounding offsets as floats, ints, pointers — guess what each field means.

## Structs to look for (Elden Ring, high level)

You won't memorize these now, but knowing what exists helps:

- `WorldChrMan` — the world's character manager. Has player and NPC pointers.
- `PlayerIns` (the player instance) — HP, FP, stamina at known offsets, plus a pointer to the buff/debuff list (the **SpEffect** array).
- `SpEffectManager` — the linked list / array of status effects active on a character. Each entry has a SpEffect ID (param row ID), remaining duration, stack count.

The WeakAuras tracker reads that SpEffect array each frame, looks up the IDs in a static table you'll build, and draws the matching icons.

## Exercises

1. In Cheat Engine attached to RE2R, find handgun ammo. Pointer-scan to a static path. Save the cheat table.
2. Take the instruction CE shows for "what writes to HP". Open the game in x64dbg, jump to that address, screenshot the surrounding 8 instructions. You're reading what the game does on damage.
3. Write down the bytes of those 8 instructions. Replace anything that looks like an address or stack offset with `??`. That's a draft signature for the damage handler.

## Pitfalls

- **Scanning for HP when it's a float** — RE games use floats for health bars; CE default is 4-byte int. Switch type or you'll find nothing.
- **Encrypted/encoded values** — some games store HP XORed against a key (DS3 did, Elden Ring doesn't for player HP but does for some script vars). If "Find what writes" shows an XOR/ROR, you're dealing with that.
- **Anti-debug** — Elden Ring's EAC kicks in if you attach a debugger while online. Always offline + ModEngine2 first.

## Next

[04-safety-eac-bans.md](04-safety-eac-bans.md)
