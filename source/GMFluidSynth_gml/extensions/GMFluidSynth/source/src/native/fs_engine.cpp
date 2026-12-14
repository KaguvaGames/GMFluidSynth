// GMFluidSynth engine (see fs_engine.h)
#include "fs_engine.h"
#include "fs_sf3.h"

#include <fluidsynth.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>

#if defined(_WIN32)
#include <windows.h>
#endif

#define MA_NO_DECODING
#define MA_NO_ENCODING
#define MA_NO_GENERATION
#define MA_NO_RESOURCE_MANAGER
#define MA_NO_NODE_GRAPH
#define MA_NO_ENGINE
#include "miniaudio.h"

namespace fs
{
// ---------------------------------------------------------------------------------------------------------------------
// Files (UTF-8 paths everywhere)
// ---------------------------------------------------------------------------------------------------------------------
namespace
{
    std::FILE* open_utf8(const std::string& path, const char* mode)
    {
#if defined(_WIN32)
        auto widen = [](const std::string& s)
        {
            int n = MultiByteToWideChar(CP_UTF8, 0, s.c_str(), -1, nullptr, 0);
            std::wstring w(n > 0 ? (std::size_t)n : 1u, L'\0');
            if (n > 0) MultiByteToWideChar(CP_UTF8, 0, s.c_str(), -1, &w[0], n);
            if (!w.empty() && w.back() == L'\0') w.pop_back();
            return w;
        };
        return _wfopen(widen(path).c_str(), widen(mode).c_str());
#else
        std::FILE* f = std::fopen(path.c_str(), mode);
#if (defined(__linux__) && !defined(__ANDROID__)) || defined(__APPLE__)
        // GameMaker writes included files in lower case on Linux and iOS ("My.sf2" ships as "my.sf2") and its own file functions
        // hide that. Do the same for files we read: lower-case the path from the end, one part at a time.
        if (!f && mode[0] == 'r')
        {
            std::string p = path;
            for (std::size_t end = p.size(); !f && end > 0;)
            {
                std::size_t slash = p.rfind('/', end - 1);
                std::size_t from = slash == std::string::npos ? 0 : slash + 1;
                bool changed = false;
                for (std::size_t i = from; i < end; ++i)
                    if (p[i] >= 'A' && p[i] <= 'Z') { p[i] = (char)(p[i] - 'A' + 'a'); changed = true; }
                if (changed) f = std::fopen(p.c_str(), mode);
                end = slash == std::string::npos ? 0 : slash;
            }
        }
#endif
        return f;
#endif
    }

    // iOS: GameMaker owns the app's audio session. miniaudio would switch it to recording, and turn it off when closed, which
    // silences the game and this synth
    const ma_context_config& audio_config()
    {
        static const ma_context_config config = []
        {
            ma_context_config c = ma_context_config_init();
            c.coreaudio.sessionCategory = ma_ios_session_category_none;
            c.coreaudio.noAudioSessionActivate = MA_TRUE;
            c.coreaudio.noAudioSessionDeactivate = MA_TRUE;
            return c;
        }();
        return config;
    }

    // Last FluidSynth warning / error of this thread (its log goes here instead of stderr)
    thread_local std::string t_fluid_msg;

    void fluid_log_sink(int level, const char* message, void*)
    {
        if (level <= FLUID_WARN && message) t_fluid_msg = message;
    }

    void install_log_once()
    {
        static std::once_flag once;
        std::call_once(once, []
        {
            fluid_set_log_function(FLUID_PANIC, fluid_log_sink, nullptr);
            fluid_set_log_function(FLUID_ERR, fluid_log_sink, nullptr);
            fluid_set_log_function(FLUID_WARN, fluid_log_sink, nullptr);
            fluid_set_log_function(FLUID_INFO, nullptr, nullptr);
            fluid_set_log_function(FLUID_DBG, nullptr, nullptr);
        });
    }

    std::string with_fluid_msg(const std::string& what)
    {
        std::string m = what;
        if (!t_fluid_msg.empty()) m += " (" + t_fluid_msg + ")";
        t_fluid_msg.clear();
        return m;
    }
}

bool read_file(const std::string& path, std::vector<std::uint8_t>& out)
{
    std::FILE* f = open_utf8(path, "rb");
    if (!f) return false;
    out.clear();
    std::uint8_t tmp[65536];
    std::size_t n;
    while ((n = std::fread(tmp, 1, sizeof(tmp), f)) > 0) out.insert(out.end(), tmp, tmp + n);
    bool ok = !std::ferror(f);
    std::fclose(f);
    return ok;
}

// ---------------------------------------------------------------------------------------------------------------------
// SoundFont loader callbacks: plain files, or in-memory images registered under "gmfs-mem:<n>"
// ---------------------------------------------------------------------------------------------------------------------
namespace
{
    const char* kMemPrefix = "gmfs-mem:";

    std::mutex g_mem_mtx;
    std::map<std::string, std::weak_ptr<const std::vector<std::uint8_t>>> g_mem;
    std::uint64_t g_mem_counter = 0;

    SfSource register_memory(std::vector<std::uint8_t>&& bytes)
    {
        SfSource s;
        s.mem = std::make_shared<const std::vector<std::uint8_t>>(std::move(bytes));
        std::lock_guard<std::mutex> lk(g_mem_mtx);
        for (auto it = g_mem.begin(); it != g_mem.end();) it = it->second.expired() ? g_mem.erase(it) : std::next(it);
        s.name = kMemPrefix + std::to_string(++g_mem_counter);
        g_mem[s.name] = s.mem;
        return s;
    }

    struct SfHandle
    {
        std::FILE* f = nullptr;
        std::shared_ptr<const std::vector<std::uint8_t>> mem;
        std::int64_t pos = 0;
    };

    void* sf_open(const char* filename)
    {
        if (!filename) return nullptr;
        std::string name(filename);
        if (name.compare(0, std::strlen(kMemPrefix), kMemPrefix) == 0)
        {
            std::lock_guard<std::mutex> lk(g_mem_mtx);
            auto it = g_mem.find(name);
            if (it == g_mem.end()) return nullptr;
            auto sp = it->second.lock();
            if (!sp) return nullptr;
            auto* h = new SfHandle();
            h->mem = std::move(sp);
            return h;
        }
        std::FILE* f = open_utf8(name, "rb");
        if (!f) return nullptr;
        auto* h = new SfHandle();
        h->f = f;
        return h;
    }

    int sf_read(void* buf, fluid_long_long_t count, void* handle)
    {
        auto* h = (SfHandle*)handle;
        if (count < 0) return FLUID_FAILED;
        if (h->mem)
        {
            if (h->pos < 0 || h->pos + count > (std::int64_t)h->mem->size()) return FLUID_FAILED;
            if (count) std::memcpy(buf, h->mem->data() + h->pos, (std::size_t)count);
            h->pos += count;
            return FLUID_OK;
        }
        return std::fread(buf, 1, (std::size_t)count, h->f) == (std::size_t)count ? FLUID_OK : FLUID_FAILED;
    }

    int sf_seek(void* handle, fluid_long_long_t offset, int origin)
    {
        auto* h = (SfHandle*)handle;
        if (h->mem)
        {
            std::int64_t base = origin == SEEK_SET ? 0 : origin == SEEK_CUR ? h->pos : (std::int64_t)h->mem->size();
            std::int64_t p = base + offset;
            if (p < 0 || p > (std::int64_t)h->mem->size()) return FLUID_FAILED;
            h->pos = p;
            return FLUID_OK;
        }
#if defined(_WIN32)
        return _fseeki64(h->f, offset, origin) == 0 ? FLUID_OK : FLUID_FAILED;
#else
        return fseeko(h->f, (off_t)offset, origin) == 0 ? FLUID_OK : FLUID_FAILED;
#endif
    }

    fluid_long_long_t sf_tell(void* handle)
    {
        auto* h = (SfHandle*)handle;
        if (h->mem) return h->pos;
#if defined(_WIN32)
        return _ftelli64(h->f);
#else
        return (fluid_long_long_t)ftello(h->f);
#endif
    }

    int sf_close(void* handle)
    {
        auto* h = (SfHandle*)handle;
        if (h->f) std::fclose(h->f);
        delete h;
        return FLUID_OK;
    }

    void add_loader(fluid_synth_t* synth, fluid_settings_t* settings)
    {
        fluid_sfloader_t* loader = new_fluid_defsfloader(settings);
        if (!loader) return;
        fluid_sfloader_set_callbacks(loader, sf_open, sf_read, sf_seek, sf_tell, sf_close);
        fluid_synth_add_sfloader(synth, loader);   // tried first; DLS files fall through to FluidSynth's DLS loader
    }

    std::vector<Preset> list_presets(fluid_synth_t* synth, int fluid_id)
    {
        std::vector<Preset> v;
        fluid_sfont_t* sf = fluid_synth_get_sfont_by_id(synth, fluid_id);
        if (!sf) return v;
        fluid_sfont_iteration_start(sf);
        fluid_preset_t* p;
        int guard = 0;
        while ((p = fluid_sfont_iteration_next(sf)) != nullptr && guard++ < 100000)
        {
            Preset x;
            x.bank = fluid_preset_get_banknum(p);
            x.program = fluid_preset_get_num(p);
            const char* n = fluid_preset_get_name(p);
            x.name = n ? n : "";
            v.push_back(std::move(x));
        }
        std::sort(v.begin(), v.end(), [](const Preset& a, const Preset& b) { return a.bank != b.bank ? a.bank < b.bank : a.program < b.program; });
        return v;
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// MIDI file scan
// ---------------------------------------------------------------------------------------------------------------------
namespace
{
    bool midi_scan_structure(const std::vector<std::uint8_t>& d, int& division, int& total_ticks);

    // Plays the file on a scratch synth (no SoundFont, no audio) for a few blocks: FluidSynth must still be playing
    bool midi_probe(const std::vector<std::uint8_t>& d)
    {
        fluid_settings_t* st = new_fluid_settings();
        if (!st) return false;
        fluid_settings_setint(st, "synth.polyphony", 16);
        fluid_settings_setint(st, "synth.reverb.active", 0);
        fluid_settings_setint(st, "synth.chorus.active", 0);
        fluid_settings_setstr(st, "player.timing-source", "sample");
        fluid_settings_setint(st, "player.reset-synth", 0);
        fluid_synth_t* synth = new_fluid_synth(st);
        bool ok = false;
        if (synth)
        {
            fluid_player_t* p = new_fluid_player(synth);
            if (p)
            {
                if (fluid_player_add_mem(p, d.data(), d.size()) == FLUID_OK)
                {
                    fluid_player_set_loop(p, 1);
                    fluid_player_play(p);
                    float buf[64 * 2];
                    for (int i = 0; i < 4; ++i) fluid_synth_write_float(synth, 64, buf, 0, 2, buf, 1, 2);
                    ok = fluid_player_get_status(p) == FLUID_PLAYER_PLAYING;
                    fluid_player_stop(p);
                }
                delete_fluid_player(p);
            }
            delete_fluid_synth(synth);
        }
        delete_fluid_settings(st);
        return ok;
    }
}

bool midi_scan(const std::vector<std::uint8_t>& d, int& division, int& total_ticks, std::string* why)
{
    auto no = [&](const char* m) { if (why) *why = m; return false; };
    if (!midi_scan_structure(d, division, total_ticks)) return no("not a Standard MIDI File");
    if (total_ticks <= 0) return no("the MIDI file has no length (no events after tick 0)");
    if (!midi_probe(d)) return no("FluidSynth cannot play this MIDI file (damaged track data?)");
    return true;
}

namespace
{
bool midi_scan_structure(const std::vector<std::uint8_t>& d, int& division, int& total_ticks)
{
    auto be32 = [&](std::size_t p) { return ((std::uint32_t)d[p] << 24) | ((std::uint32_t)d[p + 1] << 16) | ((std::uint32_t)d[p + 2] << 8) | d[p + 3]; };
    if (d.size() < 14 || std::memcmp(d.data(), "MThd", 4) != 0) return false;
    std::uint32_t hlen = be32(4);
    if (hlen < 6 || 8 + (std::size_t)hlen > d.size()) return false;
    int ntracks = (d[10] << 8) | d[11];
    division = (d[12] << 8) | d[13];
    if (division & 0x8000) division = 0;   // SMPTE timing: no ticks per beat
    total_ticks = 0;
    std::size_t pos = 8 + hlen;
    for (int t = 0; t < ntracks && t < 1024 && pos + 8 <= d.size(); ++t)
    {
        if (std::memcmp(d.data() + pos, "MTrk", 4) != 0) return false;
        std::size_t len = be32(pos + 4);
        std::size_t p = pos + 8, end = std::min(d.size(), p + len);
        long long ticks = 0;
        std::uint8_t running = 0;
        int events = 0;
        while (p < end && events++ < 10000000)
        {
            std::uint32_t delta = 0;
            for (int i = 0; i < 4 && p < end; ++i)
            {
                std::uint8_t b = d[p++];
                delta = (delta << 7) | (b & 0x7f);
                if (!(b & 0x80)) break;
            }
            ticks += delta;
            if (p >= end) break;
            std::uint8_t st = d[p];
            if (st == 0xFF)   // meta
            {
                if (p + 2 >= end) break;
                std::uint8_t type = d[p + 1];
                p += 2;
                std::uint32_t l = 0;
                for (int i = 0; i < 4 && p < end; ++i) { std::uint8_t b = d[p++]; l = (l << 7) | (b & 0x7f); if (!(b & 0x80)) break; }
                p += l;
                if (type == 0x2F) break;
                continue;
            }
            if (st == 0xF0 || st == 0xF7)   // sysex
            {
                ++p;
                std::uint32_t l = 0;
                for (int i = 0; i < 4 && p < end; ++i) { std::uint8_t b = d[p++]; l = (l << 7) | (b & 0x7f); if (!(b & 0x80)) break; }
                p += l;
                continue;
            }
            if (st & 0x80) { running = st; ++p; }
            if (!running) return false;
            std::uint8_t hi = running & 0xF0;
            p += (hi == 0xC0 || hi == 0xD0) ? 1 : 2;
        }
        total_ticks = (int)std::max<long long>(total_ticks, std::min<long long>(ticks, 0x7fffffff));
        pos = pos + 8 + len;
    }
    return true;
}
}

// ---------------------------------------------------------------------------------------------------------------------
// Engine
// ---------------------------------------------------------------------------------------------------------------------
namespace
{
    void ma_cb(ma_device* dev, void* out, const void*, ma_uint32 frames)
    {
        static_cast<Engine*>(dev->pUserData)->audio_callback(static_cast<float*>(out), frames);
    }

    int player_event_cb(void* data, fluid_midi_event_t* ev)
    {
        return Engine::get().on_player_event(static_cast<Player*>(data), ev);
    }

    int player_tick_cb(void* data, int tick)
    {
        return Engine::get().on_player_tick(static_cast<Player*>(data), tick);
    }

    std::atomic<int> g_next_sf_handle{0};
    std::atomic<int> g_next_player_handle{0};
}

Engine& Engine::get()
{
    static Engine e;
    return e;
}

void Engine::set_error(const std::string& e)
{
    std::lock_guard<std::mutex> lk(err_mtx_);
    last_error_ = e;
}

std::string Engine::last_error()
{
    std::lock_guard<std::mutex> lk(err_mtx_);
    return last_error_;
}

Err Engine::init(const Settings& s)
{
    if (running_.load()) { set_error("already initialized"); return AlreadyInitialized; }
    install_log_once();
    settings_ = s;

    fluid_settings_t* st = new_fluid_settings();
    if (!st) { set_error("new_fluid_settings failed"); return SynthFailed; }
    fluid_settings_setnum(st, "synth.sample-rate", (double)s.sample_rate);
    fluid_settings_setint(st, "synth.polyphony", s.polyphony);
    fluid_settings_setnum(st, "synth.gain", (double)s.gain);
    fluid_settings_setint(st, "synth.reverb.active", s.reverb ? 1 : 0);
    fluid_settings_setint(st, "synth.chorus.active", s.chorus ? 1 : 0);
    fluid_settings_setint(st, "synth.cpu-cores", std::max(1, s.cpu_cores));
    fluid_settings_setint(st, "synth.lock-memory", 0);
    fluid_settings_setstr(st, "player.timing-source", "sample");   // players advance with the audio
    fluid_settings_setint(st, "player.reset-synth", 0);            // live channels keep their state between songs

    fluid_synth_t* synth = new_fluid_synth(st);
    if (!synth)
    {
        delete_fluid_settings(st);
        set_error(with_fluid_msg("new_fluid_synth failed"));
        return SynthFailed;
    }
    add_loader(synth, st);

    auto* ctx = new ma_context();
    if (ma_context_init(nullptr, 0, &audio_config(), ctx) != MA_SUCCESS)
    {
        delete ctx;
        delete_fluid_synth(synth);
        delete_fluid_settings(st);
        set_error("could not start the audio system");
        return DeviceFailed;
    }

    ma_device_config cfg = ma_device_config_init(ma_device_type_playback);
    cfg.playback.format = ma_format_f32;
    cfg.playback.channels = 2;
    cfg.sampleRate = (ma_uint32)s.sample_rate;
    cfg.periodSizeInFrames = (ma_uint32)s.buffer_frames;
    cfg.dataCallback = ma_cb;
    cfg.pUserData = this;
    cfg.noPreSilencedOutputBuffer = MA_TRUE;
    cfg.noClip = MA_TRUE;

    ma_device_info* infos = nullptr;
    ma_uint32 count = 0;
    if (s.device >= 0 && ma_context_get_devices(ctx, &infos, &count, nullptr, nullptr) == MA_SUCCESS && (ma_uint32)s.device < count)
        cfg.playback.pDeviceID = &infos[s.device].id;

    auto* dev = new ma_device();
    if (ma_device_init(ctx, &cfg, dev) != MA_SUCCESS)
    {
        delete dev;
        ma_context_uninit(ctx);
        delete ctx;
        delete_fluid_synth(synth);
        delete_fluid_settings(st);
        set_error("could not open the audio device");
        return DeviceFailed;
    }

    settings_obj_ = st;
    synth_ = synth;
    context_ = ctx;
    device_ = dev;
    gain_.store(s.gain);
    reverb_on_.store(s.reverb);
    chorus_on_.store(s.chorus);
    paused_.store(false);
    peak_.store(0);
    underruns_.store(0);
    frames_rendered_.store(0);
    for (auto& ch : keys_) for (auto& k : ch) k.store(0);
    running_.store(true);

    if (ma_device_start(dev) != MA_SUCCESS)
    {
        shutdown();
        set_error("could not start the audio device");
        return DeviceFailed;
    }
    set_error("");
    return Ok;
}

void Engine::shutdown()
{
    if (!running_.exchange(false)) return;
    if (device_)
    {
        auto* dev = (ma_device*)device_;
        ma_device_uninit(dev);   // waits for the audio thread
        delete dev;
        device_ = nullptr;
    }
    if (context_)
    {
        auto* ctx = (ma_context*)context_;
        ma_context_uninit(ctx);
        delete ctx;
        context_ = nullptr;
    }
    {
        std::lock_guard<std::mutex> lk(audio_mtx_);
        for (auto& kv : players_)
        {
            if (kv.second->fp) delete_fluid_player(kv.second->fp);
        }
        players_.clear();
    }
    {
        std::lock_guard<std::mutex> lk(mtx_);
        soundfonts_.clear();
    }
    if (synth_) delete_fluid_synth(synth_);
    synth_ = nullptr;
    if (settings_obj_) delete_fluid_settings((fluid_settings_t*)settings_obj_);
    settings_obj_ = nullptr;
}

int Engine::device_count()
{
    ma_context ctx;
    if (ma_context_init(nullptr, 0, &audio_config(), &ctx) != MA_SUCCESS) return 0;
    ma_device_info* infos = nullptr;
    ma_uint32 count = 0;
    if (ma_context_get_devices(&ctx, &infos, &count, nullptr, nullptr) != MA_SUCCESS) count = 0;
    ma_context_uninit(&ctx);
    return (int)count;
}

std::string Engine::device_name(int index)
{
    ma_context ctx;
    if (ma_context_init(nullptr, 0, &audio_config(), &ctx) != MA_SUCCESS) return "";
    ma_device_info* infos = nullptr;
    ma_uint32 count = 0;
    std::string name;
    if (ma_context_get_devices(&ctx, &infos, &count, nullptr, nullptr) == MA_SUCCESS && index >= 0 && (ma_uint32)index < count)
        name = infos[index].name;
    ma_context_uninit(&ctx);
    return name;
}

Stats Engine::stats()
{
    Stats r;
    if (!running_.load()) return r;
    r.sample_rate = settings_.sample_rate;
    r.buffer_frames = settings_.buffer_frames;
    r.voices = fluid_synth_get_active_voice_count(synth_);
    r.polyphony = fluid_synth_get_polyphony(synth_);
    r.soundfonts = sf_count();
    {
        std::lock_guard<std::mutex> lk(audio_mtx_);
        r.players = (int)players_.size();
        for (auto& kv : players_)
            if (fluid_player_get_status(kv.second->fp) == FLUID_PLAYER_PLAYING) r.players_playing++;
    }
    r.dsp_load = dsp_load_.load();
    r.peak = peak_.exchange(0.0f);
    r.underruns = underruns_.load();
    auto* dev = (ma_device*)device_;
    double frames = dev ? (double)dev->playback.internalPeriodSizeInFrames * dev->playback.internalPeriods : settings_.buffer_frames * 2.0;
    r.latency_ms = 1000.0 * frames / std::max(1, settings_.sample_rate);
    r.frames_rendered = frames_rendered_.load();
    return r;
}

void Engine::set_gain(float g)
{
    gain_.store(g);
    if (synth_) fluid_synth_set_gain(synth_, g);
}

void Engine::set_reverb_on(bool on)
{
    reverb_on_.store(on);
    if (synth_) fluid_synth_reverb_on(synth_, -1, on ? 1 : 0);
}

void Engine::set_chorus_on(bool on)
{
    chorus_on_.store(on);
    if (synth_) fluid_synth_chorus_on(synth_, -1, on ? 1 : 0);
}

FxParams Engine::fx_params()
{
    FxParams p;
    if (!synth_) return p;
    fluid_synth_get_reverb_group_roomsize(synth_, -1, &p.rv_room);
    fluid_synth_get_reverb_group_damp(synth_, -1, &p.rv_damp);
    fluid_synth_get_reverb_group_width(synth_, -1, &p.rv_width);
    fluid_synth_get_reverb_group_level(synth_, -1, &p.rv_level);
    fluid_synth_get_chorus_group_nr(synth_, -1, &p.ch_nr);
    fluid_synth_get_chorus_group_level(synth_, -1, &p.ch_level);
    fluid_synth_get_chorus_group_speed(synth_, -1, &p.ch_speed);
    fluid_synth_get_chorus_group_depth(synth_, -1, &p.ch_depth);
    fluid_synth_get_chorus_group_type(synth_, -1, &p.ch_type);
    p.polyphony = fluid_synth_get_polyphony(synth_);
    return p;
}

// --- SoundFonts -------------------------------------------------------------------------------------------------------

int Engine::sf_load_source(const SfSource& src, const std::string& label, bool reset_presets)
{
    fluid_synth_t* synth = synth_;
    if (!running_.load() || !synth) { set_error("not initialized (call fluidsynth_init)"); return NotInitialized; }
    t_fluid_msg.clear();
    int id = fluid_synth_sfload(synth, src.name.c_str(), reset_presets ? 1 : 0);
    if (id == FLUID_FAILED)
    {
        set_error(with_fluid_msg("could not load SoundFont '" + label + "'"));
        return LoadFailed;
    }
    SoundFont sf;
    sf.fluid_id = id;
    sf.label = label;
    sf.source = src;
    sf.presets = list_presets(synth, id);
    int handle = ++g_next_sf_handle;
    std::lock_guard<std::mutex> lk(mtx_);
    soundfonts_[handle] = std::move(sf);
    return handle;
}

int Engine::sf_load_file(const std::string& path, bool reset_presets)
{
    if (!running_.load()) { set_error("not initialized (call fluidsynth_init)"); return NotInitialized; }
    std::FILE* f = open_utf8(path, "rb");
    if (!f) { set_error("file not found: " + path); return FileNotFound; }
    std::uint8_t head[256];
    std::size_t n = std::fread(head, 1, sizeof(head), f);
    std::fclose(f);

    std::string label = path;
    std::size_t slash = label.find_last_of("/\\");
    if (slash != std::string::npos) label = label.substr(slash + 1);

    if (sf3_detect(head, n))
    {
        // SF3 header in the first bytes: read it all and convert (a full scan would only be needed for odd files)
        std::vector<std::uint8_t> bytes;
        if (!read_file(path, bytes)) { set_error("could not read " + path); return FileNotFound; }
        return sf_load_memory(std::move(bytes), label, reset_presets);
    }
    SfSource src;
    src.name = path;
    return sf_load_source(src, label, reset_presets);
}

int Engine::sf_load_memory(std::vector<std::uint8_t>&& bytes, const std::string& label, bool reset_presets)
{
    if (!running_.load()) { set_error("not initialized (call fluidsynth_init)"); return NotInitialized; }
    if (sf3_detect(bytes.data(), bytes.size()))
    {
        std::vector<std::uint8_t> sf2;
        std::string err;
        if (!sf3_to_sf2(bytes.data(), bytes.size(), sf2, err)) { set_error("SF3 '" + label + "': " + err); return LoadFailed; }
        bytes.swap(sf2);
    }
    SfSource src = register_memory(std::move(bytes));
    return sf_load_source(src, label, reset_presets);
}

Err Engine::sf_unload(int handle, bool reset_presets)
{
    if (!running_.load()) { set_error("not initialized (call fluidsynth_init)"); return NotInitialized; }
    int fid;
    {
        std::lock_guard<std::mutex> lk(mtx_);
        auto it = soundfonts_.find(handle);
        if (it == soundfonts_.end()) { set_error("unknown SoundFont"); return InvalidHandle; }
        fid = it->second.fluid_id;
        soundfonts_.erase(it);
    }
    if (fluid_synth_sfunload(synth_, fid, reset_presets ? 1 : 0) != FLUID_OK)
    {
        set_error(with_fluid_msg("fluid_synth_sfunload failed"));
        return SynthFailed;
    }
    return Ok;
}

bool Engine::sf_valid(int handle)
{
    std::lock_guard<std::mutex> lk(mtx_);
    return soundfonts_.count(handle) != 0;
}

bool Engine::sf_name(int handle, std::string& out)
{
    std::lock_guard<std::mutex> lk(mtx_);
    auto it = soundfonts_.find(handle);
    if (it == soundfonts_.end()) return false;
    out = it->second.label;
    return true;
}

bool Engine::sf_presets(int handle, std::vector<Preset>& out)
{
    std::lock_guard<std::mutex> lk(mtx_);
    auto it = soundfonts_.find(handle);
    if (it == soundfonts_.end()) return false;
    out = it->second.presets;
    return true;
}

int Engine::sf_handle_of_fluid_id(int fluid_id)
{
    std::lock_guard<std::mutex> lk(mtx_);
    for (auto& kv : soundfonts_) if (kv.second.fluid_id == fluid_id) return kv.first;
    return 0;
}

int Engine::sf_fluid_id(int handle)
{
    std::lock_guard<std::mutex> lk(mtx_);
    auto it = soundfonts_.find(handle);
    return it == soundfonts_.end() ? -1 : it->second.fluid_id;
}

int Engine::sf_count()
{
    std::lock_guard<std::mutex> lk(mtx_);
    return (int)soundfonts_.size();
}

std::vector<SfSource> Engine::sf_sources()
{
    std::lock_guard<std::mutex> lk(mtx_);
    std::vector<std::pair<int, SfSource>> v;
    for (auto& kv : soundfonts_) v.emplace_back(kv.second.fluid_id, kv.second.source);
    std::sort(v.begin(), v.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    std::vector<SfSource> r;
    for (auto& x : v) r.push_back(x.second);
    return r;
}

// --- Keys -------------------------------------------------------------------------------------------------------------

void Engine::key_set(int chan, int key, bool down)
{
    if (chan < 0 || chan > 15 || key < 0 || key > 127) return;
    keys_[chan][key].store(down ? 1 : 0, std::memory_order_relaxed);
}

bool Engine::key_down(int chan, int key) const
{
    if (chan < 0 || chan > 15 || key < 0 || key > 127) return false;
    return keys_[chan][key].load(std::memory_order_relaxed) != 0;
}

void Engine::keys_clear(int chan)
{
    for (int c = 0; c < 16; ++c)
        if (chan < 0 || chan == c)
            for (auto& k : keys_[c]) k.store(0, std::memory_order_relaxed);
}

// --- Players ----------------------------------------------------------------------------------------------------------

int Engine::player_create(std::vector<std::uint8_t>&& midi)
{
    if (!running_.load()) { set_error("not initialized (call fluidsynth_init)"); return NotInitialized; }
    auto p = std::make_unique<Player>();
    std::string why;
    if (!midi_scan(midi, p->division, p->total_ticks, &why)) { set_error(why); return LoadFailed; }
    p->midi = std::move(midi);
    p->fp = new_fluid_player(synth_);
    if (!p->fp) { set_error(with_fluid_msg("new_fluid_player failed")); return SynthFailed; }
    if (fluid_player_add_mem(p->fp, p->midi.data(), p->midi.size()) != FLUID_OK)
    {
        delete_fluid_player(p->fp);
        set_error(with_fluid_msg("could not read the MIDI file"));
        return LoadFailed;
    }
    p->id = ++g_next_player_handle;
    p->passes.total_ticks = p->total_ticks;
    fluid_player_set_playback_callback(p->fp, player_event_cb, p.get());
    fluid_player_set_tick_callback(p->fp, player_tick_cb, p.get());
    fluid_player_set_loop(p->fp, -1);   // the passes are counted here (PassTracker)
    int id = p->id;
    std::lock_guard<std::mutex> lk(audio_mtx_);
    players_[id] = std::move(p);
    return id;
}

#define FS_WITH_PLAYER(handle)                                                     \
    if (!running_.load()) { set_error("not initialized (call fluidsynth_init)"); return NotInitialized; } \
    std::lock_guard<std::mutex> lk(audio_mtx_);                                    \
    auto it = players_.find(handle);                                               \
    if (it == players_.end()) { set_error("unknown player"); return InvalidHandle; } \
    Player& p = *it->second;                                                       \
    (void)p

Err Engine::player_destroy(int handle)
{
    std::unique_ptr<Player> doomed;
    {
        FS_WITH_PLAYER(handle);
        doomed = std::move(it->second);
        players_.erase(it);
        fluid_player_stop(doomed->fp);
        delete_fluid_player(doomed->fp);   // under audio_mtx_: the audio thread is not inside the synth
        doomed->fp = nullptr;
    }
    // Its notes: the stop above only queued the mute for the next block, which no longer runs for this player
    std::uint32_t used = doomed->channels.load();
    for (int c = 0; c < 16; ++c)
    {
        if (!(used & (1u << c))) continue;
        fluid_synth_all_notes_off(synth_, c);
        keys_clear(c);
    }
    return Ok;
}

bool Engine::player_valid(int handle)
{
    std::lock_guard<std::mutex> lk(audio_mtx_);
    return players_.count(handle) != 0;
}

Err Engine::player_play(int handle)
{
    FS_WITH_PLAYER(handle);
    if (p.passes.ended)
    {
        // Played to the end: start the song (and its loops) again
        p.passes.restart();
        p.end_handled = false;
        if (fluid_player_seek(p.fp, 0) == FLUID_OK) p.passes.seek_pending = true;
    }
    if (fluid_player_get_status(p.fp) == FLUID_PLAYER_PLAYING) return Ok;
    return fluid_player_play(p.fp) == FLUID_OK ? Ok : SynthFailed;
}

Err Engine::player_stop(int handle)
{
    FS_WITH_PLAYER(handle);
    if (!p.passes.ended && fluid_player_get_status(p.fp) == FLUID_PLAYER_PLAYING) fluid_player_stop(p.fp);
    return Ok;
}

int Engine::player_state(int handle)
{
    FS_WITH_PLAYER(handle);
    if (p.passes.ended) return 3;
    int st = fluid_player_get_status(p.fp);
    if (st == FLUID_PLAYER_PLAYING) return 1;
    if (st == FLUID_PLAYER_STOPPING) return 2;
    return 0;
}

Err Engine::player_set_loop(int handle, int count)
{
    FS_WITH_PLAYER(handle);
    p.passes.loops = count;
    return Ok;
}

Err Engine::player_set_tempo(int handle, double multiplier)
{
    FS_WITH_PLAYER(handle);
    p.tempo_mul = multiplier;
    if (p.bpm > 0) return Ok;   // a fixed bpm wins until it is cleared
    return fluid_player_set_tempo(p.fp, FLUID_PLAYER_TEMPO_INTERNAL, multiplier) == FLUID_OK ? Ok : InvalidArgument;
}

Err Engine::player_set_bpm(int handle, double bpm)
{
    FS_WITH_PLAYER(handle);
    p.bpm = bpm;
    int r = bpm > 0 ? fluid_player_set_tempo(p.fp, FLUID_PLAYER_TEMPO_EXTERNAL_BPM, bpm)
                    : fluid_player_set_tempo(p.fp, FLUID_PLAYER_TEMPO_INTERNAL, p.tempo_mul);
    return r == FLUID_OK ? Ok : InvalidArgument;
}

double Engine::player_bpm(int handle)
{
    if (!running_.load()) return 0;
    std::lock_guard<std::mutex> lk(audio_mtx_);
    auto it = players_.find(handle);
    if (it == players_.end()) return 0;
    Player& p = *it->second;
    if (p.bpm > 0) return p.bpm;
    int us = fluid_player_get_midi_tempo(p.fp);   // current tempo with the multiplier applied (microseconds per beat)
    return us > 0 ? 60000000.0 / us : 120.0 * p.tempo_mul;
}

Err Engine::player_seek(int handle, int tick)
{
    FS_WITH_PLAYER(handle);
    if (tick < 0 || tick > p.total_ticks) { set_error("tick outside the song"); return InvalidArgument; }
    if (fluid_player_seek(p.fp, tick) != FLUID_OK) { set_error("seek refused (another seek is still pending)"); return Busy; }
    if (p.passes.ended)
    {
        // After the end: the song waits, paused at the tick (FluidSynth's player was stopped at the end)
        p.passes.restart();
        p.end_handled = false;
    }
    p.passes.last_tick = tick;
    p.passes.counted = false;
    p.passes.seek_pending = true;
    return Ok;
}

int Engine::player_tick(int handle)
{
    FS_WITH_PLAYER(handle);
    return fluid_player_get_current_tick(p.fp);
}

int Engine::player_total_ticks(int handle)
{
    FS_WITH_PLAYER(handle);
    return p.total_ticks;
}

int Engine::player_division(int handle)
{
    FS_WITH_PLAYER(handle);
    return p.division;
}

Err Engine::player_set_end_callback(int handle, const gm::wire::GMFunction& cb)
{
    gm::wire::GMFunction old;
    {
        FS_WITH_PLAYER(handle);
        old = p.end_cb;
        p.end_cb = cb;
    }
    return Ok;   // old is released outside the lock
}

Err Engine::player_clear_end_callback(int handle)
{
    gm::wire::GMFunction old;
    {
        FS_WITH_PLAYER(handle);
        old = p.end_cb;
        p.end_cb = nullptr;
    }
    return Ok;
}

#undef FS_WITH_PLAYER

int Engine::on_player_tick(Player* p, int tick)
{
    p->passes.on_tick(tick);   // audio thread, inside fluid_synth_write_float, audio_mtx_ held
    return FLUID_OK;
}

int Engine::on_player_event(Player* p, fluid_midi_event_t* ev)
{
    if (p && p->passes.ended) return FLUID_OK;   // the song is over: its next pass (and the stop's mute) stay silent
    int type = fluid_midi_event_get_type(ev);
    int chan = fluid_midi_event_get_channel(ev);
    if (p && type == 0x90 && chan >= 0 && chan < 16) p->channels.fetch_or(1u << chan, std::memory_order_relaxed);
    if (type == 0x90) key_set(chan, fluid_midi_event_get_key(ev), fluid_midi_event_get_velocity(ev) > 0);
    else if (type == 0x80) key_set(chan, fluid_midi_event_get_key(ev), false);
    else if (type == 0xB0)
    {
        int c = fluid_midi_event_get_control(ev);
        if (c == 120 || c == 123) keys_clear(chan);
    }
    else if (type == 0xFF) keys_clear(-1);
    return fluid_synth_handle_midi_event(synth_, ev);
}

// --- Audio thread -----------------------------------------------------------------------------------------------------

void Engine::audio_callback(float* out, std::uint32_t frames)
{
    if (paused_.load() || !synth_)
    {
        std::memset(out, 0, sizeof(float) * 2 * frames);
        return;
    }
    auto t0 = std::chrono::steady_clock::now();
    std::vector<std::pair<gm::wire::GMFunction, int>> ended;
    {
        std::lock_guard<std::mutex> lk(audio_mtx_);
        fluid_synth_write_float(synth_, (int)frames, out, 0, 2, out, 1, 2);
        for (auto& kv : players_)
        {
            Player& p = *kv.second;
            for (; p.passes.unreported > 0; --p.passes.unreported)   // one callback per finished pass
                if (p.end_cb) ended.emplace_back(p.end_cb, p.id);
            if (!p.passes.ended || p.end_handled) continue;
            p.end_handled = true;
            fluid_player_stop(p.fp);   // its mute is dropped (on_player_event): the last notes ring out
        }
    }
    for (auto& e : ended) e.first.call(e.second);   // queued to GameMaker's thread

    float pk = 0;
    for (std::uint32_t i = 0; i < frames * 2; ++i) pk = std::max(pk, std::fabs(out[i]));
    if (pk > peak_.load(std::memory_order_relaxed)) peak_.store(pk, std::memory_order_relaxed);

    double used = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    double budget = (double)frames / std::max(1, settings_.sample_rate);
    double load = budget > 0 ? used / budget : 0;
    dsp_load_.store(dsp_load_.load() * 0.9 + load * 0.1);
    if (load > 1.0) underruns_.fetch_add(1);
    frames_rendered_.store(frames_rendered_.load() + frames);
}

// ---------------------------------------------------------------------------------------------------------------------
// Offline rendering
// ---------------------------------------------------------------------------------------------------------------------
namespace
{
    struct RenderPlayerCtx
    {
        fluid_synth_t* synth = nullptr;
        PassTracker passes;
    };
    int render_event_cb(void* data, fluid_midi_event_t* ev)
    {
        auto* x = static_cast<RenderPlayerCtx*>(data);
        return x->passes.ended ? FLUID_OK : fluid_synth_handle_midi_event(x->synth, ev);
    }
    int render_tick_cb(void* data, int tick)
    {
        static_cast<RenderPlayerCtx*>(data)->passes.on_tick(tick);
        return FLUID_OK;
    }
}

RenderResult render_run(const RenderPlan& plan, const RenderMidi* midi, const RenderNote* note, const RenderSink& sink)
{
    install_log_once();
    RenderResult r;
    const RenderOptions& o = plan.opt;
    r.sample_rate = o.sample_rate;

    fluid_settings_t* st = new_fluid_settings();
    fluid_settings_setnum(st, "synth.sample-rate", (double)o.sample_rate);
    fluid_settings_setnum(st, "synth.gain", o.gain);
    fluid_settings_setint(st, "synth.polyphony", plan.fx.polyphony);
    fluid_settings_setint(st, "synth.reverb.active", o.reverb ? 1 : 0);
    fluid_settings_setint(st, "synth.chorus.active", o.chorus ? 1 : 0);
    fluid_settings_setint(st, "synth.lock-memory", 0);
    fluid_settings_setstr(st, "player.timing-source", "sample");
    fluid_settings_setint(st, "synth.cpu-cores", 1);
    fluid_synth_t* synth = new_fluid_synth(st);
    if (!synth)
    {
        delete_fluid_settings(st);
        r.error = SynthFailed;
        r.message = with_fluid_msg("new_fluid_synth failed");
        return r;
    }
    add_loader(synth, st);
    fluid_synth_set_reverb_group_roomsize(synth, -1, plan.fx.rv_room);
    fluid_synth_set_reverb_group_damp(synth, -1, plan.fx.rv_damp);
    fluid_synth_set_reverb_group_width(synth, -1, plan.fx.rv_width);
    fluid_synth_set_reverb_group_level(synth, -1, plan.fx.rv_level);
    fluid_synth_set_chorus_group_nr(synth, -1, plan.fx.ch_nr);
    fluid_synth_set_chorus_group_level(synth, -1, plan.fx.ch_level);
    fluid_synth_set_chorus_group_speed(synth, -1, plan.fx.ch_speed);
    fluid_synth_set_chorus_group_depth(synth, -1, plan.fx.ch_depth);
    fluid_synth_set_chorus_group_type(synth, -1, plan.fx.ch_type);

    int loaded = 0;
    for (const SfSource& s : plan.soundfonts)   // oldest first: the newest ends on top of the stack, as live
        if (fluid_synth_sfload(synth, s.name.c_str(), 0) != FLUID_FAILED) ++loaded;
    if (loaded == 0)
    {
        delete_fluid_synth(synth);
        delete_fluid_settings(st);
        r.error = NotInitialized;
        r.message = "no SoundFont loaded";
        return r;
    }
    fluid_synth_program_reset(synth);

    fluid_player_t* player = nullptr;
    RenderPlayerCtx pctx;
    pctx.synth = synth;
    if (midi)
    {
        player = new_fluid_player(synth);
        if (!player || fluid_player_add_mem(player, midi->midi->data(), midi->midi->size()) != FLUID_OK)
        {
            if (player) delete_fluid_player(player);
            delete_fluid_synth(synth);
            delete_fluid_settings(st);
            r.error = LoadFailed;
            r.message = with_fluid_msg("could not read the MIDI file");
            return r;
        }
        pctx.passes.total_ticks = midi->total_ticks;
        pctx.passes.loops = std::max(1, o.loops);
        fluid_player_set_playback_callback(player, render_event_cb, &pctx);
        fluid_player_set_tick_callback(player, render_tick_cb, &pctx);
        fluid_player_set_loop(player, -1);   // passes counted by pctx.passes (see PassTracker)
        fluid_player_play(player);
    }
    else if (note)
    {
        if (note->bank == 128) fluid_synth_set_channel_type(synth, 0, CHANNEL_TYPE_DRUM);
        fluid_synth_bank_select(synth, 0, note->bank);
        fluid_synth_program_change(synth, 0, note->program);
        fluid_synth_noteon(synth, 0, note->key, note->velocity);
    }

    const int kBlock = 256;
    float buf[kBlock * 2];
    const std::int64_t max_frames = (std::int64_t)(std::max(0.0, o.max_seconds) * o.sample_rate);
    const std::int64_t hold_frames = note ? (std::int64_t)(std::max(0.0, note->hold_seconds) * o.sample_rate) : 0;
    const std::int64_t tail_frames = (std::int64_t)(std::max(0.0, o.tail_seconds) * o.sample_rate);
    std::int64_t frames = 0, silent_since = -1;
    bool released = !note, full = false;
    double sum_sq = 0;
    float peak = 0;

    while (frames < max_frames && !full)
    {
        if (note && !released && frames >= hold_frames)
        {
            fluid_synth_noteoff(synth, 0, note->key);
            released = true;
        }
        int n = (int)std::min<std::int64_t>(kBlock, max_frames - frames);
        fluid_synth_write_float(synth, n, buf, 0, 2, buf, 1, 2);
        int accepted = sink(buf, n);
        for (int i = 0; i < accepted * 2; ++i)
        {
            float a = std::fabs(buf[i]);
            if (a > peak) peak = a;
            sum_sq += (double)buf[i] * buf[i];
        }
        frames += accepted;
        if (accepted < n) full = true;

        // Done when the song (or the released note) has ended and its voices are gone, plus the reverb tail
        bool source_done = released && (!player || pctx.passes.ended);
        if (source_done && fluid_synth_get_active_voice_count(synth) == 0)
        {
            if (silent_since < 0) silent_since = frames;
            std::int64_t tail = (o.reverb || o.chorus) ? tail_frames : 0;
            if (frames - silent_since >= tail) break;
        }
        else silent_since = -1;
    }

    if (player) delete_fluid_player(player);
    delete_fluid_synth(synth);
    delete_fluid_settings(st);

    r.frames = frames;
    r.seconds = (double)frames / o.sample_rate;
    r.peak = peak;
    r.rms = frames > 0 ? std::sqrt(sum_sq / (double)(frames * 2)) : 0;
    r.success = true;
    r.error = Ok;
    if (full) r.message = "buffer full";
    return r;
}
}
