// GMFluidSynth: the GML API (generated declarations in code_gen/native/GMFluidSynthInternal_native.h).
// Thin layer: checks arguments, converts types, calls the engine (fs_engine.*).
#include "GMFluidSynth_native.h"
#include "fs_engine.h"

#include <fluidsynth.h>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <list>
#include <memory>
#include <mutex>
#include <string>
#include <thread>

#if defined(_WIN32)
#include <windows.h>
#endif

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

#define GMFLUIDSYNTH_VERSION "0.1.0"

namespace
{
    fs::Engine& E() { return fs::Engine::get(); }

    std::int32_t fail(fs::Err e, const std::string& what)
    {
        E().set_error(what);
        return (std::int32_t)e;
    }

    bool is_finite_value(double v) { return std::isfinite(v); }
    bool chan_ok(std::int32_t c) { return c >= 0 && c <= 15; }
    bool val7(std::int32_t v) { return v >= 0 && v <= 127; }

#define FS_REQUIRE_INIT()                                                                        \
    do { if (!E().running()) return fail(fs::NotInitialized, "not initialized (call fluidsynth_init)"); } while (0)

    std::int32_t from_fluid(int r, const char* what)
    {
        if (r == FLUID_OK) return fs::Ok;
        return fail(fs::InvalidArgument, std::string(what) + " failed");
    }

    // Worker threads (async loads and renders), joined at shutdown
    std::mutex g_workers_mtx;
    std::list<std::thread> g_workers;

    template<class Fn>
    void spawn(Fn&& fn)
    {
        std::lock_guard<std::mutex> lk(g_workers_mtx);
        g_workers.emplace_back(std::forward<Fn>(fn));
    }

    void join_workers()
    {
        std::list<std::thread> w;
        {
            std::lock_guard<std::mutex> lk(g_workers_mtx);
            w.swap(g_workers);
        }
        for (auto& t : w) if (t.joinable()) t.join();
    }

    // Copies [offset, offset+size) of a GameMaker buffer
    bool slice(const GMBuffer& b, std::int32_t offset, std::int32_t size, std::vector<std::uint8_t>& out)
    {
        if (!b.data() || offset < 0 || size <= 0 || (std::uint64_t)offset + (std::uint64_t)size > b.length()) return false;
        const auto* p = static_cast<const std::uint8_t*>(b.data()) + offset;
        out.assign(p, p + size);
        return true;
    }

    fs::RenderPlan make_plan(const std::optional<FluidSynthRenderOptions>& options)
    {
        fs::RenderPlan plan;
        plan.soundfonts = E().sf_sources();
        plan.fx = E().fx_params();
        fs::RenderOptions& o = plan.opt;
        o.sample_rate = 44100;
        o.gain = E().gain();
        o.reverb = E().reverb_on();
        o.chorus = E().chorus_on();
        if (options)
        {
            if (options->sample_rate) o.sample_rate = *options->sample_rate;
            if (options->gain) o.gain = *options->gain;
            if (options->reverb) o.reverb = *options->reverb;
            if (options->chorus) o.chorus = *options->chorus;
            if (options->tail_seconds) o.tail_seconds = *options->tail_seconds;
            if (options->max_seconds) o.max_seconds = *options->max_seconds;
            if (options->loops) o.loops = *options->loops;
            if (options->float_wav) o.float_wav = *options->float_wav;
        }
        return plan;
    }

    bool plan_ok(const fs::RenderPlan& p, std::string& why)
    {
        const fs::RenderOptions& o = p.opt;
        if (o.sample_rate < 8000 || o.sample_rate > 192000) { why = "sample_rate must be 8000..192000"; return false; }
        if (!is_finite_value(o.gain) || o.gain < 0 || o.gain > 10) { why = "gain must be 0..10"; return false; }
        if (!is_finite_value(o.tail_seconds) || o.tail_seconds < 0 || o.tail_seconds > 60) { why = "tail_seconds must be 0..60"; return false; }
        if (!is_finite_value(o.max_seconds) || o.max_seconds <= 0 || o.max_seconds > 3600) { why = "max_seconds must be > 0 and <= 3600"; return false; }
        if (o.loops < 1) { why = "loops must be >= 1 (a render cannot loop forever)"; return false; }
        if (p.soundfonts.empty()) { why = "no SoundFont loaded"; return false; }
        return true;
    }

    FluidSynthRenderResult to_gml(const fs::RenderResult& r)
    {
        FluidSynthRenderResult g{};
        g.success = r.success;
        g.error = (std::int32_t)r.error;
        g.message = r.message;
        g.path = r.path;
        g.frames = (std::int32_t)r.frames;
        g.bytes = (std::int32_t)r.bytes;
        g.sample_rate = r.sample_rate;
        g.seconds = r.seconds;
        g.peak = r.peak;
        g.rms = r.rms;
        return g;
    }

    FluidSynthRenderResult render_error(fs::Err e, const std::string& msg)
    {
        E().set_error(msg);
        fs::RenderResult r;
        r.error = e;
        r.message = msg;
        return to_gml(r);
    }

    // Writes float frames into a GameMaker buffer as s16 or f32
    fs::RenderResult render_to_buffer(const fs::RenderPlan& plan, const fs::RenderMidi* midi, const fs::RenderNote* note,
                                      GMBuffer& data, std::int32_t offset, FluidSynthSampleFormat format)
    {
        const bool f32 = format == FluidSynthSampleFormat::F32;
        const std::int64_t frame_bytes = f32 ? 8 : 4;
        auto* base = static_cast<std::uint8_t*>(data.data()) + offset;
        const std::int64_t capacity = (std::int64_t)(data.length() - (std::uint64_t)offset) / frame_bytes;
        std::int64_t written = 0;
        fs::RenderSink sink = [&](const float* lr, int frames) -> int
        {
            int n = (int)std::min<std::int64_t>(frames, capacity - written);
            for (int i = 0; i < n * 2; ++i)
            {
                float v = lr[i];
                std::uint8_t* dst = base + (written * 2 + i) * (f32 ? 4 : 2);
                if (f32) std::memcpy(dst, &v, 4);
                else
                {
                    float c = v < -1.f ? -1.f : v > 1.f ? 1.f : v;
                    std::int16_t s = (std::int16_t)std::lrint(c * 32767.f);
                    std::memcpy(dst, &s, 2);
                }
            }
            written += n;
            return n;
        };
        fs::RenderResult r = fs::render_run(plan, midi, note, sink);
        r.bytes = written * frame_bytes;
        return r;
    }

    std::FILE* open_write_utf8(const std::string& path)
    {
#if defined(_WIN32)
        int n = MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, nullptr, 0);
        std::wstring w(n > 0 ? (std::size_t)n : 1u, L'\0');
        if (n > 0) MultiByteToWideChar(CP_UTF8, 0, path.c_str(), -1, &w[0], n);
        return _wfopen(w.c_str(), L"wb");
#else
        return std::fopen(path.c_str(), "wb");
#endif
    }

    // WAV file writer (16-bit PCM or 32-bit float), sizes patched at the end
    struct WavWriter
    {
        std::FILE* f = nullptr;
        bool f32 = false;
        int rate = 44100;
        std::int64_t data_bytes = 0;
        bool ok = true;

        static void put32(std::uint8_t* p, std::uint32_t v) { for (int i = 0; i < 4; ++i) p[i] = (std::uint8_t)(v >> (8 * i)); }
        static void put16(std::uint8_t* p, std::uint16_t v) { p[0] = (std::uint8_t)v; p[1] = (std::uint8_t)(v >> 8); }

        void header()
        {
            std::uint8_t h[44] = {0};
            const int bps = f32 ? 4 : 2;
            std::memcpy(h, "RIFF", 4);
            put32(h + 4, (std::uint32_t)(36 + data_bytes));
            std::memcpy(h + 8, "WAVEfmt ", 8);
            put32(h + 16, 16);
            put16(h + 20, (std::uint16_t)(f32 ? 3 : 1));
            put16(h + 22, 2);
            put32(h + 24, (std::uint32_t)rate);
            put32(h + 28, (std::uint32_t)(rate * 2 * bps));
            put16(h + 32, (std::uint16_t)(2 * bps));
            put16(h + 34, (std::uint16_t)(bps * 8));
            std::memcpy(h + 36, "data", 4);
            put32(h + 40, (std::uint32_t)data_bytes);
            std::fseek(f, 0, SEEK_SET);
            if (std::fwrite(h, 1, 44, f) != 44) ok = false;
            std::fseek(f, 0, SEEK_END);
        }

        int write(const float* lr, int frames)
        {
            if (!ok) return 0;
            if (f32)
            {
                if (std::fwrite(lr, sizeof(float), (std::size_t)frames * 2, f) != (std::size_t)frames * 2) ok = false;
                else data_bytes += (std::int64_t)frames * 8;
            }
            else
            {
                std::int16_t tmp[512];
                int done = 0;
                while (done < frames)
                {
                    int n = std::min(256, frames - done);
                    for (int i = 0; i < n * 2; ++i)
                    {
                        float c = lr[done * 2 + i];
                        c = c < -1.f ? -1.f : c > 1.f ? 1.f : c;
                        tmp[i] = (std::int16_t)std::lrint(c * 32767.f);
                    }
                    if (std::fwrite(tmp, sizeof(std::int16_t), (std::size_t)n * 2, f) != (std::size_t)n * 2) { ok = false; break; }
                    done += n;
                }
                data_bytes += (std::int64_t)done * 4;
            }
            if (data_bytes > 0xFFFF0000LL) ok = false;   // WAV size limit
            return ok ? frames : 0;
        }
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// Engine
// ---------------------------------------------------------------------------------------------------------------------

FluidSynthError fluidsynth_init(const std::optional<FluidSynthSettings>& settings)
{
    fs::Settings s;
    if (settings)
    {
        if (settings->sample_rate) s.sample_rate = *settings->sample_rate;
        if (settings->buffer_frames) s.buffer_frames = *settings->buffer_frames;
        if (settings->polyphony) s.polyphony = *settings->polyphony;
        if (settings->device) s.device = *settings->device;
        if (settings->gain) s.gain = (float)*settings->gain;
        if (settings->reverb) s.reverb = *settings->reverb;
        if (settings->chorus) s.chorus = *settings->chorus;
        if (settings->cpu_cores) s.cpu_cores = *settings->cpu_cores;
    }
    if (s.sample_rate < 8000 || s.sample_rate > 192000) return (FluidSynthError)fail(fs::InvalidArgument, "sample_rate must be 8000..192000");
    if (s.buffer_frames < 32 || s.buffer_frames > 8192) return (FluidSynthError)fail(fs::InvalidArgument, "buffer_frames must be 32..8192");
    if (s.polyphony < 1 || s.polyphony > 65535) return (FluidSynthError)fail(fs::InvalidArgument, "polyphony must be 1..65535");
    if (!is_finite_value(s.gain) || s.gain < 0 || s.gain > 10) return (FluidSynthError)fail(fs::InvalidArgument, "gain must be 0..10");
    if (s.cpu_cores < 1 || s.cpu_cores > 256) return (FluidSynthError)fail(fs::InvalidArgument, "cpu_cores must be 1..256");
    return (FluidSynthError)E().init(s);
}

void fluidsynth_shutdown()
{
    join_workers();
    E().shutdown();
}

bool fluidsynth_is_initialized() { return E().running(); }

std::string fluidsynth_last_error() { return E().last_error(); }

std::string fluidsynth_get_version()
{
    return std::string("GMFluidSynth " GMFLUIDSYNTH_VERSION " (FluidSynth ") + fluid_version_str() + ")";
}

FluidSynthStats fluidsynth_get_stats()
{
    fs::Stats st = E().stats();
    FluidSynthStats r{};
    r.sample_rate = st.sample_rate;
    r.buffer_frames = st.buffer_frames;
    r.voices = st.voices;
    r.polyphony = st.polyphony;
    r.soundfonts = st.soundfonts;
    r.players = st.players;
    r.players_playing = st.players_playing;
    r.dsp_load = st.dsp_load;
    r.peak = st.peak;
    r.underruns = st.underruns;
    r.latency_ms = st.latency_ms;
    r.frames_rendered = st.frames_rendered;
    return r;
}

std::int32_t fluidsynth_device_count() { return E().device_count(); }

std::string fluidsynth_device_name(std::int32_t index) { return E().device_name(index); }

std::int32_t fluidsynth_set_gain(double gain)
{
    FS_REQUIRE_INIT();
    if (!is_finite_value(gain) || gain < 0 || gain > 10) return fail(fs::InvalidArgument, "gain must be 0..10");
    E().set_gain((float)gain);
    return fs::Ok;
}

double fluidsynth_get_gain() { return E().gain(); }

std::int32_t fluidsynth_set_paused(bool paused)
{
    FS_REQUIRE_INIT();
    E().set_paused(paused);
    return fs::Ok;
}

std::int32_t fluidsynth_set_polyphony(std::int32_t voices)
{
    FS_REQUIRE_INIT();
    if (voices < 1 || voices > 65535) return fail(fs::InvalidArgument, "voices must be 1..65535");
    return from_fluid(fluid_synth_set_polyphony(E().synth(), voices), "fluid_synth_set_polyphony");
}

std::int32_t fluidsynth_set_interpolation(std::int32_t channel, FluidSynthInterpolation method)
{
    FS_REQUIRE_INIT();
    if (channel != -1 && !chan_ok(channel)) return fail(fs::InvalidArgument, "channel must be -1 or 0..15");
    int m = (int)method;
    if (m != 0 && m != 1 && m != 4 && m != 7) return fail(fs::InvalidArgument, "unknown interpolation");
    return from_fluid(fluid_synth_set_interp_method(E().synth(), channel, m), "fluid_synth_set_interp_method");
}

// ---------------------------------------------------------------------------------------------------------------------
// SoundFonts
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t fluidsynth_soundfont_load(std::string_view path, bool reset_presets)
{
    FS_REQUIRE_INIT();
    if (path.empty()) return fail(fs::InvalidArgument, "empty path");
    return E().sf_load_file(std::string(path), reset_presets);
}

std::int32_t fluidsynth_soundfont_load_async(std::string_view path, bool reset_presets, const GMFunction& callback)
{
    FS_REQUIRE_INIT();
    if (path.empty()) return fail(fs::InvalidArgument, "empty path");
    std::string p(path);
    GMFunction cb = callback;
    spawn([p, reset_presets, cb]()
    {
        int r = E().sf_load_file(p, reset_presets);
        if (cb) cb.call(r);
    });
    return fs::Ok;
}

std::int32_t fluidsynth_soundfont_load_buffer(GMBuffer data, std::int32_t offset, std::int32_t size, bool reset_presets)
{
    FS_REQUIRE_INIT();
    std::vector<std::uint8_t> bytes;
    if (!slice(data, offset, size, bytes)) return fail(fs::InvalidArgument, "offset / size outside the buffer");
    return E().sf_load_memory(std::move(bytes), "buffer", reset_presets);
}

std::int32_t fluidsynth_soundfont_unload(std::int32_t soundfont, bool reset_presets)
{
    FS_REQUIRE_INIT();
    return E().sf_unload(soundfont, reset_presets);
}

bool fluidsynth_soundfont_is_valid(std::int32_t soundfont) { return E().running() && E().sf_valid(soundfont); }

std::string fluidsynth_soundfont_get_name(std::int32_t soundfont)
{
    std::string n;
    if (!E().sf_name(soundfont, n)) E().set_error("unknown SoundFont");
    return n;
}

std::int32_t fluidsynth_soundfont_preset_count(std::int32_t soundfont)
{
    FS_REQUIRE_INIT();
    std::vector<fs::Preset> v;
    if (!E().sf_presets(soundfont, v)) return fail(fs::InvalidHandle, "unknown SoundFont");
    return (std::int32_t)v.size();
}

std::optional<FluidSynthPreset> fluidsynth_soundfont_get_preset(std::int32_t soundfont, std::int32_t index)
{
    std::vector<fs::Preset> v;
    if (!E().sf_presets(soundfont, v)) { E().set_error("unknown SoundFont"); return std::nullopt; }
    if (index < 0 || (std::size_t)index >= v.size()) { E().set_error("preset index out of range"); return std::nullopt; }
    FluidSynthPreset p{};
    p.bank = v[(std::size_t)index].bank;
    p.program = v[(std::size_t)index].program;
    p.name = v[(std::size_t)index].name;
    return p;
}

// ---------------------------------------------------------------------------------------------------------------------
// Live playing
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t fluidsynth_program_select(std::int32_t channel, std::int32_t soundfont, std::int32_t bank, std::int32_t program)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel)) return fail(fs::InvalidArgument, "channel must be 0..15");
    if (bank < 0 || bank > 16383 || !val7(program)) return fail(fs::InvalidArgument, "bank 0..16383, program 0..127");
    int fid = E().sf_fluid_id(soundfont);
    if (fid < 0) return fail(fs::InvalidHandle, "unknown SoundFont");
    if (fluid_synth_program_select(E().synth(), channel, fid, bank, program) != FLUID_OK)
        return fail(fs::InvalidArgument, "the SoundFont has no preset at bank " + std::to_string(bank) + ", program " + std::to_string(program));
    return fs::Ok;
}

std::int32_t fluidsynth_program_change(std::int32_t channel, std::int32_t program)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || !val7(program)) return fail(fs::InvalidArgument, "channel 0..15, program 0..127");
    return from_fluid(fluid_synth_program_change(E().synth(), channel, program), "program change (no such preset?)");
}

std::int32_t fluidsynth_bank_select(std::int32_t channel, std::int32_t bank)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || bank < 0 || bank > 16383) return fail(fs::InvalidArgument, "channel 0..15, bank 0..16383");
    return from_fluid(fluid_synth_bank_select(E().synth(), channel, bank), "bank select");
}

std::optional<FluidSynthChannelInfo> fluidsynth_channel_get_info(std::int32_t channel)
{
    if (!E().running()) { E().set_error("not initialized (call fluidsynth_init)"); return std::nullopt; }
    if (!chan_ok(channel)) { E().set_error("channel must be 0..15"); return std::nullopt; }
    FluidSynthChannelInfo info{};
    int sfid = 0, bank = 0, prog = 0;
    fluid_synth_get_program(E().synth(), channel, &sfid, &bank, &prog);
    fluid_preset_t* preset = fluid_synth_get_channel_preset(E().synth(), channel);
    info.soundfont = preset ? E().sf_handle_of_fluid_id(sfid) : 0;
    info.bank = bank;
    info.program = prog;
    const char* n = preset ? fluid_preset_get_name(preset) : nullptr;
    info.name = n ? n : "";
    return info;
}

std::int32_t fluidsynth_note_on(std::int32_t channel, std::int32_t key, std::int32_t velocity)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || !val7(key) || !val7(velocity)) return fail(fs::InvalidArgument, "channel 0..15, key and velocity 0..127");
    int r = fluid_synth_noteon(E().synth(), channel, key, velocity);
    E().key_set(channel, key, velocity > 0 && r == FLUID_OK);
    if (r != FLUID_OK && velocity > 0) return fail(fs::InvalidArgument, "note on failed (no preset on this channel?)");
    return fs::Ok;
}

std::int32_t fluidsynth_note_off(std::int32_t channel, std::int32_t key)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || !val7(key)) return fail(fs::InvalidArgument, "channel 0..15, key 0..127");
    fluid_synth_noteoff(E().synth(), channel, key);   // FLUID_FAILED only means the key was not sounding
    E().key_set(channel, key, false);
    return fs::Ok;
}

bool fluidsynth_key_is_down(std::int32_t channel, std::int32_t key) { return E().running() && E().key_down(channel, key); }

std::int32_t fluidsynth_all_notes_off(std::int32_t channel)
{
    FS_REQUIRE_INIT();
    if (channel != -1 && !chan_ok(channel)) return fail(fs::InvalidArgument, "channel must be -1 or 0..15");
    E().keys_clear(channel);
    return from_fluid(fluid_synth_all_notes_off(E().synth(), channel), "all notes off");
}

std::int32_t fluidsynth_all_sounds_off(std::int32_t channel)
{
    FS_REQUIRE_INIT();
    if (channel != -1 && !chan_ok(channel)) return fail(fs::InvalidArgument, "channel must be -1 or 0..15");
    E().keys_clear(channel);
    return from_fluid(fluid_synth_all_sounds_off(E().synth(), channel), "all sounds off");
}

std::int32_t fluidsynth_cc(std::int32_t channel, std::int32_t controller, std::int32_t value)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || !val7(controller) || !val7(value)) return fail(fs::InvalidArgument, "channel 0..15, controller and value 0..127");
    if (controller == 120 || controller == 123) E().keys_clear(channel);
    return from_fluid(fluid_synth_cc(E().synth(), channel, controller, value), "control change");
}

std::int32_t fluidsynth_get_cc(std::int32_t channel, std::int32_t controller)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || !val7(controller)) return fail(fs::InvalidArgument, "channel 0..15, controller 0..127");
    int v = 0;
    if (fluid_synth_get_cc(E().synth(), channel, controller, &v) != FLUID_OK) return fail(fs::InvalidArgument, "get cc failed");
    return v;
}

std::int32_t fluidsynth_pitch_bend(std::int32_t channel, std::int32_t value)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || value < 0 || value > 16383) return fail(fs::InvalidArgument, "channel 0..15, value 0..16383");
    return from_fluid(fluid_synth_pitch_bend(E().synth(), channel, value), "pitch bend");
}

std::int32_t fluidsynth_pitch_wheel_sens(std::int32_t channel, std::int32_t semitones)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || semitones < 0 || semitones > 72) return fail(fs::InvalidArgument, "channel 0..15, semitones 0..72");
    return from_fluid(fluid_synth_pitch_wheel_sens(E().synth(), channel, semitones), "pitch wheel sensitivity");
}

std::int32_t fluidsynth_channel_pressure(std::int32_t channel, std::int32_t value)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || !val7(value)) return fail(fs::InvalidArgument, "channel 0..15, value 0..127");
    return from_fluid(fluid_synth_channel_pressure(E().synth(), channel, value), "channel pressure");
}

std::int32_t fluidsynth_key_pressure(std::int32_t channel, std::int32_t key, std::int32_t value)
{
    FS_REQUIRE_INIT();
    if (!chan_ok(channel) || !val7(key) || !val7(value)) return fail(fs::InvalidArgument, "channel 0..15, key and value 0..127");
    return from_fluid(fluid_synth_key_pressure(E().synth(), channel, key, value), "key pressure");
}

std::int32_t fluidsynth_system_reset()
{
    FS_REQUIRE_INIT();
    E().keys_clear(-1);
    return from_fluid(fluid_synth_system_reset(E().synth()), "system reset");
}

// ---------------------------------------------------------------------------------------------------------------------
// Effects
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t fluidsynth_reverb_set_enabled(bool enabled)
{
    FS_REQUIRE_INIT();
    E().set_reverb_on(enabled);
    return fs::Ok;
}

std::int32_t fluidsynth_reverb_set(double room_size, double damping, double width, double level)
{
    FS_REQUIRE_INIT();
    if (!is_finite_value(room_size) || room_size < 0 || room_size > 1 || !is_finite_value(damping) || damping < 0 || damping > 1 ||
        !is_finite_value(width) || width < 0 || width > 100 || !is_finite_value(level) || level < 0 || level > 1)
        return fail(fs::InvalidArgument, "room_size 0..1, damping 0..1, width 0..100, level 0..1");
    fluid_synth_t* s = E().synth();
    fluid_synth_set_reverb_group_roomsize(s, -1, room_size);
    fluid_synth_set_reverb_group_damp(s, -1, damping);
    fluid_synth_set_reverb_group_width(s, -1, width);
    fluid_synth_set_reverb_group_level(s, -1, level);
    return fs::Ok;
}

std::int32_t fluidsynth_chorus_set_enabled(bool enabled)
{
    FS_REQUIRE_INIT();
    E().set_chorus_on(enabled);
    return fs::Ok;
}

std::int32_t fluidsynth_chorus_set(std::int32_t voices, double level, double speed, double depth, FluidSynthChorusType type)
{
    FS_REQUIRE_INIT();
    if (voices < 0 || voices > 99 || !is_finite_value(level) || level < 0 || level > 10 || !is_finite_value(speed) || speed < 0.1 || speed > 5 ||
        !is_finite_value(depth) || depth < 0 || depth > 256 || ((int)type != 0 && (int)type != 1))
        return fail(fs::InvalidArgument, "voices 0..99, level 0..10, speed 0.1..5, depth 0..256, type Sine or Triangle");
    fluid_synth_t* s = E().synth();
    fluid_synth_set_chorus_group_nr(s, -1, voices);
    fluid_synth_set_chorus_group_level(s, -1, level);
    fluid_synth_set_chorus_group_speed(s, -1, speed);
    fluid_synth_set_chorus_group_depth(s, -1, depth);
    fluid_synth_set_chorus_group_type(s, -1, (int)type);
    return fs::Ok;
}

// ---------------------------------------------------------------------------------------------------------------------
// Players
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t fluidsynth_player_load(std::string_view path)
{
    FS_REQUIRE_INIT();
    std::vector<std::uint8_t> bytes;
    if (path.empty() || !fs::read_file(std::string(path), bytes)) return fail(fs::FileNotFound, "file not found: " + std::string(path));
    return E().player_create(std::move(bytes));
}

std::int32_t fluidsynth_player_load_buffer(GMBuffer data, std::int32_t offset, std::int32_t size)
{
    FS_REQUIRE_INIT();
    std::vector<std::uint8_t> bytes;
    if (!slice(data, offset, size, bytes)) return fail(fs::InvalidArgument, "offset / size outside the buffer");
    return E().player_create(std::move(bytes));
}

std::int32_t fluidsynth_player_destroy(std::int32_t player) { return E().player_destroy(player); }

bool fluidsynth_player_is_valid(std::int32_t player) { return E().running() && E().player_valid(player); }

std::int32_t fluidsynth_player_play(std::int32_t player) { return E().player_play(player); }

std::int32_t fluidsynth_player_stop(std::int32_t player) { return E().player_stop(player); }

FluidSynthPlayerState fluidsynth_player_get_state(std::int32_t player)
{
    int s = E().player_state(player);
    return (FluidSynthPlayerState)(s < 0 ? 0 : s);
}

std::int32_t fluidsynth_player_set_loop(std::int32_t player, std::int32_t count)
{
    if (count == 0 || count < -1) return fail(fs::InvalidArgument, "count must be >= 1, or -1 for forever");
    return E().player_set_loop(player, count);
}

std::int32_t fluidsynth_player_set_tempo(std::int32_t player, double multiplier)
{
    if (!is_finite_value(multiplier) || multiplier < 0.01 || multiplier > 100) return fail(fs::InvalidArgument, "multiplier must be 0.01..100");
    return E().player_set_tempo(player, multiplier);
}

std::int32_t fluidsynth_player_set_bpm(std::int32_t player, double bpm)
{
    if (!is_finite_value(bpm) || bpm < 0 || bpm > 60000) return fail(fs::InvalidArgument, "bpm must be 0 (song tempo) or 1..60000");
    return E().player_set_bpm(player, bpm);
}

double fluidsynth_player_get_bpm(std::int32_t player) { return E().player_bpm(player); }

std::int32_t fluidsynth_player_seek(std::int32_t player, std::int32_t tick) { return E().player_seek(player, tick); }

std::int32_t fluidsynth_player_get_tick(std::int32_t player) { return E().player_tick(player); }

std::int32_t fluidsynth_player_get_total_ticks(std::int32_t player) { return E().player_total_ticks(player); }

std::int32_t fluidsynth_player_get_division(std::int32_t player) { return E().player_division(player); }

std::int32_t fluidsynth_player_set_end_callback(std::int32_t player, const GMFunction& callback)
{
    return E().player_set_end_callback(player, callback);
}

std::int32_t fluidsynth_player_clear_end_callback(std::int32_t player) { return E().player_clear_end_callback(player); }

// ---------------------------------------------------------------------------------------------------------------------
// Offline rendering
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t fluidsynth_render_midi_to_wav(std::string_view midi_path, std::string_view wav_path,
                                           const std::optional<FluidSynthRenderOptions>& options, const GMFunction& callback)
{
    FS_REQUIRE_INIT();
    fs::RenderPlan plan = make_plan(options);
    std::string why;
    if (!plan_ok(plan, why)) return fail(plan.soundfonts.empty() ? fs::NotInitialized : fs::InvalidArgument, why);
    if (wav_path.empty()) return fail(fs::InvalidArgument, "empty wav_path");
    auto midi = std::make_shared<std::vector<std::uint8_t>>();
    if (midi_path.empty() || !fs::read_file(std::string(midi_path), *midi)) return fail(fs::FileNotFound, "file not found: " + std::string(midi_path));
    int div = 0, ticks = 0;
    std::string scan_why;
    if (!fs::midi_scan(*midi, div, ticks, &scan_why)) return fail(fs::LoadFailed, scan_why);

    std::string out(wav_path);
    GMFunction cb = callback;
    spawn([plan, midi, ticks, out, cb]()
    {
        fs::RenderResult r;
        WavWriter w;
        w.f = open_write_utf8(out);
        w.f32 = plan.opt.float_wav;
        w.rate = plan.opt.sample_rate;
        if (!w.f)
        {
            r.error = fs::WriteFailed;
            r.message = "could not create " + out;
        }
        else
        {
            w.header();
            fs::RenderMidi m{midi.get(), ticks};
            r = fs::render_run(plan, &m, nullptr, [&w](const float* lr, int n) { return w.write(lr, n); });
            w.header();
            bool ok = w.ok;
            std::fclose(w.f);
            if (r.success && !ok)
            {
                r.success = false;
                r.error = fs::WriteFailed;
                r.message = "could not write " + out;
            }
            r.bytes = w.data_bytes;
        }
        r.path = out;
        r.sample_rate = plan.opt.sample_rate;
        if (cb) cb.call(to_gml(r));
    });
    return fs::Ok;
}

FluidSynthRenderResult fluidsynth_render_midi_to_buffer(std::string_view midi_path, GMBuffer data, std::int32_t offset,
                                                        FluidSynthSampleFormat format, const std::optional<FluidSynthRenderOptions>& options)
{
    if (!E().running()) return render_error(fs::NotInitialized, "not initialized (call fluidsynth_init)");
    fs::RenderPlan plan = make_plan(options);
    std::string why;
    if (!plan_ok(plan, why)) return render_error(fs::InvalidArgument, why);
    if ((int)format != 0 && (int)format != 1) return render_error(fs::InvalidArgument, "format must be S16 or F32");
    if (!data.data() || offset < 0 || (std::uint64_t)offset >= data.length()) return render_error(fs::InvalidArgument, "offset outside the buffer");
    if ((data.length() - (std::uint64_t)offset) < 8) return render_error(fs::BufferTooSmall, "buffer too small");
    std::vector<std::uint8_t> midi;
    if (midi_path.empty() || !fs::read_file(std::string(midi_path), midi)) return render_error(fs::FileNotFound, "file not found: " + std::string(midi_path));
    int div = 0, ticks = 0;
    std::string scan_why;
    if (!fs::midi_scan(midi, div, ticks, &scan_why)) return render_error(fs::LoadFailed, scan_why);
    fs::RenderMidi m{&midi, ticks};
    fs::RenderResult r = render_to_buffer(plan, &m, nullptr, data, offset, format);
    if (!r.success) E().set_error(r.message);
    return to_gml(r);
}

FluidSynthRenderResult fluidsynth_render_note_to_buffer(std::int32_t bank, std::int32_t program, std::int32_t key, std::int32_t velocity,
                                                        double hold_seconds, GMBuffer data, std::int32_t offset,
                                                        FluidSynthSampleFormat format, const std::optional<FluidSynthRenderOptions>& options)
{
    if (!E().running()) return render_error(fs::NotInitialized, "not initialized (call fluidsynth_init)");
    if (bank < 0 || bank > 16383 || !val7(program) || !val7(key) || velocity < 1 || velocity > 127)
        return render_error(fs::InvalidArgument, "bank 0..16383, program and key 0..127, velocity 1..127");
    if (!is_finite_value(hold_seconds) || hold_seconds < 0 || hold_seconds > 600) return render_error(fs::InvalidArgument, "hold_seconds must be 0..600");
    fs::RenderPlan plan = make_plan(options);
    std::string why;
    if (!plan_ok(plan, why)) return render_error(fs::InvalidArgument, why);
    if ((int)format != 0 && (int)format != 1) return render_error(fs::InvalidArgument, "format must be S16 or F32");
    if (!data.data() || offset < 0 || (std::uint64_t)offset >= data.length()) return render_error(fs::InvalidArgument, "offset outside the buffer");
    if ((data.length() - (std::uint64_t)offset) < 8) return render_error(fs::BufferTooSmall, "buffer too small");
    fs::RenderNote n{bank, program, key, velocity, hold_seconds};
    fs::RenderResult r = render_to_buffer(plan, nullptr, &n, data, offset, format);
    if (!r.success) E().set_error(r.message);
    return to_gml(r);
}
