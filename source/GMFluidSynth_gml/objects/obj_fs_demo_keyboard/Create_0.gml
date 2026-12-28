/// Keyboard: play the SoundFont live on channel 0
channel = 0;
soundfont = fs_orchestra_ready() && !global.fs_autotest ? global.fs_orchestra : (global.fs_sf2 > 0 ? global.fs_sf2 : global.fs_sf3);
preset_index = 0;
preset_count = soundfont > 0 ? fluidsynth_soundfont_preset_count(soundfont) : 0;
velocity = 100;
octave = 4;            // the A key plays C4 (key 60)
bend = 8192;
mod_wheel = 0;
sustain = false;
mouse_key = -1;
held = {};             // computer key -> MIDI key held
t = 0;

// Computer keys: a piano row (A W S E D F T G Y H U J K = C .. C)
key_map = ["A", "W", "S", "E", "D", "F", "T", "G", "Y", "H", "U", "J", "K"];

select_preset = function(_index)
{
    if (preset_count <= 0) return;
    preset_index = (_index + preset_count) mod preset_count;
    var _p = fluidsynth_soundfont_get_preset(soundfont, preset_index);
    if (is_undefined(_p)) return;
    fluidsynth_all_notes_off(channel);
    // Bank 128 holds the drum kits
    fs_check(fluidsynth_program_select(channel, soundfont, _p.bank, _p.program), "program_select");
};
// Start on the grand piano, or on a pad-like sound of the synthesizers
for (var _i = 0; _i < preset_count; _i++)
{
    var _p = fluidsynth_soundfont_get_preset(soundfont, _i);
    if (_p.bank == 0 && _p.program == (soundfont == global.fs_orchestra ? 0 : 90)) { preset_index = _i; break; }
}
select_preset(preset_index);
