/// Render: MIDI to a WAV file (async) or a buffer, notes to buffers -> GameMaker buffer sounds
wav_path = game_save_id + "fs_demo_song.wav";
wav_result = undefined;
wav_busy = false;
wav_sound = -1;
wav_buffer = -1;
wav_file_size = 0;

clip_buffer = -1;      // last buffer rendered here (drawn as a waveform)
clip_sound = -1;
clip_result = undefined;
note_sounds = [];      // [sound, buffer] pairs made from notes
t = 0;

/// Frees a buffer sound and its buffer
free_sound = function(_sound, _buffer)
{
    if (_sound >= 0) audio_free_buffer_sound(_sound);
    if (_buffer >= 0) buffer_delete(_buffer);
};

render_wav = function()
{
    if (wav_busy) return;
    wav_busy = true;
    var _o = new FluidSynthRenderOptions();
    _o.tail_seconds = 2;
    var _r = fluidsynth_render_midi_to_wav(fs_demo_datafile_path("fs_demo_song.mid"), wav_path, _o, function(_res)
    {
        wav_busy = false;
        wav_result = _res;
        if (!_res.success) { global.fs_last_message = "render_midi_to_wav: " + _res.message; return; }
        // GameMaker plays WAV data through a buffer sound. buffer_load gives a grow buffer, which buffer sounds refuse
        // in IDE runs: copy the samples (after the 44-byte header) into a fixed buffer.
        free_sound(wav_sound, wav_buffer);
        var _file = buffer_load(wav_path);
        wav_file_size = buffer_get_size(_file);
        wav_buffer = buffer_create(_res.bytes, buffer_fixed, 1);
        buffer_copy(_file, 44, _res.bytes, wav_buffer, 0);
        buffer_delete(_file);
        wav_sound = audio_create_buffer_sound(wav_buffer, buffer_s16, _res.sample_rate, 0, _res.bytes, audio_stereo);
    });
    if (fs_check(_r, "render_midi_to_wav") < 0) wav_busy = false;
};

// The extension writes rendered samples straight into the buffer's memory, which does not move GameMaker's "used
// size" of the buffer: buffer sounds and buffer_copy would see an empty buffer. Mark the bytes as used first.

/// Renders the jingle into a buffer and makes a buffer sound of it
render_clip = function()
{
    free_sound(clip_sound, clip_buffer);
    clip_sound = -1;
    clip_buffer = buffer_create(44100 * 4 * 8, buffer_fixed, 1);   // room for 8 s of 16-bit stereo
    clip_result = fluidsynth_render_midi_to_buffer(fs_demo_datafile_path("fs_demo_jingle.mid"), clip_buffer, 0, FluidSynthSampleFormat.S16, undefined);
    if (clip_result.success)
    {
        buffer_set_used_size(clip_buffer, clip_result.bytes);
        clip_sound = audio_create_buffer_sound(clip_buffer, buffer_s16, clip_result.sample_rate, 0, clip_result.bytes, audio_stereo);
    }
    else global.fs_last_message = "render_midi_to_buffer: " + clip_result.message;
    return clip_result;
};

/// A sound effect from one note of a preset
render_note = function(_bank, _program, _key, _hold)
{
    var _b = buffer_create(44100 * 4 * 4, buffer_fixed, 1);
    var _res = fluidsynth_render_note_to_buffer(_bank, _program, _key, 120, _hold, _b, 0, FluidSynthSampleFormat.S16, undefined);
    if (!_res.success) { buffer_delete(_b); global.fs_last_message = "render_note_to_buffer: " + _res.message; return -1; }
    buffer_set_used_size(_b, _res.bytes);
    var _snd = audio_create_buffer_sound(_b, buffer_s16, _res.sample_rate, 0, _res.bytes, audio_stereo);
    array_push(note_sounds, [_snd, _b]);
    free_sound(clip_sound, -1);   // show this one as the waveform
    clip_sound = -1;
    if (clip_buffer >= 0) buffer_delete(clip_buffer);
    clip_buffer = buffer_create(_res.bytes, buffer_fixed, 1);
    buffer_copy(_b, 0, _res.bytes, clip_buffer, 0);
    clip_result = _res;
    return _snd;
};
