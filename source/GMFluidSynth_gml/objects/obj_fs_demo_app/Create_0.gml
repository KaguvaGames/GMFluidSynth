/// GMFluidSynth demo app: starts the synth once, loads the demo SoundFonts, draws the footer, drives the autotest.
/// Persistent: lives across every demo room.

global.fs_last_message = "";
global.fs_ok = false;
global.fs_sf2 = -1;
global.fs_sf3 = -1;
global.fs_orchestra = -1;       // real instruments: a grand piano, strings, an organ...
global.fs_pass = 0;
global.fs_fail = 0;
sf3_peak = 0;

// Unattended run (CI / test machines): GMFS_AUTOTEST=1 runs the checks of every page, saves a screenshot of each,
// writes <save folder>/gmfluidsynth_autotest_log.txt and quits. On the Mac (open passes no environment) the
// command-line flag -gmfs_autotest does the same.
global.fs_autotest = environment_get_variable("GMFS_AUTOTEST") != "" || string_pos("-gmfs_autotest", parameter_string(1) + parameter_string(2) + parameter_string(3)) > 0;
if (global.fs_autotest && file_exists(game_save_id + "gmfluidsynth_autotest_log.txt")) file_delete(game_save_id + "gmfluidsynth_autotest_log.txt");

// GMFS_SHOW=band or GMFS_SHOW=piano makes the film of that page
global.fs_show = environment_get_variable("GMFS_SHOW");
// GMFS_FILM=grand+tempo makes the clips of scr_fs_shows, with their sound
clips = environment_get_variable("GMFS_FILM");
if (clips != "") global.fs_show = "clips";

// Before fluidsynth_init every call fails cleanly
fs_test("note_on before init returns NotInitialized", fluidsynth_note_on(0, 60, 100) == FluidSynthError.NotInitialized);
fs_test("player_play before init returns NotInitialized", fluidsynth_player_play(1) == FluidSynthError.NotInitialized);

var _settings = new FluidSynthSettings();
_settings.buffer_frames = 512;   // 256 = less latency, more CPU
_settings.gain = 0.2;
var _r = fluidsynth_init(_settings);
fs_test("init", _r == FluidSynthError.Ok, fluidsynth_last_error());
fs_test("init twice returns AlreadyInitialized", fluidsynth_init(undefined) == FluidSynthError.AlreadyInitialized);

if (_r == FluidSynthError.Ok)
{
    global.fs_ok = true;
    fs_autotest_log("version: " + fluidsynth_get_version());
    fs_autotest_log("devices: " + string(fluidsynth_device_count()) + ", first: " + fluidsynth_device_name(0));

    // SF3 first, from a buffer (works on every platform). Alone in the stack, so the render below proves its
    // Ogg Vorbis samples decode.
    global.fs_sf3 = fs_check(fs_demo_load_soundfont_buffer("VintageDreamsWaves-v2.sf3"), "load SF3");
    fs_test("load .sf3 from a buffer", global.fs_sf3 > 0, fluidsynth_last_error());
    if (global.fs_sf3 > 0)
    {
        var _b = buffer_create(44100 * 4 * 2, buffer_fixed, 1);
        var _res = fluidsynth_render_note_to_buffer(0, 68, 72, 110, 0.5, _b, 0, FluidSynthSampleFormat.S16, undefined);
        fs_test("SF3 note renders audio", _res.success && _res.peak > 0.01, $"peak={_res.peak} frames={_res.frames} {_res.message}");
        var _gml_peak = fs_demo_buffer_peak_s16(_b, 0, _res.bytes);
        fs_test("SF3 note: the buffer holds the samples", abs(_gml_peak - _res.peak) < 0.01 && _gml_peak > 0.01, $"buffer peak={_gml_peak}");
        sf3_peak = _res.peak;
        buffer_delete(_b);
    }

    // SF2 from a file path, on top of the stack (newest first)
    global.fs_sf2 = fs_check(fluidsynth_soundfont_load(fs_demo_datafile_path("VintageDreamsWaves-v2.sf2"), true), "load SF2");
    fs_test("load .sf2 from a file", global.fs_sf2 > 0, fluidsynth_last_error());
    if (global.fs_sf2 > 0 && global.fs_sf3 > 0)
    {
        var _n2 = fluidsynth_soundfont_preset_count(global.fs_sf2), _n3 = fluidsynth_soundfont_preset_count(global.fs_sf3);
        fs_test("SF2 and SF3 have the same presets", _n2 == _n3 && _n2 == 136, $"sf2={_n2} sf3={_n3}");
        var _p2 = fluidsynth_soundfont_get_preset(global.fs_sf2, 10), _p3 = fluidsynth_soundfont_get_preset(global.fs_sf3, 10);
        fs_test("preset structs match", !is_undefined(_p2) && !is_undefined(_p3) && _p2.name == _p3.name && _p2.program == _p3.program,
                is_undefined(_p2) ? "undefined" : _p2.name);
        var _b = buffer_create(44100 * 4 * 2, buffer_fixed, 1);
        var _res = fluidsynth_render_note_to_buffer(0, 68, 72, 110, 0.5, _b, 0, FluidSynthSampleFormat.S16, undefined);
        fs_test("SF2 note renders audio, close to the SF3 one", _res.success && _res.peak > 0.01 && abs(_res.peak - sf3_peak) < 0.25,
                $"sf2 peak={_res.peak} sf3 peak={sf3_peak}");
        buffer_delete(_b);
    }

    // The orchestra is 19 MB: it loads in the background, on top of the others (the newest one is asked first)
    var _path = fs_demo_datafile_path("fs_demo_orchestra.sf3");
    if (global.fs_autotest || global.fs_show != "")
    {
        var _t0 = get_timer();
        global.fs_orchestra = fs_check(fluidsynth_soundfont_load(_path, true), "load the orchestra");
        fs_test("load the orchestra (.sf3 from a file)", global.fs_orchestra > 0, $"{(get_timer() - _t0) / 1000} ms");
    }
    else fs_check(fluidsynth_soundfont_load_async(_path, true, function(_handle) { global.fs_orchestra = fs_check(_handle, "load the orchestra"); }), "soundfont_load_async");
}
else
{
    global.fs_last_message = "fluidsynth_init failed (" + string(_r) + "): " + fluidsynth_last_error();
}

stats = undefined;
stats_timer = 0;

autotest_rooms = [rm_fs_band, rm_fs_piano, rm_fs_keyboard, rm_fs_player, rm_fs_effects, rm_fs_soundfonts, rm_fs_render];
autotest_frames = [230, 230, 150, 420, 150, 150, 300];
autotest_index = -1;
autotest_timer = 30;
if (global.fs_show == "clips") clips = new FsClips(clips);
else if (global.fs_show != "") room_goto(global.fs_show == "piano" ? rm_fs_piano : rm_fs_band);
else if (!global.fs_autotest && global.fs_ok) room_goto(rm_fs_piano);     // the demo starts with the concert; its button Menu leads to the rest
