t++;
if (!global.fs_autotest) exit;

// Autotest: WAV file (async), buffer, note SFX, buffer sounds play, errors
if (t == 2)
{
    render_wav();
    fs_test("render_midi_to_wav started", wav_busy);
    var _r = render_clip();
    fs_test("render_midi_to_buffer is not silent", _r.success && _r.peak > 0.01 && _r.frames > 44100, $"peak={_r.peak} rms={_r.rms} s={_r.seconds} {_r.message}");
    fs_test("the jingle at the demo gain is not clipped", _r.peak < 1, _r.peak);
    var _gml = fs_demo_buffer_peak_s16(clip_buffer, 0, _r.bytes);
    fs_test("rendered buffer read back in GML is not silent", _gml > 0.01, _gml);
    fs_test("buffer sound plays", clip_sound >= 0 && audio_play_sound(clip_sound, 1, false) >= 0, clip_sound);

    var _snd = render_note(128, 2, 38, 0.1);   // TR-808 snare
    fs_test("drum note (bank 128) renders", _snd >= 0 && clip_result.peak > 0.01, clip_result.peak);
    var _f = buffer_create(44100 * 8 * 2, buffer_fixed, 1);
    var _rf = fluidsynth_render_note_to_buffer(0, 0, 60, 100, 0.2, _f, 0, FluidSynthSampleFormat.F32, undefined);
    fs_test("F32 render", _rf.success && _rf.peak > 0.01 && abs(buffer_peek(_f, 4000 * 4, buffer_f32)) <= 1.5, _rf.peak);
    buffer_delete(_f);

    var _tiny = buffer_create(4, buffer_fixed, 1);
    fs_test("tiny buffer is BufferTooSmall", fluidsynth_render_note_to_buffer(0, 0, 60, 100, 0.2, _tiny, 0, FluidSynthSampleFormat.S16, undefined).error == FluidSynthError.BufferTooSmall);
    buffer_delete(_tiny);
    var _o = new FluidSynthRenderOptions();
    _o.loops = -1;
    var _big = buffer_create(1024, buffer_fixed, 1);
    fs_test("loops -1 render is refused", fluidsynth_render_midi_to_buffer(fs_demo_datafile_path("fs_demo_jingle.mid"), _big, 0, FluidSynthSampleFormat.S16, _o).error == FluidSynthError.InvalidArgument);
    fs_test("missing MIDI file is FileNotFound", fluidsynth_render_midi_to_buffer("no/such.mid", _big, 0, FluidSynthSampleFormat.S16, undefined).error == FluidSynthError.FileNotFound);
    buffer_delete(_big);
    global.fs_last_message = "";
}
if (t == 280)
{
    var _r = wav_result;
    fs_test("WAV callback: success", !is_undefined(_r) && _r.success, is_undefined(_r) ? "no callback yet" : _r.message);
    if (!is_undefined(_r) && _r.success)
    {
        fs_test("WAV is not silent", _r.peak > 0.01 && _r.rms > 0.001, $"peak={_r.peak} rms={_r.rms}");
        fs_test("WAV length ~ the song + tail", _r.seconds > 25 && _r.seconds < 32, _r.seconds);
        fs_test("WAV file on disk", file_exists(wav_path) && wav_file_size == _r.bytes + 44, $"size={wav_file_size} bytes={_r.bytes}");
        fs_test("WAV data read back in GML is not silent", wav_buffer >= 0 && fs_demo_buffer_peak_s16(wav_buffer, 44100 * 4 * 5, 44100 * 4) > 0.01);
        fs_test("WAV buffer sound plays", wav_sound >= 0 && audio_play_sound(wav_sound, 1, false) >= 0);
    }
}
