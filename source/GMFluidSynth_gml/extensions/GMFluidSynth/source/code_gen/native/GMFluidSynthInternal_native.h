// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class FluidSynthError : std::int32_t
    {
        Ok = 0,
        NotInitialized = -1,
        AlreadyInitialized = -2,
        DeviceFailed = -3,
        SynthFailed = -4,
        InvalidHandle = -5,
        FileNotFound = -6,
        LoadFailed = -7,
        InvalidArgument = -8,
        Unsupported = -9,
        Busy = -10,
        BufferTooSmall = -11,
        WriteFailed = -12
    };

    enum class FluidSynthPlayerState : std::int32_t
    {
        Ready = 0,
        Playing = 1,
        Stopping = 2,
        Done = 3
    };

    enum class FluidSynthChorusType : std::int32_t
    {
        Sine = 0,
        Triangle = 1
    };

    enum class FluidSynthInterpolation : std::int32_t
    {
        None = 0,
        Linear = 1,
        FourthOrder = 4,
        SeventhOrder = 7
    };

    enum class FluidSynthSampleFormat : std::int32_t
    {
        S16 = 0,
        F32 = 1
    };

}


namespace gm_structs
{
    struct FluidSynthSettings;
    struct FluidSynthStats;
    struct FluidSynthPreset;
    struct FluidSynthChannelInfo;
    struct FluidSynthRenderOptions;
    struct FluidSynthRenderResult;

    struct FluidSynthSettings
    {
        std::optional<std::int32_t> sample_rate;
        std::optional<std::int32_t> buffer_frames;
        std::optional<std::int32_t> polyphony;
        std::optional<std::int32_t> device;
        std::optional<double> gain;
        std::optional<bool> reverb;
        std::optional<bool> chorus;
        std::optional<std::int32_t> cpu_cores;
    };

    struct FluidSynthStats
    {
        std::int32_t sample_rate;
        std::int32_t buffer_frames;
        std::int32_t voices;
        std::int32_t polyphony;
        std::int32_t soundfonts;
        std::int32_t players;
        std::int32_t players_playing;
        double dsp_load;
        double peak;
        std::int32_t underruns;
        double latency_ms;
        double frames_rendered;
    };

    struct FluidSynthPreset
    {
        std::int32_t bank;
        std::int32_t program;
        std::string name;
    };

    struct FluidSynthChannelInfo
    {
        std::int32_t soundfont;
        std::int32_t bank;
        std::int32_t program;
        std::string name;
    };

    struct FluidSynthRenderOptions
    {
        std::optional<std::int32_t> sample_rate;
        std::optional<double> gain;
        std::optional<bool> reverb;
        std::optional<bool> chorus;
        std::optional<double> tail_seconds;
        std::optional<double> max_seconds;
        std::optional<std::int32_t> loops;
        std::optional<bool> float_wav;
    };

    struct FluidSynthRenderResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::string path;
        std::int32_t frames;
        std::int32_t bytes;
        std::int32_t sample_rate;
        double seconds;
        double peak;
        double rms;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::FluidSynthSettings>(gm::byteio::IByteWriter& _buf, const gm_structs::FluidSynthSettings& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.buffer_frames);
        gm::wire::codec::writeValue(_buf, obj.polyphony);
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.gain);
        gm::wire::codec::writeValue(_buf, obj.reverb);
        gm::wire::codec::writeValue(_buf, obj.chorus);
        gm::wire::codec::writeValue(_buf, obj.cpu_cores);
    }

    template<>
    inline gm_structs::FluidSynthSettings readValue<gm_structs::FluidSynthSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FluidSynthSettings obj;
        obj.sample_rate = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.buffer_frames = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.polyphony = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.device = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.gain = gm::wire::codec::readOptional<double>(_buf);
        obj.reverb = gm::wire::codec::readOptional<bool>(_buf);
        obj.chorus = gm::wire::codec::readOptional<bool>(_buf);
        obj.cpu_cores = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FluidSynthStats>(gm::byteio::IByteWriter& _buf, const gm_structs::FluidSynthStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.buffer_frames);
        gm::wire::codec::writeValue(_buf, obj.voices);
        gm::wire::codec::writeValue(_buf, obj.polyphony);
        gm::wire::codec::writeValue(_buf, obj.soundfonts);
        gm::wire::codec::writeValue(_buf, obj.players);
        gm::wire::codec::writeValue(_buf, obj.players_playing);
        gm::wire::codec::writeValue(_buf, obj.dsp_load);
        gm::wire::codec::writeValue(_buf, obj.peak);
        gm::wire::codec::writeValue(_buf, obj.underruns);
        gm::wire::codec::writeValue(_buf, obj.latency_ms);
        gm::wire::codec::writeValue(_buf, obj.frames_rendered);
    }

    template<>
    inline gm_structs::FluidSynthStats readValue<gm_structs::FluidSynthStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FluidSynthStats obj;
        obj.sample_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.buffer_frames = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.voices = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.polyphony = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.soundfonts = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.players = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.players_playing = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.dsp_load = gm::wire::codec::readValue<double>(_buf);
        obj.peak = gm::wire::codec::readValue<double>(_buf);
        obj.underruns = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.latency_ms = gm::wire::codec::readValue<double>(_buf);
        obj.frames_rendered = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FluidSynthPreset>(gm::byteio::IByteWriter& _buf, const gm_structs::FluidSynthPreset& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.bank);
        gm::wire::codec::writeValue(_buf, obj.program);
        gm::wire::codec::writeValue(_buf, obj.name);
    }

    template<>
    inline gm_structs::FluidSynthPreset readValue<gm_structs::FluidSynthPreset>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FluidSynthPreset obj;
        obj.bank = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.program = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FluidSynthChannelInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::FluidSynthChannelInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.soundfont);
        gm::wire::codec::writeValue(_buf, obj.bank);
        gm::wire::codec::writeValue(_buf, obj.program);
        gm::wire::codec::writeValue(_buf, obj.name);
    }

    template<>
    inline gm_structs::FluidSynthChannelInfo readValue<gm_structs::FluidSynthChannelInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FluidSynthChannelInfo obj;
        obj.soundfont = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bank = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.program = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FluidSynthRenderOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::FluidSynthRenderOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.gain);
        gm::wire::codec::writeValue(_buf, obj.reverb);
        gm::wire::codec::writeValue(_buf, obj.chorus);
        gm::wire::codec::writeValue(_buf, obj.tail_seconds);
        gm::wire::codec::writeValue(_buf, obj.max_seconds);
        gm::wire::codec::writeValue(_buf, obj.loops);
        gm::wire::codec::writeValue(_buf, obj.float_wav);
    }

    template<>
    inline gm_structs::FluidSynthRenderOptions readValue<gm_structs::FluidSynthRenderOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FluidSynthRenderOptions obj;
        obj.sample_rate = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.gain = gm::wire::codec::readOptional<double>(_buf);
        obj.reverb = gm::wire::codec::readOptional<bool>(_buf);
        obj.chorus = gm::wire::codec::readOptional<bool>(_buf);
        obj.tail_seconds = gm::wire::codec::readOptional<double>(_buf);
        obj.max_seconds = gm::wire::codec::readOptional<double>(_buf);
        obj.loops = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.float_wav = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FluidSynthRenderResult>(gm::byteio::IByteWriter& _buf, const gm_structs::FluidSynthRenderResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.path);
        gm::wire::codec::writeValue(_buf, obj.frames);
        gm::wire::codec::writeValue(_buf, obj.bytes);
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.seconds);
        gm::wire::codec::writeValue(_buf, obj.peak);
        gm::wire::codec::writeValue(_buf, obj.rms);
    }

    template<>
    inline gm_structs::FluidSynthRenderResult readValue<gm_structs::FluidSynthRenderResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FluidSynthRenderResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.path = gm::wire::codec::readValue<std::string>(_buf);
        obj.frames = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bytes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.sample_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.seconds = gm::wire::codec::readValue<double>(_buf);
        obj.peak = gm::wire::codec::readValue<double>(_buf);
        obj.rms = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::FluidSynthSettings>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::FluidSynthStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::FluidSynthPreset>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::FluidSynthChannelInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::FluidSynthRenderOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::FluidSynthRenderResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

}

gm_enums::FluidSynthError fluidsynth_init(const std::optional<gm_structs::FluidSynthSettings>& settings);
void fluidsynth_shutdown();
bool fluidsynth_is_initialized();
std::string fluidsynth_last_error();
std::string fluidsynth_get_version();
gm_structs::FluidSynthStats fluidsynth_get_stats();
std::int32_t fluidsynth_device_count();
std::string fluidsynth_device_name(std::int32_t index);
std::int32_t fluidsynth_set_gain(double gain);
double fluidsynth_get_gain();
std::int32_t fluidsynth_set_paused(bool paused);
std::int32_t fluidsynth_set_polyphony(std::int32_t voices);
std::int32_t fluidsynth_set_interpolation(std::int32_t channel, gm_enums::FluidSynthInterpolation method);
std::int32_t fluidsynth_soundfont_load(std::string_view path, bool reset_presets);
std::int32_t fluidsynth_soundfont_load_async(std::string_view path, bool reset_presets, const gm::wire::GMFunction& callback);
std::int32_t fluidsynth_soundfont_load_buffer(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, bool reset_presets);
std::int32_t fluidsynth_soundfont_unload(std::int32_t soundfont, bool reset_presets);
bool fluidsynth_soundfont_is_valid(std::int32_t soundfont);
std::string fluidsynth_soundfont_get_name(std::int32_t soundfont);
std::int32_t fluidsynth_soundfont_preset_count(std::int32_t soundfont);
std::optional<gm_structs::FluidSynthPreset> fluidsynth_soundfont_get_preset(std::int32_t soundfont, std::int32_t index);
std::int32_t fluidsynth_program_select(std::int32_t channel, std::int32_t soundfont, std::int32_t bank, std::int32_t program);
std::int32_t fluidsynth_program_change(std::int32_t channel, std::int32_t program);
std::int32_t fluidsynth_bank_select(std::int32_t channel, std::int32_t bank);
std::optional<gm_structs::FluidSynthChannelInfo> fluidsynth_channel_get_info(std::int32_t channel);
std::int32_t fluidsynth_note_on(std::int32_t channel, std::int32_t key, std::int32_t velocity);
std::int32_t fluidsynth_note_off(std::int32_t channel, std::int32_t key);
bool fluidsynth_key_is_down(std::int32_t channel, std::int32_t key);
std::int32_t fluidsynth_all_notes_off(std::int32_t channel);
std::int32_t fluidsynth_all_sounds_off(std::int32_t channel);
std::int32_t fluidsynth_cc(std::int32_t channel, std::int32_t controller, std::int32_t value);
std::int32_t fluidsynth_get_cc(std::int32_t channel, std::int32_t controller);
std::int32_t fluidsynth_pitch_bend(std::int32_t channel, std::int32_t value);
std::int32_t fluidsynth_pitch_wheel_sens(std::int32_t channel, std::int32_t semitones);
std::int32_t fluidsynth_channel_pressure(std::int32_t channel, std::int32_t value);
std::int32_t fluidsynth_key_pressure(std::int32_t channel, std::int32_t key, std::int32_t value);
std::int32_t fluidsynth_system_reset();
std::int32_t fluidsynth_reverb_set_enabled(bool enabled);
std::int32_t fluidsynth_reverb_set(double room_size, double damping, double width, double level);
std::int32_t fluidsynth_chorus_set_enabled(bool enabled);
std::int32_t fluidsynth_chorus_set(std::int32_t voices, double level, double speed, double depth, gm_enums::FluidSynthChorusType type);
std::int32_t fluidsynth_player_load(std::string_view path);
std::int32_t fluidsynth_player_load_buffer(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t fluidsynth_player_destroy(std::int32_t player);
bool fluidsynth_player_is_valid(std::int32_t player);
std::int32_t fluidsynth_player_play(std::int32_t player);
std::int32_t fluidsynth_player_stop(std::int32_t player);
gm_enums::FluidSynthPlayerState fluidsynth_player_get_state(std::int32_t player);
std::int32_t fluidsynth_player_set_loop(std::int32_t player, std::int32_t count);
std::int32_t fluidsynth_player_set_tempo(std::int32_t player, double multiplier);
std::int32_t fluidsynth_player_set_bpm(std::int32_t player, double bpm);
double fluidsynth_player_get_bpm(std::int32_t player);
std::int32_t fluidsynth_player_seek(std::int32_t player, std::int32_t tick);
std::int32_t fluidsynth_player_get_tick(std::int32_t player);
std::int32_t fluidsynth_player_get_total_ticks(std::int32_t player);
std::int32_t fluidsynth_player_get_division(std::int32_t player);
std::int32_t fluidsynth_player_set_end_callback(std::int32_t player, const gm::wire::GMFunction& callback);
std::int32_t fluidsynth_player_clear_end_callback(std::int32_t player);
std::int32_t fluidsynth_render_midi_to_wav(std::string_view midi_path, std::string_view wav_path, const std::optional<gm_structs::FluidSynthRenderOptions>& options, const gm::wire::GMFunction& callback);
gm_structs::FluidSynthRenderResult fluidsynth_render_midi_to_buffer(std::string_view midi_path, gm::wire::GMBuffer data, std::int32_t offset, gm_enums::FluidSynthSampleFormat format, const std::optional<gm_structs::FluidSynthRenderOptions>& options);
gm_structs::FluidSynthRenderResult fluidsynth_render_note_to_buffer(std::int32_t bank, std::int32_t program, std::int32_t key, std::int32_t velocity, double hold_seconds, gm::wire::GMBuffer data, std::int32_t offset, gm_enums::FluidSynthSampleFormat format, const std::optional<gm_structs::FluidSynthRenderOptions>& options);
