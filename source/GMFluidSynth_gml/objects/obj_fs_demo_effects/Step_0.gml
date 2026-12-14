t++;
if (keyboard_check_pressed(vk_space)) playing = !playing;

// Arpeggio: a note every 12 frames, released after 6 (the reverb tail is what you hear between)
if (playing && --arp_timer <= 0)
{
    arp_timer = 12;
    last_key = arp[arp_index];
    arp_index = (arp_index + 1) mod array_length(arp);
    fluidsynth_note_on(channel, last_key, 100);
}
if (arp_timer == 6 && last_key >= 0) { fluidsynth_note_off(channel, last_key); last_key = -1; }

// Autotest: the reverb tail makes a rendered note longer; parameters are checked
if (global.fs_autotest && t == 30)
{
    var _b = buffer_create(44100 * 4 * 8, buffer_fixed, 1);
    var _dry = new FluidSynthRenderOptions();
    _dry.reverb = false; _dry.chorus = false;
    var _wet = new FluidSynthRenderOptions();
    _wet.reverb = true; _wet.tail_seconds = 2;
    var _a = fluidsynth_render_note_to_buffer(0, 119, 72, 110, 0.3, _b, 0, FluidSynthSampleFormat.S16, _dry);
    var _c = fluidsynth_render_note_to_buffer(0, 119, 72, 110, 0.3, _b, 0, FluidSynthSampleFormat.S16, _wet);
    fs_test("reverb adds a tail to a rendered note", _a.success && _c.success && _c.frames > _a.frames + 44100,
            $"dry={_a.seconds}s wet={_c.seconds}s");
    buffer_delete(_b);
    fs_test("reverb_set rejects room_size 2", fluidsynth_reverb_set(2, 0, 0, 0) == FluidSynthError.InvalidArgument);
    fs_test("chorus_set triangle", fluidsynth_chorus_set(4, 2, 0.5, 10, FluidSynthChorusType.Triangle) == FluidSynthError.Ok);
    fs_test("set_gain 11 is refused", fluidsynth_set_gain(11) == FluidSynthError.InvalidArgument);
    fs_test("set_gain / get_gain", fluidsynth_set_gain(0.3) == FluidSynthError.Ok && abs(fluidsynth_get_gain() - 0.3) < 0.001);
    fs_test("set_interpolation", fluidsynth_set_interpolation(-1, FluidSynthInterpolation.SeventhOrder) == FluidSynthError.Ok);
    fluidsynth_set_interpolation(-1, FluidSynthInterpolation.FourthOrder);
    global.fs_last_message = "";
}
