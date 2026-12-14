fs_draw_header("5. Render", "Offline renders use the loaded SoundFonts on a separate synth: nothing is heard until you play the result.");
var _w = display_get_gui_width();

fs_ui_panel(24, 76, _w - 48, 210);
if (fs_ui_button(40, 92, 300, 44, wav_busy ? "Rendering..." : "Song -> WAV file (async)", wav_busy)) render_wav();
if (fs_ui_button(350, 92, 160, 44, "Play WAV") && wav_sound >= 0) { audio_stop_all(); audio_play_sound(wav_sound, 1, false); }
if (!is_undefined(wav_result))
    fs_ui_text(530, 100, wav_result.success ? $"{wav_result.path}\n{string_format(wav_result.seconds, 1, 1)} s, {wav_result.bytes div 1024} KB, peak {string_format(wav_result.peak, 1, 3)}" : wav_result.message, wav_result.success ? FS_COL_TEXT : c_red);

if (fs_ui_button(40, 150, 300, 44, "Jingle -> buffer -> sound")) { render_clip(); if (clip_sound >= 0) audio_play_sound(clip_sound, 1, false); }
if (fs_ui_button(40, 210, 140, 44, "SFX: snare")) { var _s = render_note(128, 2, 38, 0.1); if (_s >= 0) audio_play_sound(_s, 1, false); }
if (fs_ui_button(190, 210, 140, 44, "SFX: laser")) { var _s = render_note(0, 115, 72, 0.3); if (_s >= 0) audio_play_sound(_s, 1, false); }
if (fs_ui_button(340, 210, 140, 44, "SFX: bell")) { var _s = render_note(0, 0, 84, 0.2); if (_s >= 0) audio_play_sound(_s, 1, false); }
if (fs_ui_button(490, 210, 140, 44, "SFX: thunder")) { var _s = render_note(0, 98, 48, 1.0); if (_s >= 0) audio_play_sound(_s, 1, false); }
fs_ui_text(650, 218, $"{array_length(note_sounds)} buffer sounds made", FS_COL_DIM);

// Waveform of the last buffer
var _wx = 24, _wy = 300, _ww = _w - 48, _wh = 330;
fs_ui_panel(_wx, _wy, _ww, _wh);
if (clip_buffer >= 0 && !is_undefined(clip_result) && clip_result.success)
{
    var _frames = clip_result.frames;
    var _mid = _wy + _wh / 2;
    draw_set_colour(FS_COL_ACCENT);
    var _step = max(1, _frames div _ww);
    for (var _i = 0; _i < _ww; _i++)
    {
        var _f = _i * _step;
        if (_f >= _frames) break;
        var _lo = 0, _hi = 0;
        for (var _j = 0; _j < _step; _j += max(1, _step div 16))
        {
            var _v = buffer_peek(clip_buffer, ((_f + _j) * 2) * 2, buffer_s16) / 32767;
            _lo = min(_lo, _v); _hi = max(_hi, _v);
        }
        draw_line(_wx + _i, _mid - _hi * _wh / 2, _wx + _i, _mid - _lo * _wh / 2);
    }
    fs_ui_text(_wx + 12, _wy + 8, $"{string_format(clip_result.seconds, 1, 2)} s, {_frames} frames at {clip_result.sample_rate} Hz, peak {string_format(clip_result.peak, 1, 3)}, rms {string_format(clip_result.rms, 1, 3)}", FS_COL_DIM);
}
