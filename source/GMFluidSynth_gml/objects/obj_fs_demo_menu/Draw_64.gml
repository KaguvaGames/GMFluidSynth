var _w = display_get_gui_width();
fs_ui_text(_w / 2, 60, "GMFluidSynth", FS_COL_ACCENT, fa_center);
fs_ui_text(_w / 2, 88, global.fs_ok ? fluidsynth_get_version() : "FluidSynth is not running: see the message below", FS_COL_DIM, fa_center);
fs_ui_text(_w / 2, 112, "SoundFont music and instruments. SoundFonts: part of MuseScore General (MIT), and Vintage Dreams Waves v2 (c) Ian Wilson, freeware.", FS_COL_TEXT, fa_center);

var _y = 150;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (fs_ui_button(_w / 2 - 330, _y, 280, 52, string(_i + 1) + ".  " + _p[0]) && global.fs_ok) room_goto(_p[1]);
    draw_set_colour(FS_COL_DIM);
    draw_text_ext(_w / 2 - 30, _y + 4, _p[2], 20, 600);
    _y += 60;
}
fs_ui_text(_w / 2, _y + 20, "ESC quits.  FluidSynth is LGPL-2.1, linked dynamically: see the README.", FS_COL_DIM, fa_center);
