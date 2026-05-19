# ER Lesson 06 — Pattern (AOB) Scanning for Stable Globals

## Goal

Replace the hardcoded `eldenring.exe + 0x...` global from your Cheat Engine recon with an AOB scan that survives patches. By the end the DLL prints the runtime address of `WorldChrMan` without you having edited any version-specific number.

## Prereqs

- Lesson 05 checkpoint.
- A pointer-scan path from Lesson 01.

## Concepts

In x64 PE, a global access usually looks like:

```
48 8B 0D ?? ?? ?? ??    ; mov rcx, [rip + disp32]
```

The 4 bytes after `48 8B 0D` are a **relative** offset from the **next instruction** to the global. So:

```
global_address = instruction_address + 7 + sign_extend(*(int32*)(instruction_address + 3))
```

In x64dbg, find an instruction in the game that loads `WorldChrMan` (it'll be one of the writers/readers you discovered in CE recon). Copy ~20 bytes starting from a few bytes before that instruction — that's your signature.

## Steps

1. Add `src/pattern.cpp`:

   ```cpp
   #include "../include/log.hpp"
   #include <windows.h>
   #include <psapi.h>
   #include <vector>
   #include <optional>

   namespace buff {

   struct Module {
       uintptr_t base;
       size_t size;
   };

   Module get_main_module() {
       HMODULE h = GetModuleHandleA(nullptr);
       MODULEINFO mi{};
       GetModuleInformation(GetCurrentProcess(), h, &mi, sizeof(mi));
       return { (uintptr_t)mi.lpBaseOfDll, mi.SizeOfImage };
   }

   // Pattern format: "48 8B 0D ?? ?? ?? ?? 48 8B 49 08"
   static std::vector<int> parse_pattern(const char* p) {
       std::vector<int> out;
       while (*p) {
           while (*p == ' ') ++p;
           if (!*p) break;
           if (p[0] == '?' || p[0] == 'x') { out.push_back(-1); ++p; if (*p=='?'||*p=='x') ++p; }
           else {
               auto hex = [](char c){ return (c>='0'&&c<='9')?c-'0':(c>='a'&&c<='f')?c-'a'+10:(c>='A'&&c<='F')?c-'A'+10:0; };
               out.push_back(hex(p[0])*16 + hex(p[1]));
               p += 2;
           }
       }
       return out;
   }

   std::optional<uintptr_t> scan(const char* pattern) {
       auto pat = parse_pattern(pattern);
       auto mod = get_main_module();
       auto* mem = (uint8_t*)mod.base;
       for (size_t i = 0; i + pat.size() < mod.size; ++i) {
           bool ok = true;
           for (size_t j = 0; j < pat.size(); ++j) {
               if (pat[j] >= 0 && mem[i+j] != pat[j]) { ok = false; break; }
           }
           if (ok) return mod.base + i;
       }
       return std::nullopt;
   }

   // Reads the rip-relative target of `mov reg, [rip+disp32]` style instructions.
   uintptr_t resolve_rip_relative(uintptr_t instr, int disp_offset, int instr_size) {
       int32_t disp = *(int32_t*)(instr + disp_offset);
       return instr + instr_size + disp;
   }

   } // namespace buff
   ```

2. Add this to your `init` flow:

   ```cpp
   // Replace the pattern below with what you copied from x64dbg.
   // Example: a 7-byte mov rcx, [rip+disp32] followed by stable opcodes.
   const char* SIG_WORLDCHRMAN = "48 8B 0D ?? ?? ?? ?? 48 85 C9 74 ?? 48 8B 49 ??";

   auto found = buff::scan(SIG_WORLDCHRMAN);
   if (!found) { buff::log("WorldChrMan sig not found"); return; }
   uintptr_t instr = *found;
   uintptr_t global_ptr_addr = buff::resolve_rip_relative(instr, 3, 7);
   uintptr_t world_chr_man = *(uintptr_t*)global_ptr_addr;
   buff::log("WorldChrMan = " + std::to_string(world_chr_man));
   ```

3. Verify: launch via ModEngine2, log the value, alt-tab to Cheat Engine, jump to that address. You should see the `WorldChrMan` struct dissect view from Lesson 01.

## Checkpoint

- [ ] `scan` finds exactly one match (run a check that scans further and asserts second find = nullopt).
- [ ] The address derived matches what CE shows for the same pointer path.
- [ ] Restarting the game (which slides the base address) still yields a working pointer.

## Exercises

1. Add a "scan validator": after each scan, scan again starting one byte past the first hit; if a second hit exists, log a warning. (Tells you when the sig is too short.)
2. Cache scan results to disk keyed on `eldenring.exe`'s SHA256 — skip scans on subsequent launches.
3. Write a second signature for `PlayerIns`'s pointer chain. Combine them: `WorldChrMan + offset → PlayerIns`.

## Pitfalls

- **Multiple matches** — your signature is too generic. Add more stable bytes from the same function until unique.
- **Wildcards in the middle of opcodes** — only wildcard bytes you *know* are runtime-variable (relative disps, immediates compiled differently). Wildcarding opcodes makes the sig unstable.
- **Module timing** — if you scan before the game finishes loading `.text`, scans can miss. Scan after `D3D11.dll` is loaded (which means the renderer is up).

## Next

[lesson-07-read-buff-array.md](lesson-07-read-buff-array.md)
