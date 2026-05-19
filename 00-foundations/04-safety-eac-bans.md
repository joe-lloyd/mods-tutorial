# Foundations 04 — Safety, EAC, and Not Getting Banned

## Goal

Internalize the rules so you never accidentally inject into an online session.

## The two-track rule

| Game | Anti-cheat | Online concern | Launcher to use |
| --- | --- | --- | --- |
| Elden Ring | Easy Anti-Cheat (EAC) | **Yes — bans permanent** | `launchmod_eldenring.bat` (ModEngine2) or Seamless Co-op launcher |
| RE2R | None | No | Steam normal |
| RE3R | None | No | Steam normal |
| RE Requiem | (Check at install — assume EAC until verified) | Likely none for SP | Steam normal for SP only |

If Requiem turns out to ship with anti-cheat, treat it like Elden Ring.

## Elden Ring specifics

- EAC starts when `start_protected_game.exe` runs. ModEngine2 launches `eldenring.exe` directly, **bypassing** EAC for that session. You stay offline because EAC isn't running, so matchmaking won't connect — that's the safety.
- Never run the Steam Play button while you have mod DLLs (`dinput8.dll`, `dxgi.dll`, etc.) in the game folder. Steam launches the EAC-protected path; EAC inspects loaded DLLs; ban.
- Patches re-enable EAC checks. After any Elden Ring update, run ModEngine2's launcher first, never Steam.
- Save files are cross-pollinating: an offline save can sync to online if you ever log in normally. Use a **separate save slot** for modded play, and back up `%APPDATA%\\EldenRing\\<steamid>\\` before each session.

## Steam family / shared accounts

If your account is shared via Family Sharing, a ban affects your library access for the borrowing account too. Use your own account, not someone else's.

## DLL injection hygiene

- Build your DLL as **Release x64**. Debug builds depend on debug CRT DLLs that aren't on a clean Windows install.
- Sign nothing. Don't pretend to be a Microsoft DLL — won't fool EAC and looks worse if reported.
- Strip your DLL of unused exports. Smaller surface, fewer false flags from antivirus.
- Don't network from your mod. No HTTP, no telemetry. EAC inspects suspicious sockets and AV will flag you.

## Save safety

- Back up `%APPDATA%\\EldenRing\\<steamid>\\ER0000.sl2` before each session. It's a single file. Copy to a dated folder.
- RE Engine saves live in `%APPDATA%\\Roaming\\re2\\remote\\<steamid>\\` (and `re3`, etc.). Same routine.
- Cloud sync will overwrite local saves on next launch. If you restore a backup, **launch Steam offline** first, copy the file in, then go online.

## Antivirus

Cheat Engine, MinHook-based DLLs, and most loaders trigger Defender and AV. Two safe responses:

1. Add the modding folder to Defender exclusions.
2. Verify SHA256 of downloaded tools against the project's GitHub release page before excluding.

Do **not** disable Defender entirely — exclude the folder only.

## Reporting & getting unbanned

There is no appeals process for FromSoftware EAC bans that succeed. Don't gamble.

## Checkpoint

- [ ] You have a save backup folder for each game
- [ ] You can name, from memory, which launcher to use for Elden Ring
- [ ] You understand why your mod DLL must never sit next to `eldenring.exe` during a Steam-button launch

## Next

You're done with foundations. Pick the track:

- Easier ramp: [01-re-engine-reframework/lesson-01-install-reframework.md](../01-re-engine-reframework/lesson-01-install-reframework.md)
- Bigger goal: [02-elden-ring-overlay/lesson-01-cheat-engine-recon.md](../02-elden-ring-overlay/lesson-01-cheat-engine-recon.md)

Recommended: do RE first. ImGui muscle memory transfers directly.
