fs_draw_header("6. SoundFonts", "Click a SoundFont, then a preset to hear it on channel 0.  Wheel: scroll.  The newest SoundFont is searched first.");
var _w = display_get_gui_width();
var _list = all_soundfonts();

// Loaded SoundFonts
fs_ui_panel(24, 76, 380, 560);
fs_ui_text(40, 86, "Loaded (oldest first)", FS_COL_DIM);
var _y = 112;
for (var _i = 0; _i < array_length(_list); _i++)
{
    var _h = _list[_i];
    if (fs_ui_button(40, _y, 348, 36, $"#{_h}  {fluidsynth_soundfont_get_name(_h)}  ({fluidsynth_soundfont_preset_count(_h)})", _h == selected)) { selected = _h; scroll = 0; }
    _y += 44;
}
if (fs_ui_button(40, 520, 348, 40, loading ? "Loading..." : "Load the SF2 again (async)", loading)) load_async();
if (fs_ui_button(40, 568, 348, 40, "Unload the last one loaded here") && array_length(extra) > 0)
{
    var _h = array_pop(extra);
    fs_check(fluidsynth_soundfont_unload(_h, true), "unload");
    if (selected == _h) selected = global.fs_sf2;
}

// Presets of the selected SoundFont
var _px = 420;
fs_ui_panel(_px, 76, 420, 560);
if (fluidsynth_soundfont_is_valid(selected))
{
    var _n = fluidsynth_soundfont_preset_count(selected);
    scroll = min(scroll, max(0, _n - 20));
    for (var _i = scroll; _i < min(_n, scroll + 20); _i++)
    {
        var _p = fluidsynth_soundfont_get_preset(selected, _i);
        var _ry = 86 + (_i - scroll) * 27;
        if (fs_ui_button(_px + 12, _ry, 396, 24, $"{_p.bank}:{_p.program}  {_p.name}"))
        {
            fs_check(fluidsynth_program_select(0, selected, _p.bank, _p.program), "program_select");
            fluidsynth_note_on(0, 60, 110);
            alarm[0] = 20;
        }
    }
}

// What every channel plays
var _cx = 856;
fs_ui_panel(_cx, 76, _w - _cx - 24, 560);
fs_ui_text(_cx + 12, 86, "Channels (fluidsynth_channel_get_info)", FS_COL_DIM);
for (var _c = 0; _c < 16; _c++)
{
    var _info = fluidsynth_channel_get_info(_c);
    var _txt = is_undefined(_info) || _info.name == "" ? "-" : $"#{_info.soundfont} {_info.bank}:{_info.program} {_info.name}";
    fs_ui_text(_cx + 12, 112 + _c * 30, $"{_c}: {_txt}", _c == 9 ? FS_COL_ACCENT : FS_COL_TEXT);
}
