t++;
var _base = (octave + 1) * 12;

// Computer keys
for (var _i = 0; _i < array_length(key_map); _i++)
{
    var _ch = ord(key_map[_i]);
    if (keyboard_check_pressed(_ch))
    {
        var _k = _base + _i;
        held[$ key_map[_i]] = _k;
        fs_check(fluidsynth_note_on(channel, _k, velocity), "note_on");
    }
    if (keyboard_check_released(_ch) && variable_struct_exists(held, key_map[_i]))
    {
        fluidsynth_note_off(channel, held[$ key_map[_i]]);
        variable_struct_remove(held, key_map[_i]);
    }
}
if (keyboard_check_pressed(ord("Z"))) octave = max(0, octave - 1);
if (keyboard_check_pressed(ord("X"))) octave = min(8, octave + 1);
if (keyboard_check_pressed(vk_left)) select_preset(preset_index - 1);
if (keyboard_check_pressed(vk_right)) select_preset(preset_index + 1);
if (keyboard_check_pressed(vk_space))
{
    sustain = !sustain;
    fluidsynth_cc(channel, 64, sustain ? 127 : 0);
}

// Mouse on the piano (the Draw GUI event finds the key under the mouse)
if (mouse_check_button_released(mb_left) && mouse_key >= 0)
{
    fluidsynth_note_off(channel, mouse_key);
    mouse_key = -1;
}

// Autotest: live notes reach the audio device, keys light up, controllers stick, bad arguments are refused
if (global.fs_autotest)
{
    if (t == 5)
    {
        fs_test("program_select", fluidsynth_program_select(channel, soundfont, 0, 68) == FluidSynthError.Ok, fluidsynth_last_error());
        fluidsynth_note_on(channel, 60, 110);
        fluidsynth_note_on(channel, 64, 110);
        fluidsynth_note_on(channel, 67, 110);
    }
    if (t == 40)
    {
        var _s = fluidsynth_get_stats();
        fs_test("live notes reach the audio device (peak > 0)", _s.peak > 0.001, $"peak={_s.peak} voices={_s.voices} frames={_s.frames_rendered}");
        fs_test("voices are sounding", _s.voices > 0, _s.voices);
        fs_test("key_is_down while held", fluidsynth_key_is_down(channel, 64));
        var _info = fluidsynth_channel_get_info(channel);
        var _p = fluidsynth_soundfont_get_preset(soundfont, 0);
        fs_test("channel_get_info names the preset", !is_undefined(_info) && _info.program == 68 && _info.soundfont == soundfont && _info.name != "",
                is_undefined(_info) ? "undefined" : $"{_info.name} sf={_info.soundfont} prog={_info.program}");
        fluidsynth_cc(channel, 7, 90);
        fs_test("cc / get_cc", fluidsynth_get_cc(channel, 7) == 90);
        fs_test("pitch_bend", fluidsynth_pitch_bend(channel, 10000) == FluidSynthError.Ok);
        fluidsynth_pitch_bend(channel, 8192);
        fluidsynth_cc(channel, 7, 100);
    }
    if (t == 60)
    {
        fluidsynth_note_off(channel, 60);
        fluidsynth_note_off(channel, 64);
        fluidsynth_note_off(channel, 67);
        fs_test("key released after note_off", !fluidsynth_key_is_down(channel, 64));
        fs_test("note_on channel 16 is InvalidArgument", fluidsynth_note_on(16, 60, 100) == FluidSynthError.InvalidArgument);
        fs_test("note_on key 128 is InvalidArgument", fluidsynth_note_on(0, 128, 100) == FluidSynthError.InvalidArgument);
        fs_test("program_select bad SoundFont is InvalidHandle", fluidsynth_program_select(0, 9999, 0, 0) == FluidSynthError.InvalidHandle);
        fs_test("program_select missing preset is refused", fluidsynth_program_select(0, soundfont, 5, 0) == FluidSynthError.InvalidArgument);
        global.fs_last_message = "";
        fluidsynth_note_on(9, 36, 120);   // drums: channel 9 plays bank 128
        fluidsynth_note_on(channel, 72, 100);
    }
    if (t == 100)
    {
        fs_test("all_notes_off(-1)", fluidsynth_all_notes_off(-1) == FluidSynthError.Ok && !fluidsynth_key_is_down(channel, 72));
    }
}
