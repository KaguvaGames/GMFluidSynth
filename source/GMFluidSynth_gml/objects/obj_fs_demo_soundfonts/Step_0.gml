t++;
scroll = max(0, scroll + (mouse_wheel_down() - mouse_wheel_up()) * 3);

if (!global.fs_autotest) exit;

// Autotest: async load + callback, unload, handles, errors
if (t == 2)
{
    load_async();
    fs_test("missing file is FileNotFound", fluidsynth_soundfont_load("no/such/file.sf2", false) == FluidSynthError.FileNotFound);
    var _b = buffer_create(1000, buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, 7, 1000);
    fs_test("garbage buffer is LoadFailed", fluidsynth_soundfont_load_buffer(_b, 0, 1000, false) == FluidSynthError.LoadFailed, fluidsynth_last_error());
    fs_test("size past the buffer is InvalidArgument", fluidsynth_soundfont_load_buffer(_b, 10, 1000, false) == FluidSynthError.InvalidArgument);
    buffer_delete(_b);
    fs_test("preset out of range is undefined", is_undefined(fluidsynth_soundfont_get_preset(global.fs_sf2, 9999)));
    fs_test("soundfont name", fluidsynth_soundfont_get_name(global.fs_sf2) == "VintageDreamsWaves-v2.sf2", fluidsynth_soundfont_get_name(global.fs_sf2));
    global.fs_last_message = "";
}
if (t == 100)
{
    fs_test("async load: callback with a handle", async_result > 0 && fluidsynth_soundfont_is_valid(async_result), async_result);
    if (async_result > 0)
    {
        fs_test("unload", fluidsynth_soundfont_unload(async_result, true) == FluidSynthError.Ok);
        fs_test("unloaded handle is no longer valid", !fluidsynth_soundfont_is_valid(async_result));
        fs_test("unload twice is InvalidHandle", fluidsynth_soundfont_unload(async_result, true) == FluidSynthError.InvalidHandle);
        global.fs_last_message = "";
        extra = [];
        selected = global.fs_sf2;
    }
}
