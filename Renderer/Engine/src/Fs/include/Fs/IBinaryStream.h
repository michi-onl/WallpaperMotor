#pragma once
#include <bit>
#include <cstdint>
#include <string>
#include <type_traits>
#include <vector>
#include "Core/NoCopyMove.hpp"
#include "Core/Literals.hpp"

namespace wallpaper
{
namespace fs
{

class IBinaryStream : NoCopy, NoMove {
    // Integers in the files this engine reads are little-endian and are read
    // straight into the value, so the host has to be little-endian too.
    static_assert(std::endian::native == std::endian::little,
                  "binary streams read little-endian values by copying them");

protected:
    // A value of the type's width from the current position, or 0 when fewer bytes
    // than that are left.
    template<typename T>
    T _ReadInt() {
        T value { 0 };
        if (Read(&value, sizeof(T)) != sizeof(T)) return T { 0 };
        return value;
    }

    // Every byte from the current position to the end, read straight into the container. A read
    // that is cut short gives back the room it did not fill.
    template<typename TBytes>
    TBytes _ReadAll() {
        const isize left = Size() - Tell();
        if (left <= 0) return {};
        TBytes bytes;
        bytes.resize(static_cast<usize>(left));
        const usize got = Read(bytes.data(), bytes.size());
        if (got < bytes.size()) {
            bytes.resize(got);
            bytes.shrink_to_fit();
        }
        return bytes;
    }

public:
    IBinaryStream()          = default;
    virtual ~IBinaryStream() = default;

    float ReadFloat() {
        float value { 0.0f };
        if (Read(&value, sizeof(value)) != sizeof(value)) return 0.0f;
        return value;
    }

    // Fixed-width little-endian integers; 0 when the stream holds fewer bytes than the width.
    i32 ReadInt32() {
        return _ReadInt<i32>();
    }
    u32 ReadUint32() {
        return _ReadInt<u32>();
    }

    // Every byte from the current position to the end.
    std::string ReadAllStr() {
        return _ReadAll<std::string>();
    }
    std::vector<u8> ReadAllBytes() {
        return _ReadAll<std::vector<u8>>();
    }

    // Back to the first byte.
    bool Rewind() {
        return SeekSet(0);
    }

    usize Usize() const noexcept {
        return static_cast<usize>(Size());
    }

    // The primitives a concrete stream supplies.
    // `Read` returns how many bytes it delivered; `Gets` behaves like fgets.
    virtual usize Read(void* buffer, usize sizeInByte)  = 0;
    virtual char* Gets(char* buffer, usize sizeStr)     = 0;
    virtual idx   Tell() const                          = 0;
    // Positioning: from the start, from here, from the end.
    virtual bool SeekSet(idx offset) = 0;
    virtual bool SeekCur(idx offset) = 0;
    virtual bool SeekEnd(idx offset) = 0;
    virtual isize Size() const       = 0;

protected:
    // Only the writing wrapper below reaches this.
    virtual usize Write_impl(const void* buffer, usize sizeInByte) = 0;
};

// A stream that can also be written. It inherits privately, so a caller of the
// writer never gets at the read side through it.
class IBinaryStreamW : IBinaryStream {
public:
    virtual ~IBinaryStreamW() = default;

    usize Write(const void* buffer, usize sizeInByte) {
        return Write_impl(buffer, sizeInByte);
    }
};

} // namespace fs
} // namespace wallpaper
