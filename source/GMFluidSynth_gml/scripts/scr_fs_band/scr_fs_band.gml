// The page "The band": five tin robots play a MIDI file. FluidSynth makes the sound; this script reads the same file, so every robot knows
// its next note and lifts its hand in time. The picture is the shader shd_fs_band. Times are in beats, so everything speeds up with the music.

enum FsRobot { Strings, Organ, Bass, Xylophone, Drums, Count }

/// Reads the notes and the tempo changes of a standard MIDI file (what this page needs of it).
/// Returns { division, beats, tempos: [[beat, bpm]], notes: [an array for each channel of { at, to, key, strong }] }, times in beats
function fs_midi_read(_b)
{
    static __u32 = function(_b) { var _v = 0; repeat (4) _v = _v * 256 + buffer_read(_b, buffer_u8); return _v; };
    static __u16 = function(_b) { var _v = buffer_read(_b, buffer_u8); return _v * 256 + buffer_read(_b, buffer_u8); };
    static __long = function(_b)            // a number of up to 4 bytes with 7 bits each
    {
        var _v = 0;
        repeat (4) { var _c = buffer_read(_b, buffer_u8); _v = _v * 128 + (_c & 127); if (_c < 128) break; }
        return _v;
    };
    var _song = { division: 480, beats: 0, tempos: [], notes: array_create_ext(16, function() { return []; }) };
    var _size = buffer_get_size(_b);
    buffer_seek(_b, buffer_seek_start, 0);
    if (_size < 14 || __u32(_b) != 0x4D546864) return _song;       // "MThd"
    __u32(_b);
    __u16(_b);
    var _tracks = __u16(_b);
    _song.division = __u16(_b);
    repeat (_tracks)
    {
        if (buffer_tell(_b) + 8 > _size) break;
        __u32(_b);
        var _length = __u32(_b), _end = min(_size, buffer_tell(_b) + _length), _tick = 0, _status = 0;
        var _open = array_create(16 * 128, undefined);
        while (buffer_tell(_b) < _end)
        {
            _tick += __long(_b);
            var _c = buffer_read(_b, buffer_u8), _beat = _tick / _song.division;
            if (_c >= 128) _status = _c; else buffer_seek(_b, buffer_seek_relative, -1);    // else: the same kind of event again
            var _kind = _status & 0xF0, _ch = _status & 15;
            if (_status == 0xFF)
            {
                var _what = buffer_read(_b, buffer_u8), _n = __long(_b), _next = buffer_tell(_b) + _n;
                if (_what == 0x51)
                {
                    var _us = buffer_read(_b, buffer_u8) * 65536;
                    _us += __u16(_b);
                    array_push(_song.tempos, [_beat, 60000000 / _us]);
                }
                buffer_seek(_b, buffer_seek_start, _next);
            }
            else if (_status == 0xF0 || _status == 0xF7) { var _n = __long(_b); buffer_seek(_b, buffer_seek_relative, _n); }
            else
            {
                var _one = buffer_read(_b, buffer_u8), _two = (_kind == 0xC0 || _kind == 0xD0) ? 0 : buffer_read(_b, buffer_u8);
                var _slot = _ch * 128 + _one;
                if (_kind == 0x90 || _kind == 0x80)
                {
                    if (!is_undefined(_open[_slot])) { _open[_slot].to = _beat; _open[_slot] = undefined; }
                    if (_kind == 0x90 && _two > 0)
                    {
                        var _note = { at: _beat, to: _beat + 0.25, key: _one, strong: _two / 127 };
                        _open[_slot] = _note;
                        array_push(_song.notes[_ch], _note);
                    }
                }
            }
            _song.beats = max(_song.beats, _beat);
        }
        buffer_seek(_b, buffer_seek_start, _end);
    }
    return _song;
}

/// The widest of `_sizes` (small to large) that the graphics card draws in time: measured once, at the start. _draw(width) draws the scene on a
/// surface that wide and returns the surface; reading a point of it makes the graphics card finish
function fs_best_width(_sizes, _draw)
{
    surface_getpixel(_draw(320), 2, 2);             // the first picture also makes the shader ready
    var _t0 = get_timer(), _s = -1;
    repeat (4) _s = _draw(480);
    surface_getpixel(_s, 2, 2);
    var _ms = (get_timer() - _t0) / 4000, _best = _sizes[0];
    for (var _i = 1; _i < array_length(_sizes); _i++) if (_ms * sqr(_sizes[_i] / 480) < 28) _best = _sizes[_i];
    return _best;
}

/// The band on its stage. Give it the song of fs_midi_read. Every step: step(beat, seconds since the last step), then draw(...) in Draw GUI
function FsBand(_song) constructor
{
    song = _song;
    static channels = [0, 1, 2, 3, 9];
    static places = [[-1.95, 0, 0.75], [4.35, 0, -0.55], [-4.25, 0, -0.35], [1.95, 0, 0.75], [0, 0.75, -1.75]];     // the same as in the shader
    static colours = [make_colour_rgb(90, 220, 255), make_colour_rgb(190, 130, 255), make_colour_rgb(255, 130, 95), make_colour_rgb(255, 205, 80), make_colour_rgb(130, 255, 120)];
    beat = 0;
    clock = 0;
    canvas = -1;
    light = 0.15;
    spots = array_create(FsRobot.Count, 0);
    quiet = array_create(FsRobot.Count, false);     // robots the player has silenced
    next = array_create(FsRobot.Count, 0);          // the first note of each robot that hasn't begun
    left = array_create(FsRobot.Count * 4, 0);
    right = array_create(FsRobot.Count * 4, 0);
    pipes = array_create(16, 0);
    crash = 0;
    kick = 0;
    bar = 0;
    bar_light = 0;
    bits = [];                                      // notes in the air, and paper at the end
    eye = [0, 2.05, 8.3, 2.2];
    at = [0, 1.62, 0];

    // ---- what each hand does: { at, x, y, z }, worked out once
    hands = array_create_ext(FsRobot.Count * 2, function() { return []; });
    static __xylo_x = function(_key) { return clamp(round((_key - 62) / 2.35), 0, 14); };
    static __plan = function()
    {
        // the xylophone: one hand after the other; two notes at once take both
        var _n = song.notes[3], _hand = 0, _last = -1, _same = 0;
        for (var _i = 0; _i < array_length(_n); _i++)
        {
            _same = abs(_n[_i].at - _last) < 0.01 ? _same + 1 : 0;
            _last = _n[_i].at;
            if (_same > 1) continue;
            _hand = !_hand;
            array_push(hands[FsRobot.Xylophone * 2 + _hand], { at: _n[_i].at, x: (__xylo_x(_n[_i].key) - 7) * 0.152, y: 1.12, z: 0.32 });
        }
        // the drums: the snare is left, the hi-hat right; the cymbal takes the left hand, then the snare goes to the right one
        _n = song.notes[9];
        for (var _i = 0; _i < array_length(_n); _i++)
        {
            var _k = _n[_i].key, _big = false;
            if (_k == 36) continue;
            if (_k == 38) for (var _j = max(0, _i - 4); _j < min(array_length(_n), _i + 5); _j++) if (_n[_j].key == 49 && abs(_n[_j].at - _n[_i].at) < 0.01) _big = true;
            var _to = _k == 49 ? { at: _n[_i].at, x: -0.92, y: 1.70, z: -0.02 } : (_k == 38 ? { at: _n[_i].at, x: _big ? -0.42 : -0.62, y: 1.06, z: 0.14 } : { at: _n[_i].at, x: 0.66, y: 1.13, z: 0.10 });
            array_push(hands[FsRobot.Drums * 2 + ((_k == 42 || _big) ? 1 : 0)], _to);
        }
        // the organ: low keys left, high ones right
        _n = song.notes[1];
        for (var _i = 0; _i < array_length(_n); _i++)
        {
            var _side = _n[_i].key >= 60 ? 1 : 0;
            array_push(hands[FsRobot.Organ * 2 + _side], { at: _n[_i].at, x: clamp((_n[_i].key - 59) / 12 * 0.55, -0.65, 0.65), y: 1.05, z: 0.55 });
        }
        for (var _i = 0; _i < array_length(hands); _i++) array_sort(hands[_i], function(_a, _b) { return sign(_a.at - _b.at); });
        hand_next = array_create(array_length(hands), 0);
        for (var _i = 0; _i < FsRobot.Count; _i++) array_sort(song.notes[channels[_i]], function(_a, _b) { return sign(_a.at - _b.at); });
    };
    __plan();

    /// Where a hand is: it leaves the last note, rises, and comes down exactly on the next one. [x, y, z]
    static __hand = function(_which, _rest, _lift)
    {
        var _h = hands[_which], _n = array_length(_h), _i = hand_next[_which];
        while (_i < _n && _h[_i].at <= beat) _i++;
        hand_next[_which] = _i;
        var _a = _i > 0 ? _h[_i - 1] : undefined, _b = _i < _n ? _h[_i] : undefined;
        var _since = is_undefined(_a) ? 100 : beat - _a.at, _left = is_undefined(_b) ? 100 : _b.at - beat;
        // far from any note: rest
        var _down = clamp(1 - (_left - 0.9) / 0.8, 0, 1), _stay = clamp(1 - (_since - 0.6) / 0.8, 0, 1);
        var _t = is_undefined(_a) || is_undefined(_b) ? 1 : _since / max(0.001, _since + _left);
        _t = _t * _t * (3 - 2 * _t);
        var _from = is_undefined(_a) ? _rest : [_a.x, _a.y, _a.z], _to = is_undefined(_b) ? _rest : [_b.x, _b.y, _b.z];
        if (is_undefined(_a)) _t = _down; else if (is_undefined(_b)) _t = 1 - _stay;
        var _p = [lerp(_from[0], _to[0], _t), lerp(_from[1], _to[1], _t), lerp(_from[2], _to[2], _t)];
        var _gap = min(_since + _left, 1.2);
        if (_since + _left > 2.4)                    // a long pause: back to the resting place in between
        {
            var _r = clamp(min(_since - 0.6, _left - 0.9) / 0.6, 0, 1);
            for (var _k = 0; _k < 3; _k++) _p[_k] = lerp(_p[_k], _rest[_k], _r);
        }
        // up quickly after the blow, down quickly before the next: a hammer hangs at the top
        var _up = min(_since, _left) / max(0.05, min(_gap, 1) * 0.5);
        _p[1] += _lift * min(1, _gap * 1.5) * (1 - sqr(1 - clamp(_up, 0, 1)));
        return _p;
    };
    static __set = function(_a, _i, _p, _w)
    {
        _a[@ _i * 4] = _p[0];
        _a[@ _i * 4 + 1] = _p[1];
        _a[@ _i * 4 + 2] = _p[2];
        _a[@ _i * 4 + 3] = _w;
    };
    /// The last and the next note of a robot
    static __near = function(_who)
    {
        var _n = song.notes[channels[_who]], _i = next[_who];
        return [_i > 0 ? _n[_i - 1] : undefined, _i < array_length(_n) ? _n[_i] : undefined];
    };

    static step = function(_beat, _dt)
    {
        if (_beat < beat - 0.01)                    // the song began again, or somebody jumped back
        {
            for (var _i = 0; _i < array_length(hand_next); _i++) hand_next[_i] = 0;
            for (var _i = 0; _i < FsRobot.Count; _i++) next[_i] = 0;
        }
        beat = _beat;
        clock += _dt;
        crash *= exp(-_dt * 1.6);
        kick *= exp(-_dt * 14);
        bar_light *= exp(-_dt * 7);
        for (var _i = 0; _i < 15; _i++) pipes[_i] *= exp(-_dt * 6);

        for (var _who = 0; _who < FsRobot.Count; _who++)
        {
            var _notes = song.notes[channels[_who]], _n = array_length(_notes);
            var _first = _n > 0 ? _notes[0].at : 1000;
            // notes that begin now
            while (next[_who] < _n && _notes[next[_who]].at <= beat)
            {
                var _note = _notes[next[_who]];
                next[_who]++;
                if (beat - _note.at > 0.5 || quiet[_who]) continue;
                __begins(_who, _note);
            }
            var _near = __near(_who), _a = _near[0], _b = _near[1];
            var _since = is_undefined(_a) ? 100 : beat - _a.at, _held = !is_undefined(_a) && beat < _a.to, _left = is_undefined(_b) ? 100 : _b.at - beat;
            var _on = quiet[_who] ? 0 : 1;
            var _busy = clamp(2.5 - min(_since, _left), 0, 1) * _on;
            var _glow = _on * max(exp(-_since * 3), _held ? 0.55 : 0);
            var _dip = _busy * abs(sin(beat * pi)) * 0.6;
            // the light finds each robot a moment before its first note
            var _want = quiet[_who] ? 0.10 : (beat > _first - 1.2 ? 1 : 0);
            spots[_who] += (_want - spots[_who]) * (1 - exp(-_dt * 5));
            var _l, _r;
            switch (_who)
            {
                case FsRobot.Strings:
                {
                    // the bow changes its direction with every note
                    var _way = (next[_who] & 1) ? 1 : -1, _t = is_undefined(_a) || is_undefined(_b) ? 0.5 : _since / max(0.05, _b.at - _a.at);
                    var _slide = 0.52 + 0.30 * _way * cos(clamp(_t, 0, 1) * pi) * _busy;
                    _l = [-0.93, 1.40 + 0.02 * _busy * sin(clock * 34), 0.74];
                    _r = [-0.40 + 0.80 * _slide, 1.42 + 0.27 * _slide, 0.42 + 0.53 * _slide];
                    if (_busy < 0.5 && !_held) { var _k = 1 - _busy * 2; _r = [lerp(_r[0], 0.55, _k), lerp(_r[1], 0.95, _k), lerp(_r[2], 0.35, _k)]; }
                    break;
                }
                case FsRobot.Bass:
                {
                    var _key = is_undefined(_b) ? 47 : (is_undefined(_a) ? _b.key : lerp(_a.key, _b.key, clamp(1 - _left / 0.2, 0, 1)));
                    var _y = lerp(1.88, 1.30, clamp((_key - 35) / 26, 0, 1)), _pull = _busy * exp(-_since * 6);
                    _l = [-0.46 + 0.07 * (_y - 0.4) - 0.02, _y, 0.62 - 0.1 * (_y - 1.2)];
                    _r = [-0.36 + 0.14 * _pull, 1.02 + 0.03 * _pull, 0.64 + 0.08 * _pull];
                    break;
                }
                case FsRobot.Xylophone: _l = __hand(6, [-0.45, 1.25, 0.30], 0.20); _r = __hand(7, [0.45, 1.25, 0.30], 0.20); break;
                case FsRobot.Drums: _l = __hand(8, [-0.50, 1.20, 0.12], 0.24); _r = __hand(9, [0.52, 1.24, 0.12], 0.16); break;
                case FsRobot.Organ: _l = __hand(2, [-0.35, 1.12, 0.52], 0.07); _r = __hand(3, [0.35, 1.12, 0.52], 0.07); break;
            }
            if (quiet[_who])                        // a silent robot lets its arms hang
            {
                _l = [-0.62, 0.72, 0.12];
                _r = [0.62, 0.72, 0.12];
                if (_who == FsRobot.Bass || _who == FsRobot.Strings) _l = _who == FsRobot.Bass ? [-0.38, 1.6, 0.6] : [-0.93, 1.40, 0.74];
            }
            __set(left, _who, _l, _glow);
            __set(right, _who, _r, _dip);
        }
        // the hall gets brighter as more of them play
        var _all = 0;
        for (var _i = 0; _i < FsRobot.Count; _i++) _all += spots[_i];
        var _loud = beat > 64 ? 0.95 : lerp(0.12, 0.62, clamp((_all - 1) / 4, 0, 1));
        light += (_loud - light) * (1 - exp(-_dt * 2));
        for (var _i = array_length(bits) - 1; _i >= 0; _i--)
        {
            var _p = bits[_i];
            _p.age += _dt;
            _p.x += _p.vx * _dt;
            _p.y += _p.vy * _dt;
            _p.z += _p.vz * _dt;
            if (_p.paper) { _p.vy = lerp(_p.vy, -0.75, 1 - exp(-_dt * 2)); _p.vx *= exp(-_dt); }
            if (_p.age > _p.life || _p.y < 0) array_delete(bits, _i, 1);
        }
    };
    static __rand = function(_n) { return frac(sin(_n * 127.1 + 3.7) * 43758.5453); };      // always the same, so a film can be made twice
    made = 0;
    static __begins = function(_who, _note)
    {
        var _p = places[_who], _x = _p[0], _y = 2.0, _z = _p[2] + 0.4;
        made++;
        switch (_who)
        {
            case FsRobot.Drums:
                if (_note.key == 36) { kick = 1; return; }
                if (_note.key == 49) crash = 1;
                return;
            case FsRobot.Organ:
            {
                var _n = clamp(round((_note.key - 47) / 24 * 14), 0, 14);
                pipes[_n] = 1;
                _x = (_n - 7) * 0.6;
                var _m = abs(_n - 7);
                _y = 1.2 + 2 * (2.35 - 0.10 * _m + 0.35 * cos(_m * 0.9));
                _z = -3.4;
                break;
            }
            case FsRobot.Xylophone:
                bar = __xylo_x(_note.key);
                bar_light = 1;
                _x += (bar - 7) * 0.152;
                _y = 1.2;
                _z = _p[2] + 0.6;
                break;
            case FsRobot.Bass: _x -= 0.45; _y = 1.9; break;
            case FsRobot.Strings: _x -= 0.5; _y = 1.75; break;
        }
        if (array_length(bits) < 90) array_push(bits, { x: _x, y: _y, z: _z, vx: (__rand(made) - 0.5) * 0.5, vy: 0.9 + 0.5 * __rand(made + 0.3), vz: 0.15, age: 0, life: 1.7, col: colours[_who], two: made mod 3 == 0, paper: false, big: 1 });
    };
    /// Paper from above, for the end
    static celebrate = function()
    {
        for (var _i = 0; _i < 220; _i++)
        {
            array_push(bits, { x: (__rand(_i) - 0.5) * 10, y: 4.6 + 2.4 * __rand(_i + 0.2), z: -1.5 + 3.8 * __rand(_i + 0.4), vx: (__rand(_i + 0.6) - 0.5) * 2, vy: -1.6, vz: 0,
                age: __rand(_i + 0.8), life: 9, col: make_colour_hsv(floor(__rand(_i + 0.9) * 8) * 32, 190, 255), two: false, paper: true, big: 1 });
        }
    };

    // ---- the picture

    static draw_canvas = function(_pixels)
    {
        if (surface_exists(canvas) && surface_get_width(canvas) != _pixels) surface_free(canvas);
        if (!surface_exists(canvas)) canvas = surface_create(_pixels, round(_pixels * 9 / 16));
        var _set = function(_name, _a, _b, _c, _d) { shader_set_uniform_f(shader_get_uniform(shd_fs_band, _name), _a, _b, _c, _d); };
        surface_set_target(canvas);
        shader_set(shd_fs_band);
        _set("u_view", 16 / 9, clock, light, crash);
        _set("u_eye", eye[0], eye[1], eye[2], eye[3]);
        _set("u_at", at[0], at[1], at[2], 0);
        _set("u_spot", spots[0], spots[1], spots[2], spots[3]);
        _set("u_spot2", spots[4], bar, bar_light, kick);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_band, "u_left"), left);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_band, "u_right"), right);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_band, "u_pipes"), pipes);
        gpu_set_blendenable(false);
        draw_primitive_begin_texture(pr_trianglestrip, -1);
        draw_vertex_texture(0, 0, 0, 0);
        draw_vertex_texture(_pixels, 0, 1, 0);
        draw_vertex_texture(0, surface_get_height(canvas), 0, 1);
        draw_vertex_texture(_pixels, surface_get_height(canvas), 1, 1);
        draw_primitive_end();
        gpu_set_blendenable(true);
        shader_reset();
        surface_reset_target();
        return canvas;
    };
    /// Where a spot of the stage is on the screen: [x, y, pixels per metre]; behind the camera: undefined
    static on_screen = function(_px, _py, _pz, _w, _h)
    {
        var _wx = at[0] - eye[0], _wy = at[1] - eye[1], _wz = at[2] - eye[2], _l = sqrt(_wx * _wx + _wy * _wy + _wz * _wz);
        _wx /= _l; _wy /= _l; _wz /= _l;
        var _f = sqrt(_wx * _wx + _wz * _wz), _ux = -_wz / _f, _uz = _wx / _f;              // to the right
        var _vx = -_uz * _wy, _vy = _uz * _wx - _ux * _wz, _vz = _ux * _wy;                 // up
        var _dx = _px - eye[0], _dy = _py - eye[1], _dz = _pz - eye[2], _far = _dx * _wx + _dy * _wy + _dz * _wz;
        if (_far < 0.3) return undefined;
        var _k = eye[3] / _far * _h / 2;
        return [_w / 2 + (_dx * _ux + _dz * _uz) * _k, _h / 2 - (_dx * _vx + _dy * _vy + _dz * _vz) * _k, _k];
    };
    static draw = function(_x, _y, _w, _h, _pixels)
    {
        draw_canvas(_pixels);
        gpu_set_tex_filter(true);
        draw_surface_stretched(canvas, _x, _y, _w, _h);
        gpu_set_tex_filter(false);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _p = bits[_i], _s = on_screen(_p.x, _p.y, _p.z, _w, _h);
            if (is_undefined(_s) || _s[0] < -40 || _s[0] > _w + 40) continue;
            var _k = _s[2] * 0.09, _sx = _x + _s[0], _sy = _y + _s[1];
            draw_set_colour(_p.col);
            if (_p.paper)
            {
                var _a = _p.age * 5 + _i, _c = cos(_a) * _k * 0.55, _d = sin(_a) * _k * 0.55 * cos(_p.age * 7 + _i);
                draw_set_alpha(clamp(_p.y * 2, 0, 1));
                draw_line_width(_sx - _c, _sy - _d, _sx + _c, _sy + _d, _k * 0.55);
                continue;
            }
            // a note: a head, a stem, and a flag or a second head
            var _al = clamp(_p.age * 8, 0, 1) * (1 - _p.age / _p.life);
            gpu_set_blendmode(bm_add);
            draw_circle_colour(_sx, _sy, _k * 3, merge_colour(c_black, _p.col, _al * 0.35), c_black, false);
            gpu_set_blendmode(bm_normal);
            draw_set_alpha(_al);
            draw_ellipse(_sx - _k * 0.75, _sy - _k * 0.5, _sx + _k * 0.75, _sy + _k * 0.5, false);
            draw_line_width(_sx + _k * 0.62, _sy, _sx + _k * 0.62, _sy - _k * 2.7, max(1, _k * 0.22));
            if (_p.two)
            {
                draw_ellipse(_sx + _k * 1.35, _sy - _k * 0.8, _sx + _k * 2.85, _sy + _k * 0.2, false);
                draw_line_width(_sx + _k * 2.72, _sy - _k * 0.3, _sx + _k * 2.72, _sy - _k * 3.0, max(1, _k * 0.22));
                draw_line_width(_sx + _k * 0.55, _sy - _k * 2.6, _sx + _k * 2.8, _sy - _k * 2.9, max(1, _k * 0.5));
            }
            else draw_line_width(_sx + _k * 0.6, _sy - _k * 2.7, _sx + _k * 1.5, _sy - _k * 1.6, max(1, _k * 0.3));
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };
    static free = function() { if (surface_exists(canvas)) surface_free(canvas); };
}

/// Text with a soft shadow, in the page's font
function fs_big_text(_x, _y, _text, _col, _align, _scale)
{
    draw_set_halign(_align);
    draw_set_valign(fa_top);
    gpu_set_tex_filter(true);
    var _a = draw_get_alpha();
    draw_set_colour(c_black);
    draw_set_alpha(_a * 0.6);
    draw_text_transformed(_x + 2, _y + 2, _text, _scale, _scale, 0);
    draw_set_alpha(_a);
    draw_set_colour(_col);
    draw_text_transformed(_x, _y, _text, _scale, _scale, 0);
    gpu_set_tex_filter(false);
    draw_set_halign(fa_left);
}

// ---- the film: GMFS_SHOW=1 plays the song once and writes 30 pictures a second, and the song as a WAV file, to the folder show

function FsBandFilm(_band) constructor
{
    band = _band;
    picture = 0;
    text = "";
    more = "";
    said = 0;
    over = false;
    party = false;
    // beat, eye x y z near, at x y z
    static shots = [
        [-2, 0, 2.2, 9.2, 2.2, 0, 1.75, 0], [0, -2.6, 1.9, 6.4, 2.2, -3.2, 1.35, 0], [8, -3.1, 1.55, 3.9, 2.0, -4.15, 1.25, 0], [15, -3.9, 1.5, 3.7, 2.0, -4.2, 1.25, 0],
        [17, 1.2, 1.7, 5.0, 2.1, 1.6, 1.15, 0], [30, 3.2, 1.9, 4.6, 2.1, 1.9, 1.1, 0.2],
        [33, 0, 2.0, 8.0, 2.2, 0, 1.6, 0], [44, -2.7, 1.8, 5.0, 2.1, -1.7, 1.35, 0.2], [52, -0.8, 2.0, 4.8, 2.1, -0.1, 1.55, -1], [60, 2.8, 2.2, 5.6, 2.1, 3.0, 1.6, -1],
        [66, 0, 2.1, 8.4, 2.2, 0, 1.75, 0], [78, -1.5, 1.6, 6.6, 2.2, -0.4, 1.7, 0], [90, 1.8, 1.9, 6.4, 2.2, 0.4, 1.7, 0], [98, 0, 2.05, 8.0, 2.2, 0, 1.7, 0], [130, 0, 2.15, 8.7, 2.2, 0, 1.75, 0]];
    static words = [
        [-2, "Five robots, one MIDI file", "The file is 9 KB. Each robot plays its own channel"],
        [16, "Every note is played live", "The instruments come from one small SoundFont"],
        [32, "They read ahead", "The game knows the next note, so every hand arrives in time"],
        [64, "Faster and faster", "The tempo is only a number"],
        [96, "", ""]];

    /// The seconds at which a beat comes, and back, from the song's tempo changes
    static beat_at = function(_seconds)
    {
        var _t = band.song.tempos, _s = 0;
        for (var _i = 0; _i < array_length(_t); _i++)
        {
            var _end = _i + 1 < array_length(_t) ? _t[_i + 1][0] : 100000, _long = (_end - _t[_i][0]) * 60 / _t[_i][1];
            if (_seconds < _s + _long) return _t[_i][0] + (_seconds - _s) * _t[_i][1] / 60;
            _s += _long;
        }
        return 0;
    };
    static bpm_at = function(_beat)
    {
        var _t = band.song.tempos, _b = 120;
        for (var _i = 0; _i < array_length(_t); _i++) if (_t[_i][0] <= _beat) _b = _t[_i][1];
        return _b;
    };
    /// One picture's worth of time. Returns false when the film is over
    static step = function()
    {
        var _s = picture / 30, _beat = beat_at(_s);
        if (_beat > 108 && !party) { party = true; band.celebrate(); }
        if (_beat > 125) return false;
        band.step(_beat, 1 / 30);
        while (said < array_length(words) && _beat >= words[said][0]) { text = words[said][1]; more = words[said][2]; said++; }
        var _i = 0;
        while (_i < array_length(shots) - 2 && _beat >= shots[_i + 1][0]) _i++;
        var _a = shots[_i], _b = shots[_i + 1], _t = clamp((_beat - _a[0]) / (_b[0] - _a[0]), 0, 1);
        _t = _t * _t * (3 - 2 * _t);
        for (var _k = 0; _k < 4; _k++) band.eye[_k] = lerp(_a[1 + _k], _b[1 + _k], _t);
        for (var _k = 0; _k < 3; _k++) band.at[_k] = lerp(_a[5 + _k], _b[5 + _k], _t);
        return true;
    };
    static keep = function()
    {
        screen_save("show/" + string_replace_all(string_format(picture, 4, 0), " ", "0") + ".png");
        picture++;
    };
}
