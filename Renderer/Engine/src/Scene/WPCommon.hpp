// Clean-room implementation from the WallpaperMachine spec p6-textures-packages.md; written without access to the original source.
#pragma once
#include <array>
#include <cstring>
#include <string_view>
#include <charconv>
#include "Fs/IBinaryStream.h"
#include "Utils/Logging.h"
#include "Core/StringHelper.hpp"

namespace wallpaper
{

// A nine-byte stamp is a family tag (`TEX`, `MDL`, ...), one free letter, four
// decimal digits and a NUL. Returns the number, or 0 when the family differs or the
// digits are missing; the free letter is not checked.
inline int32_t ReadVersion(std::string_view prefix, fs::IBinaryStream& file) {
    std::array<char, 9> stamp {};
    // A short read leaves the rest zero, which matches no family.
    file.Read(stamp.data(), stamp.size());
    if (prefix.size() > stamp.size() || std::memcmp(stamp.data(), prefix.data(), prefix.size()) != 0)
        return 0;
    // The digits start at the fifth character; text after them is ignored.
    const char* const first = stamp.data() + 4;
    const char* const last  = stamp.data() + stamp.size();
    const char*       end   = first;
    while (end != last && *end >= '0' && *end <= '9') ++end;
    int32_t number = 0;
    if (end == first || std::from_chars(first, end, number).ec != std::errc {}) {
        LOG_ERROR("bad version stamp \"%.*s\"", static_cast<int>(prefix.size()), prefix.data());
        return 0;
    }
    return number;
}

inline int32_t ReadTexVesion(fs::IBinaryStream& file) { return ReadVersion("TEX", file); }
inline int32_t ReadMDLVesion(fs::IBinaryStream& file) { return ReadVersion("MDL", file); }

} // namespace wallpaper
