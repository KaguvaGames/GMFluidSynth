// GMFluidSynth: SF3 -> SF2 conversion (see fs_sf3.h).
//
// SF3 layout (MuseScore / FluidSynth convention): same RIFF as SF2, ifil major = 3; a sample whose sampleType has bit
// 0x10 is an Ogg Vorbis stream (mono) stored at smpl bytes [start, end); its loop points count decoded frames from
// the sample's own start. Uncompressed samples keep SF2 meaning (frame indices into smpl).
#include "fs_sf3.h"

#include <cstdlib>
#include <cstring>

#define STB_VORBIS_HEADER_ONLY
#if defined(_MSC_VER)
#pragma warning(push, 0)
#elif defined(__clang__)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Weverything"
#elif defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wall"
#pragma GCC diagnostic ignored "-Wextra"
#pragma GCC diagnostic ignored "-Wpedantic"
#endif
#include "stb_vorbis.c"
#if defined(_MSC_VER)
#pragma warning(pop)
#elif defined(__clang__)
#pragma clang diagnostic pop
#elif defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

namespace fs
{
namespace
{
    constexpr std::uint16_t kTypeVorbis = 0x10;
    constexpr std::uint16_t kTypeRom = 0x8000;
    constexpr std::size_t kShdrSize = 46;
    constexpr std::uint32_t kPadFrames = 46;   // SF2 spec: at least 46 zero frames after each sample

    std::uint32_t rd32(const std::uint8_t* p) { return (std::uint32_t)p[0] | ((std::uint32_t)p[1] << 8) | ((std::uint32_t)p[2] << 16) | ((std::uint32_t)p[3] << 24); }
    std::uint16_t rd16(const std::uint8_t* p) { return (std::uint16_t)(p[0] | (p[1] << 8)); }
    void wr32(std::uint8_t* p, std::uint32_t v) { p[0] = (std::uint8_t)v; p[1] = (std::uint8_t)(v >> 8); p[2] = (std::uint8_t)(v >> 16); p[3] = (std::uint8_t)(v >> 24); }
    void wr16(std::uint8_t* p, std::uint16_t v) { p[0] = (std::uint8_t)v; p[1] = (std::uint8_t)(v >> 8); }
    bool is_id(const std::uint8_t* p, const char* id) { return std::memcmp(p, id, 4) == 0; }

    struct Chunk
    {
        const std::uint8_t* id = nullptr;   // 4 bytes
        const std::uint8_t* data = nullptr;
        std::uint32_t size = 0;
    };

    // Splits [p, p+n) into RIFF subchunks. Returns false when a chunk runs past the end.
    bool split(const std::uint8_t* p, std::size_t n, std::vector<Chunk>& out)
    {
        std::size_t pos = 0;
        while (pos + 8 <= n)
        {
            Chunk c;
            c.id = p + pos;
            c.size = rd32(p + pos + 4);
            if ((std::uint64_t)pos + 8 + c.size > n) return false;
            c.data = p + pos + 8;
            out.push_back(c);
            pos += 8 + (std::size_t)c.size + (c.size & 1);
        }
        return true;
    }

    void put_chunk(std::vector<std::uint8_t>& out, const char* id, const std::uint8_t* data, std::size_t size)
    {
        std::size_t at = out.size();
        out.resize(at + 8);
        std::memcpy(out.data() + at, id, 4);
        wr32(out.data() + at + 4, (std::uint32_t)size);
        if (size) out.insert(out.end(), data, data + size);
        if (size & 1) out.push_back(0);
    }

    // Starts a LIST chunk; returns where its size goes (finish with end_list)
    std::size_t begin_list(std::vector<std::uint8_t>& out, const char* type)
    {
        std::size_t at = out.size();
        out.resize(at + 12);
        std::memcpy(out.data() + at, "LIST", 4);
        std::memcpy(out.data() + at + 8, type, 4);
        return at;
    }

    void end_list(std::vector<std::uint8_t>& out, std::size_t at)
    {
        wr32(out.data() + at + 4, (std::uint32_t)(out.size() - at - 8));
    }
}

bool sf3_detect(const std::uint8_t* data, std::size_t size)
{
    if (size < 12 || !is_id(data, "RIFF") || !is_id(data + 8, "sfbk")) return false;
    // ifil is normally the first INFO subchunk, but scan the INFO list to be safe
    std::size_t pos = 12;
    while (pos + 12 <= size)
    {
        std::uint32_t csize = rd32(data + pos + 4);
        if (is_id(data + pos, "LIST") && is_id(data + pos + 8, "INFO"))
        {
            std::size_t end = pos + 8 + (std::size_t)csize;
            if (end > size) end = size;
            std::size_t q = pos + 12;
            while (q + 8 <= end)
            {
                std::uint32_t s = rd32(data + q + 4);
                if (is_id(data + q, "ifil") && s >= 4 && q + 12 <= size) return rd16(data + q + 8) == 3;
                q += 8 + (std::size_t)s + (s & 1);
            }
            return false;
        }
        pos += 8 + (std::size_t)csize + (csize & 1);
    }
    return false;
}

bool sf3_to_sf2(const std::uint8_t* data, std::size_t size, std::vector<std::uint8_t>& out, std::string& err)
{
    if (size < 12 || !is_id(data, "RIFF") || !is_id(data + 8, "sfbk")) { err = "not a SoundFont (no RIFF sfbk header)"; return false; }
    std::size_t riff_end = 8 + (std::size_t)rd32(data + 4);
    if (riff_end > size) riff_end = size;

    std::vector<Chunk> top;
    if (!split(data + 12, riff_end - 12, top)) { err = "truncated SoundFont"; return false; }

    const Chunk* info = nullptr;
    const Chunk* sdta = nullptr;
    const Chunk* pdta = nullptr;
    for (const Chunk& c : top)
    {
        if (!is_id(c.id, "LIST") || c.size < 4) continue;
        if (is_id(c.data, "INFO")) info = &c;
        else if (is_id(c.data, "sdta")) sdta = &c;
        else if (is_id(c.data, "pdta")) pdta = &c;
    }
    if (!info || !sdta || !pdta) { err = "SoundFont is missing its INFO, sdta or pdta list"; return false; }

    std::vector<Chunk> info_sub, sdta_sub, pdta_sub;
    if (!split(info->data + 4, info->size - 4, info_sub) || !split(sdta->data + 4, sdta->size - 4, sdta_sub) ||
        !split(pdta->data + 4, pdta->size - 4, pdta_sub))
    {
        err = "truncated SoundFont list";
        return false;
    }

    const Chunk* smpl = nullptr;
    for (const Chunk& c : sdta_sub) if (is_id(c.id, "smpl")) smpl = &c;
    const Chunk* shdr = nullptr;
    for (const Chunk& c : pdta_sub) if (is_id(c.id, "shdr")) shdr = &c;
    if (!shdr || shdr->size < kShdrSize || shdr->size % kShdrSize != 0) { err = "bad shdr chunk"; return false; }
    const std::uint8_t* sdata = smpl ? smpl->data : nullptr;
    const std::uint32_t ssize = smpl ? smpl->size : 0;

    // New sample data and headers
    std::vector<std::int16_t> pcm;
    std::vector<std::uint8_t> new_shdr(shdr->data, shdr->data + shdr->size);
    const std::size_t count = shdr->size / kShdrSize;
    for (std::size_t i = 0; i + 1 < count; ++i)   // the last record is the terminal "EOS"
    {
        std::uint8_t* h = new_shdr.data() + i * kShdrSize;
        std::uint32_t start = rd32(h + 20), end = rd32(h + 24), lstart = rd32(h + 28), lend = rd32(h + 32);
        std::uint16_t type = rd16(h + 44);
        if (type & kTypeRom)
        {
            // ROM sample: FluidSynth ignores it. Point it at nothing so no stale SF3 byte offset remains
            for (int k = 20; k < 36; k += 4) wr32(h + k, 0);
            wr16(h + 44, (std::uint16_t)(type & ~kTypeVorbis));
            continue;
        }

        std::uint32_t new_start = (std::uint32_t)pcm.size();
        if (type & kTypeVorbis)
        {
            std::uint32_t frames = 0;
            if (end > start && end <= ssize)
            {
                int channels = 0, rate = 0;
                short* decoded = nullptr;
                int n = stb_vorbis_decode_memory(sdata + start, (int)(end - start), &channels, &rate, &decoded);
                if (n < 0 || !decoded)
                {
                    if (decoded) std::free(decoded);
                    char name[21] = {0};
                    std::memcpy(name, h, 20);
                    err = std::string("could not decode the Ogg Vorbis sample '") + name + "'";
                    return false;
                }
                frames = (std::uint32_t)n;
                pcm.reserve(pcm.size() + frames + kPadFrames);
                for (std::uint32_t f = 0; f < frames; ++f) pcm.push_back(decoded[(std::size_t)f * (std::size_t)channels]);
                std::free(decoded);
            }
            wr32(h + 20, new_start);
            wr32(h + 24, new_start + frames);
            wr32(h + 28, new_start + (lstart < frames ? lstart : frames));
            wr32(h + 32, new_start + (lend < frames ? lend : frames));
            wr16(h + 44, (std::uint16_t)(type & ~kTypeVorbis));
        }
        else
        {
            // Plain 16-bit sample inside an SF3: copy its frames
            std::uint32_t frames = 0;
            if (end > start && (std::uint64_t)end * 2 <= ssize)
            {
                frames = end - start;
                const std::uint8_t* src = sdata + (std::size_t)start * 2;
                for (std::uint32_t f = 0; f < frames; ++f) pcm.push_back((std::int16_t)rd16(src + (std::size_t)f * 2));
            }
            auto rel = [&](std::uint32_t v) { return v >= start ? v - start : 0u; };
            wr32(h + 20, new_start);
            wr32(h + 24, new_start + frames);
            wr32(h + 28, new_start + rel(lstart));
            wr32(h + 32, new_start + rel(lend));
        }
        pcm.insert(pcm.end(), kPadFrames, 0);
    }

    // Write the SF2 image
    out.clear();
    out.reserve(pcm.size() * 2 + info->size + pdta->size + 64);
    out.resize(12);
    std::memcpy(out.data(), "RIFF", 4);
    std::memcpy(out.data() + 8, "sfbk", 4);

    std::size_t at = begin_list(out, "INFO");
    for (const Chunk& c : info_sub)
    {
        if (is_id(c.id, "ifil") && c.size >= 4)
        {
            std::uint8_t v[4];
            wr16(v, 2);
            wr16(v + 2, 1);   // 2.01: no sm24
            put_chunk(out, "ifil", v, 4);
        }
        else
        {
            char id[5] = {0};
            std::memcpy(id, c.id, 4);
            put_chunk(out, id, c.data, c.size);
        }
    }
    end_list(out, at);

    at = begin_list(out, "sdta");
    {
        std::vector<std::uint8_t> bytes(pcm.size() * 2);
        for (std::size_t i = 0; i < pcm.size(); ++i) wr16(bytes.data() + i * 2, (std::uint16_t)pcm[i]);
        put_chunk(out, "smpl", bytes.data(), bytes.size());
    }
    end_list(out, at);

    at = begin_list(out, "pdta");
    for (const Chunk& c : pdta_sub)
    {
        char id[5] = {0};
        std::memcpy(id, c.id, 4);
        if (is_id(c.id, "shdr")) put_chunk(out, "shdr", new_shdr.data(), new_shdr.size());
        else put_chunk(out, id, c.data, c.size);
    }
    end_list(out, at);

    wr32(out.data() + 4, (std::uint32_t)(out.size() - 8));
    return true;
}
}
