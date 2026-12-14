// GMFluidSynth: SoundFont 3 (.sf3, Ogg Vorbis samples) -> SoundFont 2 conversion in memory.
//
// FluidSynth reads SF3 only through libsndfile (+ libogg/libvorbis, three more LGPL/BSD libraries per platform). We
// decode the Vorbis samples with stb_vorbis instead and hand FluidSynth a plain SF2 image, so the shipped FluidSynth
// library stays small and identical on every platform.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace fs
{
    // True when the data starts like a SoundFont whose ifil version major is 3
    bool sf3_detect(const std::uint8_t* data, std::size_t size);

    // Converts a whole SF3 file image to an SF2 image. On failure returns false and sets err.
    bool sf3_to_sf2(const std::uint8_t* data, std::size_t size, std::vector<std::uint8_t>& out, std::string& err);
}
