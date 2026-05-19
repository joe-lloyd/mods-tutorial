#pragma once
#include <cstdint>

// Offsets and entry-size values are placeholders — replace with whatever your
// Cheat Engine recon (Lesson 01) found for the current Elden Ring build.
// Document the build version in offsets/eldenring_offsets.md.

namespace game {

struct SpEffectEntry {
    int32_t id;
    int32_t _pad0;
    float   remaining;
    float   _unk0;
    int32_t stack;
    int32_t _pad1;
    // pad up to the measured per-entry size
};

} // namespace game
