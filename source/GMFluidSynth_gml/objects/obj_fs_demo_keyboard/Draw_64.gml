fs_draw_header("3. Keyboard", "Mouse or keys A W S E D F T G Y H U J K.  Z / X: octave.  Left / right: preset.  Space: sustain pedal.");
var _w = display_get_gui_width();

// Preset picker
var _p = preset_count > 0 ? fluidsynth_soundfont_get_preset(soundfont, preset_index) : undefined;
fs_ui_panel(24, 76, _w - 48, 150);
if (fs_ui_button(40, 92, 48, 40, "<")) select_preset(preset_index - 1);
if (fs_ui_button(96, 92, 48, 40, ">")) select_preset(preset_index + 1);
fs_ui_text(160, 92, is_undefined(_p) ? "no preset" : $"{_p.name}", FS_COL_ACCENT);
fs_ui_text(160, 114, is_undefined(_p) ? "" : $"bank {_p.bank}, program {_p.program}   ({preset_index + 1} of {preset_count})", FS_COL_DIM);
var _fonts = [global.fs_orchestra, global.fs_sf2, global.fs_sf3], _names = ["Orchestra", "Synths .sf2", "Synths .sf3"];
for (var _i = 0; _i < 3; _i++) if (fs_ui_button(40 + _i * 124, 150, 116, 40, _names[_i], soundfont == _fonts[_i]) && _fonts[_i] > 0 && soundfont != _fonts[_i])
{
    soundfont = _fonts[_i];
    preset_count = fluidsynth_soundfont_preset_count(soundfont);
    select_preset(_i == 0 ? 0 : preset_index);
}
if (fs_ui_button(412, 150, 130, 40, "Sustain", sustain)) { sustain = !sustain; fluidsynth_cc(channel, 64, sustain ? 127 : 0); }

velocity = round(fs_ui_slider(560, 92, 220, "Velocity", velocity, 1, 127, 0));
var _nb = fs_ui_slider(820, 92, 220, "Pitch bend", bend, 0, 16383, 0);
if (!mouse_check_button(mb_left)) _nb = 8192;   // springs back like a wheel
if (_nb != bend) { bend = round(_nb); fluidsynth_pitch_bend(channel, bend); }
var _mw = round(fs_ui_slider(560, 150, 220, "Mod wheel (CC 1)", mod_wheel, 0, 127, 0));
if (_mw != mod_wheel) { mod_wheel = _mw; fluidsynth_cc(channel, 1, mod_wheel); }
fs_ui_text(820, 150, $"Octave {octave}  (A = C{octave})", FS_COL_TEXT);

// Piano: 3 octaves around the current one
var _first = octave * 12, _last = _first + 36;
var _hover = fs_draw_piano(24, 260, _w - 48, 300, _first, _last, channel);
if (mouse_check_button_pressed(mb_left) && _hover >= 0)
{
    mouse_key = _hover;
    fs_check(fluidsynth_note_on(channel, _hover, velocity), "note_on");
}
if (mouse_check_button(mb_left) && mouse_key >= 0 && _hover >= 0 && _hover != mouse_key)
{
    fluidsynth_note_off(channel, mouse_key);   // glissando
    mouse_key = _hover;
    fluidsynth_note_on(channel, mouse_key, velocity);
}
fs_ui_text(24, 580, "Notes light up from fluidsynth_key_is_down(), so the player page uses the same piano.", FS_COL_DIM);
