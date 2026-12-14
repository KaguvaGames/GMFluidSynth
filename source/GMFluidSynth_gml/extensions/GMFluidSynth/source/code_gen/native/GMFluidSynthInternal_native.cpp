// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMFluidSynthInternal_native.h"
#include "GMFluidSynthInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMFluidSynth_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMFluidSynth_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT double __EXT_NATIVE__fluidsynth_init(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: settings, type: optional<struct FluidSynthSettings>
    std::optional<gm_structs::FluidSynthSettings> settings = gm::wire::codec::readOptional<gm_structs::FluidSynthSettings>(__br);

    auto&& __result = fluidsynth_init(settings);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum FluidSynthError
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__fluidsynth_shutdown()
{
    fluidsynth_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__fluidsynth_is_initialized()
{
    auto&& __result = fluidsynth_is_initialized();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__fluidsynth_last_error()
{
    static std::string __result;
    __result = fluidsynth_last_error();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__fluidsynth_get_version()
{
    static std::string __result;
    __result = fluidsynth_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__fluidsynth_get_stats(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = fluidsynth_get_stats();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct FluidSynthStats
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__fluidsynth_device_count()
{
    auto&& __result = fluidsynth_device_count();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__fluidsynth_device_name(double index)
{
    static std::string __result;
    __result = fluidsynth_device_name(static_cast<std::int32_t>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__fluidsynth_set_gain(double gain)
{
    auto&& __result = fluidsynth_set_gain(static_cast<double>(gain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_get_gain()
{
    auto&& __result = fluidsynth_get_gain();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_set_paused(double paused)
{
    auto&& __result = fluidsynth_set_paused(static_cast<bool>(paused));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_set_polyphony(double voices)
{
    auto&& __result = fluidsynth_set_polyphony(static_cast<std::int32_t>(voices));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_set_interpolation(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: channel, type: Int32
    std::int32_t channel = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: method, type: enum FluidSynthInterpolation
    gm_enums::FluidSynthInterpolation method = gm::wire::codec::readValue<gm_enums::FluidSynthInterpolation>(__br);

    auto&& __result = fluidsynth_set_interpolation(channel, method);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_load(char* path, double reset_presets)
{
    auto&& __result = fluidsynth_soundfont_load(path, static_cast<bool>(reset_presets));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_load_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: reset_presets, type: Bool
    bool reset_presets = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = fluidsynth_soundfont_load_async(path, reset_presets, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: reset_presets, type: Bool
    bool reset_presets = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = fluidsynth_soundfont_load_buffer(data, offset, size, reset_presets);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_unload(double soundfont, double reset_presets)
{
    auto&& __result = fluidsynth_soundfont_unload(static_cast<std::int32_t>(soundfont), static_cast<bool>(reset_presets));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_is_valid(double soundfont)
{
    auto&& __result = fluidsynth_soundfont_is_valid(static_cast<std::int32_t>(soundfont));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__fluidsynth_soundfont_get_name(double soundfont)
{
    static std::string __result;
    __result = fluidsynth_soundfont_get_name(static_cast<std::int32_t>(soundfont));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_preset_count(double soundfont)
{
    auto&& __result = fluidsynth_soundfont_preset_count(static_cast<std::int32_t>(soundfont));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_get_preset(double soundfont, double index, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = fluidsynth_soundfont_get_preset(static_cast<std::int32_t>(soundfont), static_cast<std::int32_t>(index));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct FluidSynthPreset>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__fluidsynth_program_select(double channel, double soundfont, double bank, double program)
{
    auto&& __result = fluidsynth_program_select(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(soundfont), static_cast<std::int32_t>(bank), static_cast<std::int32_t>(program));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_program_change(double channel, double program)
{
    auto&& __result = fluidsynth_program_change(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(program));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_bank_select(double channel, double bank)
{
    auto&& __result = fluidsynth_bank_select(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(bank));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_channel_get_info(double channel, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = fluidsynth_channel_get_info(static_cast<std::int32_t>(channel));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct FluidSynthChannelInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__fluidsynth_note_on(double channel, double key, double velocity)
{
    auto&& __result = fluidsynth_note_on(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(key), static_cast<std::int32_t>(velocity));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_note_off(double channel, double key)
{
    auto&& __result = fluidsynth_note_off(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(key));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_key_is_down(double channel, double key)
{
    auto&& __result = fluidsynth_key_is_down(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(key));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_all_notes_off(double channel)
{
    auto&& __result = fluidsynth_all_notes_off(static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_all_sounds_off(double channel)
{
    auto&& __result = fluidsynth_all_sounds_off(static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_cc(double channel, double controller, double value)
{
    auto&& __result = fluidsynth_cc(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(controller), static_cast<std::int32_t>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_get_cc(double channel, double controller)
{
    auto&& __result = fluidsynth_get_cc(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(controller));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_pitch_bend(double channel, double value)
{
    auto&& __result = fluidsynth_pitch_bend(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_pitch_wheel_sens(double channel, double semitones)
{
    auto&& __result = fluidsynth_pitch_wheel_sens(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(semitones));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_channel_pressure(double channel, double value)
{
    auto&& __result = fluidsynth_channel_pressure(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_key_pressure(double channel, double key, double value)
{
    auto&& __result = fluidsynth_key_pressure(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(key), static_cast<std::int32_t>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_system_reset()
{
    auto&& __result = fluidsynth_system_reset();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_reverb_set_enabled(double enabled)
{
    auto&& __result = fluidsynth_reverb_set_enabled(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_reverb_set(double room_size, double damping, double width, double level)
{
    auto&& __result = fluidsynth_reverb_set(static_cast<double>(room_size), static_cast<double>(damping), static_cast<double>(width), static_cast<double>(level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_chorus_set_enabled(double enabled)
{
    auto&& __result = fluidsynth_chorus_set_enabled(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_chorus_set(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: voices, type: Int32
    std::int32_t voices = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: level, type: Float64
    double level = gm::wire::codec::readValue<double>(__br);

    // field: speed, type: Float64
    double speed = gm::wire::codec::readValue<double>(__br);

    // field: depth, type: Float64
    double depth = gm::wire::codec::readValue<double>(__br);

    // field: type, type: enum FluidSynthChorusType
    gm_enums::FluidSynthChorusType type = gm::wire::codec::readValue<gm_enums::FluidSynthChorusType>(__br);

    auto&& __result = fluidsynth_chorus_set(voices, level, speed, depth, type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_load(char* path)
{
    auto&& __result = fluidsynth_player_load(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = fluidsynth_player_load_buffer(data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_destroy(double player)
{
    auto&& __result = fluidsynth_player_destroy(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_is_valid(double player)
{
    auto&& __result = fluidsynth_player_is_valid(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_play(double player)
{
    auto&& __result = fluidsynth_player_play(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_stop(double player)
{
    auto&& __result = fluidsynth_player_stop(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_state(double player, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = fluidsynth_player_get_state(static_cast<std::int32_t>(player));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum FluidSynthPlayerState
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_set_loop(double player, double count)
{
    auto&& __result = fluidsynth_player_set_loop(static_cast<std::int32_t>(player), static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_set_tempo(double player, double multiplier)
{
    auto&& __result = fluidsynth_player_set_tempo(static_cast<std::int32_t>(player), static_cast<double>(multiplier));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_set_bpm(double player, double bpm)
{
    auto&& __result = fluidsynth_player_set_bpm(static_cast<std::int32_t>(player), static_cast<double>(bpm));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_bpm(double player)
{
    auto&& __result = fluidsynth_player_get_bpm(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_seek(double player, double tick)
{
    auto&& __result = fluidsynth_player_seek(static_cast<std::int32_t>(player), static_cast<std::int32_t>(tick));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_tick(double player)
{
    auto&& __result = fluidsynth_player_get_tick(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_total_ticks(double player)
{
    auto&& __result = fluidsynth_player_get_total_ticks(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_division(double player)
{
    auto&& __result = fluidsynth_player_get_division(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_set_end_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: player, type: Int32
    std::int32_t player = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = fluidsynth_player_set_end_callback(player, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_player_clear_end_callback(double player)
{
    auto&& __result = fluidsynth_player_clear_end_callback(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_render_midi_to_wav(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: midi_path, type: String
    std::string_view midi_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: wav_path, type: String
    std::string_view wav_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: options, type: optional<struct FluidSynthRenderOptions>
    std::optional<gm_structs::FluidSynthRenderOptions> options = gm::wire::codec::readOptional<gm_structs::FluidSynthRenderOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = fluidsynth_render_midi_to_wav(midi_path, wav_path, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__fluidsynth_render_midi_to_buffer(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: midi_path, type: String
    std::string_view midi_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: enum FluidSynthSampleFormat
    gm_enums::FluidSynthSampleFormat format = gm::wire::codec::readValue<gm_enums::FluidSynthSampleFormat>(__br);

    // field: options, type: optional<struct FluidSynthRenderOptions>
    std::optional<gm_structs::FluidSynthRenderOptions> options = gm::wire::codec::readOptional<gm_structs::FluidSynthRenderOptions>(__br);

    auto&& __result = fluidsynth_render_midi_to_buffer(midi_path, data, offset, format, options);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct FluidSynthRenderResult
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__fluidsynth_render_note_to_buffer(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: bank, type: Int32
    std::int32_t bank = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: program, type: Int32
    std::int32_t program = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Int32
    std::int32_t key = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: velocity, type: Int32
    std::int32_t velocity = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: hold_seconds, type: Float64
    double hold_seconds = gm::wire::codec::readValue<double>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: enum FluidSynthSampleFormat
    gm_enums::FluidSynthSampleFormat format = gm::wire::codec::readValue<gm_enums::FluidSynthSampleFormat>(__br);

    // field: options, type: optional<struct FluidSynthRenderOptions>
    std::optional<gm_structs::FluidSynthRenderOptions> options = gm::wire::codec::readOptional<gm_structs::FluidSynthRenderOptions>(__br);

    auto&& __result = fluidsynth_render_note_to_buffer(bank, program, key, velocity, hold_seconds, data, offset, format, options);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct FluidSynthRenderResult
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

