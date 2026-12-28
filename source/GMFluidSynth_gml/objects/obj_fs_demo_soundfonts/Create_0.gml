/// SoundFonts: load (file, buffer, async), unload, browse presets, what each channel plays
extra = [];            // SoundFonts loaded on this page (unloaded when leaving it)
selected = global.fs_sf2 > 0 ? global.fs_sf2 : global.fs_sf3;
scroll = 0;
loading = false;
t = 0;
async_result = 0;

load_async = function()
{
    if (loading) return;
    loading = true;
    fs_check(fluidsynth_soundfont_load_async(fs_demo_datafile_path("VintageDreamsWaves-v2.sf2"), false, function(_handle)
    {
        loading = false;
        async_result = _handle;
        if (fs_check(_handle, "soundfont_load_async") > 0) { array_push(extra, _handle); selected = _handle; scroll = 0; }
    }), "soundfont_load_async");
};

/// Every SoundFont this demo knows about, newest last
all_soundfonts = function()
{
    var _a = [];
    if (fluidsynth_soundfont_is_valid(global.fs_sf3)) array_push(_a, global.fs_sf3);
    if (fluidsynth_soundfont_is_valid(global.fs_sf2)) array_push(_a, global.fs_sf2);
    if (fs_orchestra_ready() && fluidsynth_soundfont_is_valid(global.fs_orchestra)) array_push(_a, global.fs_orchestra);
    for (var _i = 0; _i < array_length(extra); _i++) if (fluidsynth_soundfont_is_valid(extra[_i])) array_push(_a, extra[_i]);
    return _a;
};
