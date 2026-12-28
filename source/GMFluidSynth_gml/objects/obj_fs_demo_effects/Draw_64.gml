fs_draw_header("5. Reverb & chorus", "Space: start / stop the arpeggio.  The effects are global; each channel sends to them with CC 91 / CC 93.");
var _w = display_get_gui_width();

// Reverb
fs_ui_panel(24, 76, _w / 2 - 36, 330);
if (fs_ui_button(40, 92, 160, 40, reverb_on ? "Reverb: on" : "Reverb: off", reverb_on)) { reverb_on = !reverb_on; fluidsynth_reverb_set_enabled(reverb_on); }
var _r = [room_size, damping, width, level];
room_size = fs_ui_slider(40, 150, 300, "Room size", room_size, 0, 1, 2);
damping = fs_ui_slider(40, 210, 300, "Damping", damping, 0, 1, 2);
width = fs_ui_slider(40, 270, 300, "Width", width, 0, 100, 0);
level = fs_ui_slider(40, 330, 300, "Level", level, 0, 1, 2);
if (_r[0] != room_size || _r[1] != damping || _r[2] != width || _r[3] != level) fs_check(fluidsynth_reverb_set(room_size, damping, width, level), "reverb_set");

// Chorus
var _x = _w / 2 + 12;
fs_ui_panel(_x, 76, _w / 2 - 36, 330);
if (fs_ui_button(_x + 16, 92, 160, 40, chorus_on ? "Chorus: on" : "Chorus: off", chorus_on)) { chorus_on = !chorus_on; fluidsynth_chorus_set_enabled(chorus_on); }
if (fs_ui_button(_x + 190, 92, 160, 40, chorus_tri ? "Wave: triangle" : "Wave: sine", chorus_tri))
{
    chorus_tri = !chorus_tri;
    fluidsynth_chorus_set(chorus_voices, chorus_level, chorus_speed, chorus_depth, chorus_tri ? FluidSynthChorusType.Triangle : FluidSynthChorusType.Sine);
}
var _c = [chorus_voices, chorus_level, chorus_speed, chorus_depth];
chorus_voices = round(fs_ui_slider(_x + 16, 150, 300, "Voices", chorus_voices, 0, 10, 0));
chorus_level = fs_ui_slider(_x + 16, 210, 300, "Level", chorus_level, 0, 10, 1);
chorus_speed = fs_ui_slider(_x + 16, 270, 300, "Speed (Hz)", chorus_speed, 0.1, 5, 2);
chorus_depth = fs_ui_slider(_x + 16, 330, 300, "Depth (ms)", chorus_depth, 0, 40, 1);
if (_c[0] != chorus_voices || _c[1] != chorus_level || _c[2] != chorus_speed || _c[3] != chorus_depth)
    fs_check(fluidsynth_chorus_set(chorus_voices, chorus_level, chorus_speed, chorus_depth, chorus_tri ? FluidSynthChorusType.Triangle : FluidSynthChorusType.Sine), "chorus_set");

// Master gain
fs_ui_panel(24, 420, _w - 48, 90);
var _g = fs_ui_slider(40, 440, 400, "Master gain", gain, 0, 2, 2);
if (_g != gain) { gain = _g; fluidsynth_set_gain(gain); }
var _peak = is_undefined(obj_fs_demo_app.stats) ? 0 : obj_fs_demo_app.stats.peak;
fs_ui_meter(500, 440, 400, "Output peak", _peak, _peak > 1 ? c_red : FS_COL_ACCENT);
