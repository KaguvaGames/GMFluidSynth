// GMFluidSynth engine: one FluidSynth synthesizer played by a miniaudio device, SoundFont registry (with in-memory
// sources for buffers and converted SF3 files), MIDI file players, and offline rendering on separate synths.
//
// Threads:
//  - GameMaker's thread calls everything here.
//  - Worker threads (async SoundFont loads, WAV renders) call sf_load_* and render_*.
//  - miniaudio's audio thread renders the synth (audio_mtx_ held), runs the players and detects their end.
// FluidSynth's synth API is thread-safe by itself; audio_mtx_ only protects the player list against the audio thread.
#pragma once

#include <algorithm>
#include <atomic>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "core/GMExtWire.h"

struct _fluid_synth_t;

struct _fluid_player_t;
struct _fluid_midi_event_t;

namespace fs
{
    enum Err : std::int32_t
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

    struct Settings
    {
        int sample_rate = 44100;
        int buffer_frames = 512;
        int polyphony = 256;
        int device = -1;
        int cpu_cores = 1;
        float gain = 0.2f;
        bool reverb = true;
        bool chorus = true;
    };

    struct Stats
    {
        int sample_rate = 0, buffer_frames = 0, voices = 0, polyphony = 0, soundfonts = 0, players = 0, players_playing = 0, underruns = 0;
        double dsp_load = 0, peak = 0, latency_ms = 0, frames_rendered = 0;
    };

    struct Preset
    {
        int bank = 0, program = 0;
        std::string name;
    };

    struct Player;

    // A SoundFont source another synth can load again: a file path or an in-memory image
    struct SfSource
    {
        std::string name;                                   // path, or "gmfs-mem:<n>"
        std::shared_ptr<const std::vector<std::uint8_t>> mem; // keeps an in-memory image alive
    };

    struct RenderOptions
    {
        int sample_rate = 44100;
        double gain = 0.2;
        bool reverb = true;
        bool chorus = true;
        double tail_seconds = 1.0;
        double max_seconds = 600.0;
        int loops = 1;
        bool float_wav = false;
    };

    // Live effect parameters copied into render synths
    struct FxParams
    {
        double rv_room = 0.2, rv_damp = 0, rv_width = 0.5, rv_level = 0.9;
        int ch_nr = 3, ch_type = 0;
        double ch_level = 2, ch_speed = 0.3, ch_depth = 8;
        int polyphony = 256;
    };

    // Everything a render needs, captured on the GameMaker thread so a worker can run it alone
    struct RenderPlan
    {
        std::vector<SfSource> soundfonts;   // oldest first
        FxParams fx;
        RenderOptions opt;
    };

    struct RenderResult
    {
        bool success = false;
        Err error = Ok;
        std::string message, path;
        std::int64_t frames = 0, bytes = 0;
        int sample_rate = 0;
        double seconds = 0, peak = 0, rms = 0;
    };

    // Receives rendered stereo float frames; returns how many it accepted (fewer = full, rendering stops)
    using RenderSink = std::function<int(const float* lr, int frames)>;

    // What to render
    struct RenderMidi { const std::vector<std::uint8_t>* midi; int total_ticks; };

    // Counts a player's passes through its song. FluidSynth's own loop count is not used: on a song's final pass
    // FluidSynth waits until the whole synth is silent (+2 s) before it calls the song done, and sends notes-off to
    // all 16 channels, cutting every other sound. So FluidSynth loops forever, this counts the passes from its tick
    // callback, and the player's events are dropped once the requested passes are done.
    struct PassTracker
    {
        int total_ticks = 0;
        int loops = 1;            // passes to play, -1 = forever
        int passes = 0;           // passes finished
        int last_tick = 0;
        bool counted = false;     // this pass's end was counted at total_ticks (a following wrap is not a second end)
        bool seek_pending = false;
        bool ended = false;
        int unreported = 0;       // pass ends not yet given to the end callback

        void restart() { passes = 0; last_tick = 0; counted = false; ended = false; unreported = 0; }
        // Called with each new tick. True when this tick ends the last requested pass
        bool on_tick(int tick)
        {
            if (ended) return false;
            bool pass_end = false;
            if (seek_pending) seek_pending = false;                    // a seek's jump back is not a pass end
            else if (tick < last_tick && !counted) pass_end = true;    // FluidSynth looped before total_ticks was seen
            if (tick < last_tick) counted = false;
            if (!counted && total_ticks > 0 && tick >= total_ticks) { pass_end = true; counted = true; }
            last_tick = tick;
            if (!pass_end) return false;
            ++passes;
            ++unreported;
            if (loops >= 0 && passes >= std::max(1, loops)) { ended = true; return true; }
            return false;
        }
    };
    struct RenderNote { int bank, program, key, velocity; double hold_seconds; };

    RenderResult render_run(const RenderPlan& plan, const RenderMidi* midi, const RenderNote* note, const RenderSink& sink);

    // Reads a whole file (UTF-8 path on every platform)
    bool read_file(const std::string& path, std::vector<std::uint8_t>& out);

    // Checks a Standard MIDI File: division (ticks per beat) and length in ticks. False (with the reason in why) when
    // it is not one, has no length, or FluidSynth's own parser cannot play it. A song FluidSynth ends at once would
    // make a looping player reload it forever inside one audio callback, so such files are refused here.
    bool midi_scan(const std::vector<std::uint8_t>& data, int& division, int& total_ticks, std::string* why = nullptr);

    class Engine
    {
    public:
        static Engine& get();

        Err init(const Settings& s);
        void shutdown();
        bool running() const { return running_.load(); }

        void set_error(const std::string& e);
        std::string last_error();

        _fluid_synth_t* synth() const { return synth_; }
        const Settings& settings() const { return settings_; }

        int device_count();
        std::string device_name(int index);

        Stats stats();
        void set_paused(bool p) { paused_.store(p); }
        void set_gain(float g);
        float gain() const { return gain_.load(); }
        void set_reverb_on(bool on);
        void set_chorus_on(bool on);
        bool reverb_on() const { return reverb_on_.load(); }
        bool chorus_on() const { return chorus_on_.load(); }
        FxParams fx_params();

        // SoundFonts. Thread-safe (worker threads load too). Return the handle (> 0) or a negative Err
        int sf_load_file(const std::string& path, bool reset_presets);
        int sf_load_memory(std::vector<std::uint8_t>&& bytes, const std::string& label, bool reset_presets);
        Err sf_unload(int handle, bool reset_presets);
        bool sf_valid(int handle);
        bool sf_name(int handle, std::string& out);
        bool sf_presets(int handle, std::vector<Preset>& out);
        int sf_handle_of_fluid_id(int fluid_id);
        int sf_fluid_id(int handle);
        int sf_count();
        std::vector<SfSource> sf_sources();   // oldest first

        // Key states (live + players)
        void key_set(int chan, int key, bool down);
        bool key_down(int chan, int key) const;
        void keys_clear(int chan);   // -1 = all

        // Players
        int player_create(std::vector<std::uint8_t>&& midi);
        Err player_destroy(int handle);
        bool player_valid(int handle);
        Err player_play(int handle);
        Err player_stop(int handle);
        int player_state(int handle);   // FluidSynthPlayerState, or < 0 Err
        Err player_set_loop(int handle, int count);
        Err player_set_tempo(int handle, double multiplier);
        Err player_set_bpm(int handle, double bpm);
        double player_bpm(int handle);
        Err player_seek(int handle, int tick);
        int player_tick(int handle);
        int player_total_ticks(int handle);
        int player_division(int handle);
        Err player_set_end_callback(int handle, const gm::wire::GMFunction& cb);
        Err player_clear_end_callback(int handle);

        // Audio thread
        void audio_callback(float* out, std::uint32_t frames);
        int on_player_event(Player* p, _fluid_midi_event_t* ev);
        int on_player_tick(Player* p, int tick);

    private:
        Engine() = default;
        int sf_load_source(const SfSource& src, const std::string& label, bool reset_presets);

        struct SoundFont
        {
            int fluid_id = 0;
            std::string label;
            SfSource source;
            std::vector<Preset> presets;
        };

        mutable std::mutex err_mtx_;
        std::string last_error_;

        std::mutex mtx_;   // soundfonts_
        std::map<int, SoundFont> soundfonts_;

        std::mutex audio_mtx_;   // players_ (+ the audio thread while it renders)
        std::map<int, std::unique_ptr<Player>> players_;

        Settings settings_;
        void* settings_obj_ = nullptr;   // fluid_settings_t*
        _fluid_synth_t* synth_ = nullptr;
        void* device_ = nullptr;          // ma_device*
        void* context_ = nullptr;         // ma_context*

        std::atomic<bool> running_{false};
        std::atomic<bool> paused_{false};
        std::atomic<float> gain_{0.2f};
        std::atomic<bool> reverb_on_{true};
        std::atomic<bool> chorus_on_{true};

        std::atomic<std::uint8_t> keys_[16][128];

        // Stats (audio thread writes)
        std::atomic<float> peak_{0};
        std::atomic<double> dsp_load_{0};
        std::atomic<int> underruns_{0};
        std::atomic<double> frames_rendered_{0};
    };

    struct Player
    {
        int id = 0;
        _fluid_player_t* fp = nullptr;
        std::vector<std::uint8_t> midi;
        int division = 0, total_ticks = 0;
        double tempo_mul = 1.0, bpm = 0.0;
        PassTracker passes;                     // audio_mtx_
        bool end_handled = false;               // audio_mtx_: FluidSynth stopped and the end callback queued
        std::atomic<std::uint32_t> channels{0};  // channels this player has played notes on (bit mask)
        gm::wire::GMFunction end_cb;            // audio_mtx_
    };
}
