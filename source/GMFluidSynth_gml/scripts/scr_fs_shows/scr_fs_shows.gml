// The demo's clips without words, one for each thing the extension does: GMFS_FILM=grand+tempo saves for each one 60 raw pictures (1920x1080, four
// bytes a pixel) for each second, <name>_0001.raw and on, and its sound <name>.wav, in the folder "fluidsynth_show"; -q after a name: every 30th
// picture as PNG. Nothing is played: FluidSynth renders the sound, with every change of the clip at the same moment as in the picture.

/// at: the second of the piece where the clip begins; long: seconds; eye: [second of the clip, eye x y z, at x y z, field of view]
function fs_clips()
{
    return {
        grand: { piece: 0, at: 0.6, long: 11, gain: 1.15, eye: [[0, 0, -27, 17, 0, 6, 6.2, 42], [2.4, -3, -17, 11, -3, 7, 4.8, 45], [6, -7, -12, 8.4, -5, 7, 4.2, 47], [11, 3, -21, 13, 0, 6, 5.6, 43]] },
        impromptu: { piece: 2, at: 14, long: 10, gain: 1.5, eye: [[0, 14, -10, 7.5, 3, 7, 4.2, 48], [5, 6, -13, 9, 2, 7, 4.6, 46], [10, -5, -24, 15, 0, 6, 6.0, 42]] },
        tempo: { piece: 4, at: 8, long: 11, gain: 1.2, speed: [[0, 1], [1.6, 1], [2.8, 0.4], [5.0, 0.4], [6.8, 2.3], [9.4, 2.3], [10.4, 1], [11, 1]],
            eye: [[0, 0, -25, 16, 0, 6, 6.0, 42], [3.2, -4, -14, 9.5, -2, 7, 4.8, 46], [5.4, -3, -15, 10, -1, 7, 5.0, 46], [8, 0, -29, 19, 0, 6, 6.6, 43], [11, 0, -29, 19, 0, 6, 6.6, 43]] },
        instruments: { piece: 1, at: 0.6, long: 12, gain: 1.7, sounds: [
                [2.3, 13, 45, [1.0, 0.72, 0.10], [1.0, 0.36, 0.06], [0.80, 0.42, 0.10]],
                [4.8, 73, 46, [1.0, 0.42, 0.75], [0.60, 0.30, 1.0], [0.62, 0.18, 0.62]],
                [7.2, 19, 19, [1.0, 0.24, 0.14], [0.90, 0.08, 0.20], [0.85, 0.10, 0.10]],
                [9.6, 8, 48, [0.45, 0.85, 1.0], [0.24, 0.42, 1.0], [0.14, 0.34, 0.90]]],
            eye: [[0, 5, -20, 13, 2, 6, 5.4, 43], [6, -2, -24, 16, 0, 6, 6.4, 43], [12, 3, -21, 14, 1, 6, 5.8, 43]] },
        // the piece plays these 4.85 seconds twice: first in a dry room, then in the cathedral. It stops there, so that the hall can be heard alone
        hall: { piece: 4, at: 118.12, long: 12, gain: 1.15, stop: 9.57, space: [[0, 0], [4.68, 0], [4.95, 1], [12, 1]],
            eye: [[0, 1, -16, 9, 1, 7, 5.2, 46], [4.4, 1, -17, 9, 1, 7, 5.6, 46], [7.0, 0, -30, 12, 0, 7, 9.0, 50], [12, 0, -34, 12.5, 0, 7, 9.8, 50]] },
        band: { band: true, at: 66, long: 11, eye: [[0, 0, 2.1, 8.6, 0, 1.7, 0, 2.2], [3.5, -1.7, 1.7, 6.0, -0.8, 1.55, 0, 2.2], [7, 1.9, 1.8, 6.0, 0.9, 1.5, 0, 2.2], [11, 0, 2.05, 8.2, 0, 1.7, 0, 2.2]] },
        parts: { band: true, at: 66, long: 11, joins: [[3, 0], [2, 2.0], [4, 4.0], [1, 6.0], [0, 8.0]],
            eye: [[0, 2.4, 1.6, 4.4, 2.0, 1.2, 0.2, 2.1], [2.0, -1.4, 1.8, 6.4, -1.2, 1.4, 0, 2.1], [4.2, -0.6, 1.9, 6.4, -0.6, 1.5, -0.4, 2.1], [6.4, 1.4, 1.9, 7.2, 0.8, 1.6, -0.3, 2.2], [8.4, 0, 2.1, 8.4, 0, 1.7, 0, 2.2], [11, 0, 2.1, 8.2, 0, 1.7, 0, 2.2]] },
        fonts: { band: true, at: 70, long: 10, other_font: 4.6, eye: [[0, 0, 2.05, 8.0, 0, 1.7, 0, 2.2], [4.6, 0, 1.9, 7.2, 0, 1.6, 0, 2.2], [10, 0, 2.05, 8.2, 0, 1.7, 0, 2.2]] }
    };
}

/// The instruments of the clip, for the page: [name, right hand, left hand, its loudness, the left hand's, and the colours: right, left, the hall]
function fs_piano_sounds()
{
    return [["Piano", 0, 0, 100, 100, undefined, undefined, undefined],
        ["Xylophone", 13, 45, 127, 110, [1.0, 0.72, 0.10], [1.0, 0.36, 0.06], [0.80, 0.42, 0.10]],
        ["Flute and harp", 73, 46, 82, 90, [1.0, 0.42, 0.75], [0.60, 0.30, 1.0], [0.62, 0.18, 0.62]],
        ["Organ", 19, 19, 70, 60, [1.0, 0.24, 0.14], [0.90, 0.08, 0.20], [0.85, 0.10, 0.10]],
        ["Celesta and strings", 8, 48, 127, 80, [0.45, 0.85, 1.0], [0.24, 0.42, 1.0], [0.14, 0.34, 0.90]]];
}

/// A list of [time, value, value, ...]: the values at a time, with soft moves between
function fs_track(_list, _t)
{
    var _n = array_length(_list), _i = 0, _r = [];
    while (_i < _n - 2 && _t > _list[_i + 1][0]) _i++;
    var _a = _list[_i], _b = _list[min(_i + 1, _n - 1)], _k = clamp((_t - _a[0]) / max(0.001, _b[0] - _a[0]), 0, 1);
    _k = _k * _k * (3 - 2 * _k);
    for (_i = 1; _i < array_length(_a); _i++) array_push(_r, lerp(_a[_i], _b[_i], _k));
    return _r;
}

function fs_track_value(_list, _t) { var _r = fs_track(_list, _t); return _r[0]; }

/// The seconds of a song at a beat, and the beat at a second, from its tempo changes
function fs_seconds_at(_song, _beat)
{
    var _t = _song.tempos, _s = 0, _n = array_length(_t);
    for (var _i = 0; _i < _n; _i++)
    {
        var _end = _i + 1 < _n ? _t[_i + 1][0] : 1000000;
        if (_beat < _end) return _s + (_beat - _t[_i][0]) * 60 / _t[_i][1];
        _s += (_end - _t[_i][0]) * 60 / _t[_i][1];
    }
    return _s;
}
function fs_beat_at(_song, _seconds)
{
    var _t = _song.tempos, _s = 0, _n = array_length(_t);
    for (var _i = 0; _i < _n; _i++)
    {
        var _end = _i + 1 < _n ? _t[_i + 1][0] : 1000000, _long = (_end - _t[_i][0]) * 60 / _t[_i][1];
        if (_seconds < _s + _long) return _t[_i][0] + (_seconds - _s) * _t[_i][1] / 60;
        _s += _long;
    }
    return 0;
}

/// A copy of a MIDI file with one more track. _events: [tick, byte, byte, ...] in the order of their ticks. The caller frees the buffer
function fs_midi_add(_file, _events)
{
    var _in = buffer_load(_file), _size = buffer_get_size(_in), _out = buffer_create(_size + 64 + array_length(_events) * 16, buffer_grow, 1), _was = 0;
    buffer_copy(_in, 0, _size, _out, 0);
    buffer_delete(_in);
    buffer_poke(_out, 11, buffer_u8, buffer_peek(_out, 11, buffer_u8) + 1);          // one track more
    buffer_seek(_out, buffer_seek_start, _size);
    static __bytes = function(_b, _list, _from) { for (var _i = _from; _i < array_length(_list); _i++) buffer_write(_b, buffer_u8, _list[_i]); };
    __bytes(_out, [0x4D, 0x54, 0x72, 0x6B, 0, 0, 0, 0], 0);                          // "MTrk" and its length, known at the end
    for (var _i = 0; _i < array_length(_events); _i++)
    {
        var _e = _events[_i], _d = max(0, floor(_e[0] - _was));
        _was += _d;
        if (_d >= 2097152) buffer_write(_out, buffer_u8, 128 + ((_d div 2097152) & 127));
        if (_d >= 16384) buffer_write(_out, buffer_u8, 128 + ((_d div 16384) & 127));
        if (_d >= 128) buffer_write(_out, buffer_u8, 128 + ((_d div 128) & 127));
        buffer_write(_out, buffer_u8, _d & 127);
        __bytes(_out, _e, 1);
    }
    __bytes(_out, [0, 0xFF, 0x2F, 0], 0);
    var _long = buffer_tell(_out) - _size - 8;
    for (var _i = 0; _i < 4; _i++) buffer_poke(_out, _size + 4 + _i, buffer_u8, (_long >> (24 - 8 * _i)) & 255);
    buffer_resize(_out, _size + 8 + _long);
    return _out;
}
function fs_midi_tempo(_tick, _bpm) { var _u = round(60000000 / _bpm); return [_tick, 0xFF, 0x51, 3, (_u >> 16) & 255, (_u >> 8) & 255, _u & 255]; }

/// Seconds of stereo 16-bit sound as a WAV file
function fs_save_wav(_b, _offset, _bytes, _rate, _file)
{
    var _w = buffer_create(44 + _bytes, buffer_fixed, 1);
    buffer_write(_w, buffer_text, "RIFF"); buffer_write(_w, buffer_u32, 36 + _bytes); buffer_write(_w, buffer_text, "WAVEfmt ");
    buffer_write(_w, buffer_u32, 16); buffer_write(_w, buffer_u16, 1); buffer_write(_w, buffer_u16, 2); buffer_write(_w, buffer_u32, _rate);
    buffer_write(_w, buffer_u32, _rate * 4); buffer_write(_w, buffer_u16, 4); buffer_write(_w, buffer_u16, 16); buffer_write(_w, buffer_text, "data"); buffer_write(_w, buffer_u32, _bytes);
    for (var _i = 0; _i < _bytes; _i += 2) buffer_poke(_w, 44 + _i, buffer_s16, buffer_peek(_b, _offset + _i, buffer_s16));
    buffer_save(_w, _file);
    buffer_delete(_w);
}

/// Makes the clips of a list such as "grand+tempo-q"
function FsClips(_list) constructor
{
    names = string_split(_list, "+");
    table = fs_clips();
    clip = undefined;
    name = "";
    quick = false;
    out = -1;
    frame = 0;
    concert = undefined;
    band = undefined;
    canvas = -1;

    static __speed = function(_t) { return clip[$ "speed"] == undefined ? 1 : fs_track_value(clip.speed, floor(_t * 10) / 10); };

    /// The sound of the clip: the song with the clip's changes in one more track, rendered by FluidSynth
    static __sound = function()
    {
        var _file, _events = [], _song, _before, _div, _tick0, _p = clip, _b, _i, _t, _from;
        if (_p[$ "band"] != undefined)
        {
            _file = "fs_demo_band.mid";
            _song = band.song;
            _before = fs_seconds_at(_song, _p.at);
            if (_p[$ "joins"] != undefined)
            {
                var _volumes = [124, 104, 84, 127, 90];
                for (_i = 0; _i < 5; _i++) array_push(_events, [_song.division * (_p.at - 6), 0xB0 + FsBand.channels[_i], 7, 0]);
                for (_i = 0; _i < 5; _i++) array_push(_events, [_song.division * fs_beat_at(_song, _before + _p.joins[_i][1]), 0xB0 + FsBand.channels[_p.joins[_i][0]], 7, _volumes[_p.joins[_i][0]]]);
            }
        }
        else
        {
            var _pieces = fs_pieces();
            _file = _pieces[_p.piece].file;
            _song = concert.song;
            _before = _p.at;
            _div = _song.division;
            if (_p[$ "speed"] != undefined)
            {
                // one tempo for each tenth of a second of the clip, as in the picture
                _t = _p.at;
                for (_i = 0; _i < _p.long * 10; _i++) { var _k = __speed(_i / 10); array_push(_events, fs_midi_tempo(_t * 2 * _div, 120 * _k)); _t += _k / 10; }
            }
            if (_p[$ "sounds"] != undefined) array_push(_events, [1, 0xB0, 7, 84], [1, 0xB1, 7, 78]);
            if (_p[$ "sounds"] != undefined) for (_i = 0; _i < array_length(_p.sounds); _i++)
            {
                var _q = _p.sounds[_i], _at = floor((_p.at + _q[0]) * 2 * _div);
                array_push(_events, [_at, 0xC0, _q[1]], [_at, 0xC1, _q[2]]);
                // each instrument as loud as the others
                static _loud = { p13: 127, p45: 118, p73: 82, p46: 104, p19: 70, p8: 127, p48: 84 };
                array_push(_events, [_at, 0xB0, 7, _loud[$ "p" + string(_q[1])]], [_at, 0xB1, 7, _loud[$ "p" + string(_q[2])] * (_q[1] == _q[2] ? 0.85 : 0.8)]);
            }
            if (_p[$ "space"] != undefined)
            {
                array_push(_events, [1, 0xB0, 91, 0], [1, 0xB1, 91, 0]);
                for (_i = 0; _i < _p.long * 10; _i++) { var _k = round(127 * fs_track_value(_p.space, _i / 10)); array_push(_events, [(_p.at + _i / 10) * 2 * _div, 0xB0, 91, _k], [(_p.at + _i / 10) * 2 * _div, 0xB1, 91, _k]); }
                fluidsynth_reverb_set(0.92, 0.12, 1, 1);
            }
            if (_p[$ "stop"] != undefined)
            {
                // the piano falls silent in 40 ms: what the hall already has goes on
                for (_i = 1; _i <= 4; _i++)
                {
                    var _tick = (_p.at + _p.stop + (_i - 4) / 100) * 2 * _div, _to = 0;
                    while (_to < array_length(_events) && _events[_to][0] <= _tick) _to++;           // in the order of their ticks
                    array_insert(_events, _to, [_tick, 0xB0, 7, 100 - _i * 25], [_tick, 0xB1, 7, 100 - _i * 25]);
                }
            }
        }
        _b = fs_midi_add(_file, _events);
        var _path = game_save_id + "fluidsynth_show/" + name + ".mid";
        buffer_save(_b, _path);
        buffer_delete(_b);
        var _o = new FluidSynthRenderOptions(), _rate = 44100, _bytes = ceil((_before + _p.long + 0.5) * _rate) * 4, _wave = buffer_create(_bytes, buffer_fixed, 1);
        buffer_fill(_wave, 0, buffer_u8, 0, _bytes);           // so that its size counts as used
        _o.sample_rate = _rate;
        _o.gain = _p[$ "gain"] ?? (_p[$ "band"] != undefined ? 0.55 : 0.9);
        _o.reverb = true;
        var _r = fluidsynth_render_midi_to_buffer(_path, _wave, 0, FluidSynthSampleFormat.S16, _o);
        show_debug_message("film sound " + name + ": " + json_stringify(_r));
        _from = round(_before * _rate) * 4;
        if (_p[$ "other_font"] != undefined)
        {
            // the first seconds with the small SoundFont only: the orchestra is taken away for them
            fluidsynth_soundfont_unload(global.fs_orchestra, true);
            var _old = buffer_create(_bytes, buffer_fixed, 1);
            buffer_fill(_old, 0, buffer_u8, 0, _bytes);
            var _n = round(_p.other_font * _rate) * 4;
            _o.gain = 0.2;
            _r = fluidsynth_render_midi_to_buffer(_path, _old, 0, FluidSynthSampleFormat.S16, _o);
            show_debug_message("film sound " + name + ", the other SoundFont: " + json_stringify(_r));
            for (_i = 0; _i < _n; _i += 2) buffer_poke(_wave, _from + _i, buffer_s16, buffer_peek(_old, _from + _i, buffer_s16));
            buffer_delete(_old);
            global.fs_orchestra = fluidsynth_soundfont_load(fs_demo_datafile_path("fs_demo_orchestra.sf3"), true);
        }
        if (_p[$ "space"] != undefined) fluidsynth_reverb_set(0.2, 0, 0.5, 0.9);
        // no click at the start, and a soft end
        var _n = _p.long * _rate, _in = _p.at > 0 ? 900 : 1, _end = 0.5 * _rate;
        for (_i = 0; _i < _in; _i++) for (var _c = 0; _c < 2; _c++) buffer_poke(_wave, _from + _i * 4 + _c * 2, buffer_s16, buffer_peek(_wave, _from + _i * 4 + _c * 2, buffer_s16) * _i / _in);
        for (_i = 0; _i < _end; _i++) for (var _c = 0; _c < 2; _c++) { _t = _from + (_n - 1 - _i) * 4 + _c * 2; buffer_poke(_wave, _t, buffer_s16, buffer_peek(_wave, _t, buffer_s16) * _i / _end); }
        fs_save_wav(_wave, _from, _n * 4, _rate, "fluidsynth_show/" + name + ".wav");
        buffer_delete(_wave);
    };
    static __open = function()
    {
        frame = 0;
        if (concert != undefined) { concert.free(); concert = undefined; }
        if (band != undefined) { band.free(); band = undefined; }
        if (clip[$ "band"] != undefined)
        {
            var _b = buffer_load("fs_demo_band.mid");
            band = new FsBand(fs_midi_read(_b));
            buffer_delete(_b);
            before = fs_seconds_at(band.song, clip.at);
            if (clip[$ "joins"] != undefined) for (var _i = 0; _i < 5; _i++) band.quiet[_i] = true;
            band.step(fs_beat_at(band.song, before - 3), 0.01);
            for (var _i = -179; _i < 0; _i++) { __joins(0); band.step(fs_beat_at(band.song, before + _i / 60), 1 / 60); }
        }
        else
        {
            var _pieces = fs_pieces();
            concert = fs_concert_open(_pieces[clip.piece]);
            if (clip[$ "sounds"] != undefined) for (var _i = 0; _i < array_length(clip.sounds); _i++) { var _q = clip.sounds[_i]; concert.change_look(clip.at + _q[0], _q[3], _q[4], _q[5]); }
            if (clip[$ "stop"] != undefined)
            {
                var _end = clip.at + clip.stop - 0.03, _n = 0;
                while (_n < array_length(concert.notes) && concert.notes[_n].at < _end) { concert.notes[_n].to = min(concert.notes[_n].to, _end); _n++; }
                array_resize(concert.notes, _n);
                concert.__make_bars();
            }
            now = clip.at;
            for (var _i = -60; _i < 0; _i++) concert.step(now + _i / 60, 1 / 60);
        }
        if (!quick || clip[$ "sounded"] == undefined) __sound();
    };
    static __joins = function(_t) { if (clip[$ "joins"] != undefined) for (var _i = 0; _i < 5; _i++) band.quiet[clip.joins[_i][0]] = _t < clip.joins[_i][1] - 0.35; };

    /// One step of 1/60 s; the picture shows the moment it begins with
    static __step = function()
    {
        var _t = frame / 60, _c = fs_track(clip.eye, _t), _k;
        if (band != undefined)
        {
            __joins(_t);
            band.step(fs_beat_at(band.song, before + _t), 1 / 60);
            band.eye = [_c[0], _c[1], _c[2], _c[6]];
            band.at = [_c[3], _c[4], _c[5]];
        }
        else
        {
            if (clip[$ "space"] != undefined) concert.space = fs_track_value(clip.space, _t);
            concert.step(now, 1 / 60);
            for (_k = 0; _k < 6; _k++) now += __speed(_t + _k / 360) / 360;
            concert.eye = [_c[0], _c[1], _c[2]];
            concert.at = [_c[3], _c[4], _c[5]];
            concert.fov = _c[6];
        }
        frame++;
    };
    /// Draw GUI, every step. Returns false when all are done
    static draw = function()
    {
        if (name == "")
        {
            if (array_length(names) == 0) return false;
            name = array_shift(names);
            quick = string_ends_with(name, "-q");
            name = string_replace(name, "-q", "");
            clip = table[$ name];
            directory_create("fluidsynth_show");
            __open();
        }
        repeat (quick ? 30 : 1) __step();
        if (!surface_exists(out)) out = surface_create(1920, 1080);
        surface_set_target(out);
        draw_clear(c_black);
        if (band != undefined)
        {
            if (clip[$ "other_font"] != undefined && frame / 60 < clip.other_font)
            {
                // the old little sounds: a picture of few and big points
                var _s = band.draw_canvas(160);
                gpu_set_tex_filter(false);
                gpu_set_blendenable(false);
                draw_surface_stretched(_s, 0, 0, 1920, 1080);
                gpu_set_blendenable(true);
            }
            else band.draw(0, 0, 1920, 1080, 1920);
        }
        else concert.draw(0, 0, 1920, 1080, 3840);
        surface_reset_target();
        var _file = "fluidsynth_show/" + name + "_" + string_replace_all(string_format(frame, 4, 0), " ", "0");
        if (quick) surface_save(out, _file + ".png");
        else
        {
            var _raw = buffer_create(1920 * 1080 * 4, buffer_fixed, 1);
            buffer_get_surface(_raw, out, 0);
            buffer_save(_raw, _file + ".raw");
            buffer_delete(_raw);
        }
        draw_surface_stretched(out, 0, 0, display_get_gui_width(), display_get_gui_height());
        if (frame >= clip.long * 60) name = "";
        return true;
    };
}
