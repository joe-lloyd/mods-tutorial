# Elden Ring Offsets

Fill this in from your Cheat Engine recon in Lesson 01. Treat it as version-pinned.

## Build

- Game build: `<TBD — read from File Properties → Details → File version>`
- Recon date: `<YYYY-MM-DD>`
- ModEngine2 version: `<TBD>`

## Pointer paths

```
eldenring.exe + 0x????????   -> WorldChrMan
WorldChrMan  + 0x????        -> PlayerIns (main player)
PlayerIns    + 0x????        -> SpEffectManager
SpEffectManager + 0x????     -> entries pointer
SpEffectManager + 0x????     -> int32 count
```

## SpEffectEntry layout

```
+0x00  int32 sp_effect_id
+0x??  float remaining_seconds
+0x??  int32 stack
size:  ?? bytes per entry
```

## AOB signatures

Replace these placeholders with patterns extracted from x64dbg around the instructions that load each global.

```
WorldChrMan ref:
    "48 8B 0D ?? ?? ?? ?? 48 85 C9 74 ?? 48 8B 49 ??"
```

## History

Add a row each time you re-do the recon after a patch.

| Build | Date | What moved |
| --- | --- | --- |
| | | |
