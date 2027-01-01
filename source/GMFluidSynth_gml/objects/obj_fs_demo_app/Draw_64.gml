if (is_struct(clips)) { if (!clips.draw()) game_end(); exit; }
if (global.fs_show != "") exit;
// Footer: synth stats + the last error
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (global.fs_ok && !is_undefined(stats))
{
    fs_ui_text(12, _h - 25, $"{stats.sample_rate} Hz  |  block {stats.buffer_frames}  |  voices {stats.voices}/{stats.polyphony}  |  SoundFonts {stats.soundfonts}  |  players {stats.players_playing}/{stats.players}  |  DSP {round(stats.dsp_load * 100)}%  |  latency ~{round(stats.latency_ms)} ms", FS_COL_DIM);
}
if (global.fs_last_message != "") fs_ui_text(_w - 12, _h - 25, global.fs_last_message, c_red, fa_right);
