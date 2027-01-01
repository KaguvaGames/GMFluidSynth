// The page "Concert grand": a piano piece played by FluidSynth, and the same MIDI file as light that falls on the keys. One unit is the width of a
// white key: x goes from the lowest key (-26) to the highest (26), y from the player to the strings, z up. The keys' tops are at z = 0.

#macro FS_EDGE 2.7                  // the height where the notes go into the piano
#macro FS_FALL 8.5                  // how far they fall in a second

/// The piano pieces of the demo. mood: the colour of the hall; speed: how fast the notes fall
function fs_pieces()
{
    static _all = [
        { file: "fs_piano_revolution.mid", title: "Revolutionary Étude", by: "Frédéric Chopin", mood: [0.85, 0.16, 0.14], right_hand: [1.0, 0.62, 0.18], left_hand: [1.0, 0.16, 0.22], fall: 10.5 },
        { file: "fs_piano_turca.mid", title: "Turkish March", by: "Wolfgang Amadeus Mozart", mood: [0.12, 0.50, 0.62], right_hand: [0.35, 1.0, 0.72], left_hand: [0.20, 0.52, 1.0], fall: 9.0 },
        { file: "fs_piano_fantaisie.mid", title: "Fantaisie-Impromptu", by: "Frédéric Chopin", mood: [0.75, 0.22, 0.42], right_hand: [1.0, 0.50, 0.14], left_hand: [0.55, 0.22, 1.0], fall: 9.5 },
        { file: "fs_piano_clair.mid", title: "Clair de lune", by: "Claude Debussy", mood: [0.16, 0.36, 0.85], right_hand: [0.42, 0.80, 1.0], left_hand: [0.30, 0.34, 1.0], fall: 5.5 },
        { file: "fs_piano_maple.mid", title: "Maple Leaf Rag", by: "Scott Joplin", mood: [0.80, 0.42, 0.12], right_hand: [1.0, 0.68, 0.12], left_hand: [0.95, 0.20, 0.16], fall: 7.5 }
    ];
    return _all;
}

/// Where a key is: [x of its middle, 1 for a black one]
function fs_key_place(_key)
{
    static _in_octave = [0.5, 1, 1.5, 2, 2.5, 3.5, 4, 4.5, 5, 5.5, 6, 6.5];
    static _aside = [0, -0.10, 0, 0.10, 0, 0, -0.13, 0, 0, 0, 0.13, 0];         // black keys don't sit exactly in the middle
    var _n = _key mod 12, _octave = _key div 12;
    return [(_octave - 2) * 7 + _in_octave[_n] - 24 + _aside[_n], fs_is_black_key(_key) ? 1 : 0];
}

/// _song: from fs_midi_read; the right hand is its channel 0, the left one channel 1. _look: one of fs_pieces()
function FsConcert(_song, _look) constructor
{
    song = _song;
    look = _look;
    now = 0;                        // seconds in the piece
    clock = 0;
    canvas = -1;
    down = array_create(88, 0);     // how far down each key is; below 0: the left hand
    live = array_create(88, false); // keys that the player of the demo holds
    lamps = array_create(40, 0);
    loud = 0;
    bits = [];
    space = 0;                       // how large the hall sounds and looks: 0 a dry room, 1 a cathedral
    rings = [];                     // what the hall gives back: rings of light on the back wall
    eye = [0, -31, 21];
    at = [0, 6, 4.6];
    fov = 42;
    made = 0;
    // both hands in one list, in seconds
    notes = [];
    for (var _h = 0; _h < 2; _h++) for (var _i = 0, _n = array_length(song.notes[_h]); _i < _n; _i++)
    {
        var _q = song.notes[_h][_i], _p = fs_key_place(_q.key);
        array_push(notes, { at: _q.at / 2, to: _q.to / 2, key: _q.key, strong: _q.strong, hand: _h, x: _p[0] });      // 120 beats a minute
    }
    array_sort(notes, function(_a, _b) { return sign(_a.at - _b.at); });
    first = 0;                      // notes before this one are over
    begun = 0;                      // notes before this one have begun
    seconds = song.beats / 2;

    static __box = function(_vb, _x0, _x1, _y0, _y1, _z0, _z1, _col, _mirror, _key = -1, _black = 0, _in = 0)
    {
        // _in: the top is this much smaller on every side
        var _a = [[_x0, _y0, _z0], [_x1, _y0, _z0], [_x1, _y1, _z0], [_x0, _y1, _z0], [_x0 + _in, _y0 + _in * 2, _z1], [_x1 - _in, _y0 + _in * 2, _z1], [_x1 - _in, _y1, _z1], [_x0 + _in, _y1, _z1]];
        static _faces = [[4, 5, 6, 7, 0, 0, 1], [0, 1, 5, 4, 0, -1, 0], [1, 2, 6, 5, 1, 0, 0], [3, 0, 4, 7, -1, 0, 0]];
        static _turns = [0, 1, 2, 0, 2, 3];
        for (var _f = 0; _f < 4; _f++) for (var _t = 0; _t < 6; _t++)
        {
            var _g = _faces[_f], _p = _a[_g[_turns[_t]]];
            vertex_position_3d(_vb, _p[0], _p[1], _p[2]);
            vertex_normal(_vb, _g[4], _g[5], _g[6]);
            vertex_colour(_vb, _col, _mirror);
            vertex_texcoord(_vb, _key, _black);
        }
    };
    static __format = function()
    {
        static _f = undefined;
        if (is_undefined(_f))
        {
            vertex_format_begin();
            vertex_format_add_position_3d();
            vertex_format_add_normal();
            vertex_format_add_colour();
            vertex_format_add_texcoord();
            _f = vertex_format_end();
        }
        return _f;
    };
    static __piano = function()
    {
        static _vb = undefined;
        if (!is_undefined(_vb)) return _vb;
        _vb = vertex_create_buffer();
        vertex_begin(_vb, __format());
        var _ivory = make_colour_rgb(238, 234, 222), _ebony = make_colour_rgb(30, 29, 32), _lacquer = make_colour_rgb(16, 15, 19);
        for (var _k = 21; _k <= 108; _k++)
        {
            var _p = fs_key_place(_k), _x = _p[0];
            if (_p[1]) { __box(_vb, _x - 0.30, _x + 0.30, 2.35, 6.5, -0.4, 0.52, _ebony, 0.55, _k - 21, 1, 0.055); continue; }
            __box(_vb, _x - 0.485, _x + 0.485, 0, 6.5, -1.0, -0.03, _ivory, 0.22, _k - 21, 0, 0);
            __box(_vb, _x - 0.485, _x + 0.485, 0, 6.5, -0.03, 0, _ivory, 0.22, _k - 21, 0, 0.018);
        }
        __box(_vb, -26, 26, 6.32, 6.5, -0.2, 0.62, make_colour_rgb(120, 16, 26), 0.02);                    // the red felt
        __box(_vb, -31, 31, 6.5, 7.6, -1, FS_EDGE, _lacquer, 1);                                          // the board behind the keys
        __box(_vb, -31, 31, 6.46, 6.75, FS_EDGE - 0.10, FS_EDGE + 0.02, make_colour_rgb(222, 170, 88), 0.95);  // brass
        __box(_vb, -31, -26.1, -0.6, 6.5, -2.4, 0.9, _lacquer, 1, -1, 0, 0.12);
        __box(_vb, 26.1, 31, -0.6, 6.5, -2.4, 0.9, _lacquer, 1, -1, 0, 0.12);
        __box(_vb, -31, 31, -1.3, -0.12, -2.4, -0.62, _lacquer, 1, -1, 0, 0.08);
        __box(_vb, -31, 31, -1.2, 6.5, -2.4, -1.0, _lacquer, 1);
        vertex_end(_vb);
        vertex_freeze(_vb);
        return _vb;
    };
    /// A flat bar at (x, z), as a picture of light
    static __quad = function(_vb, _x, _y, _z, _hw, _hh, _col, _alpha, _nx, _ny, _nz, _u0, _u1, _v0, _v1)
    {
        static _cx = [-1, 1, 1, -1, 1, -1], _cz = [-1, -1, 1, -1, 1, 1];
        for (var _t = 0; _t < 6; _t++)
        {
            vertex_position_3d(_vb, _x + _cx[_t] * _hw, _y, _z + _cz[_t] * _hh);
            vertex_normal(_vb, _nx, _ny, _nz);
            vertex_colour(_vb, _col, _alpha);
            vertex_texcoord(_vb, _cx[_t] < 0 ? _u0 : _u1, _cz[_t] < 0 ? _v0 : _v1);
        }
    };
    static __col = function(_c, _k = 1) { return make_colour_rgb(255 * sqrt(clamp(_c[0] * _k, 0, 1)), 255 * sqrt(clamp(_c[1] * _k, 0, 1)), 255 * sqrt(clamp(_c[2] * _k, 0, 1))); };
    fall = look.fall;
    dense = 0;          // how much is played now, and the light it makes in the hall (0 to 1)
    glow = 0;
    pools = array_create(40, 0);        // ten lights on the wall: x, how strong it is going to be, how strong it is (below 0: the left hand), -. They fade slowly
    // the colours of the notes, and from which second of the piece they count
    looks = [{ from: -1000, right_hand: look.right_hand, left_hand: look.left_hand, mood: look.mood }];
    mood = [look.mood[0], look.mood[1], look.mood[2]];
    bars = -1;
    /// Other colours for every note from a second on: another instrument
    static change_look = function(_from, _right, _left, _mood)
    {
        while (array_length(looks) > 0 && array_last(looks).from >= _from) array_pop(looks);
        array_push(looks, { from: _from, right_hand: _right, left_hand: _left, mood: _mood });
        __make_bars();
    };
    static __look_at = function(_second)
    {
        var _k = array_length(looks) - 1;
        while (_k > 0 && looks[_k].from > _second) _k--;
        return looks[_k];
    };
    // all the notes of the piece in one buffer: only its matrix moves
    static __make_bars = function()
    {
        if (bars != -1) vertex_delete_buffer(bars);
        bars = vertex_create_buffer();
        vertex_begin(bars, __format());
        var _cols = [];
        for (var _k = 0; _k < array_length(looks); _k++) array_push(_cols, [__col(looks[_k].right_hand), __col(looks[_k].left_hand)]);
        var _k = 0;
        for (var _i = 0, _n = array_length(notes); _i < _n; _i++)
        {
            var _q = notes[_i], _black = fs_is_black_key(_q.key), _hw = _black ? 0.29 : 0.42, _hh = max(0.16, (_q.to - _q.at) * fall / 2 - 0.05), _m = 0.8;
            while (_k < array_length(looks) - 1 && looks[_k + 1].from <= _q.at) _k++;
            __quad(bars, _q.x, 0, _q.at * fall + _hh, _hw + _m, _hh + _m, _cols[_k][_q.hand], 1, _hw, _hh, clamp((_q.strong - 0.2) * 1.4, 0, 1), -_hw - _m, _hw + _m, -_hh - _m, _hh + _m);
        }
        vertex_end(bars);
        vertex_freeze(bars);
    };
    __make_bars();
    now_look = looks[0];
    colours = [__col(look.right_hand), __col(look.left_hand)];
    hall = vertex_create_buffer();
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    var _f = vertex_format_end();
    vertex_begin(hall, _f);
    var _cx = [-1, 1, 1, -1, 1, -1], _cz = [0, 0, 1, 0, 1, 1];
    for (var _t = 0; _t < 6; _t++) { vertex_position_3d(hall, _cx[_t] * 75, 22, -30 + 90 * _cz[_t]); vertex_colour(hall, c_white, 1); vertex_texcoord(hall, _cx[_t] * 48, -20 + 60 * _cz[_t]); }
    vertex_end(hall);
    vertex_freeze(hall);
    air = vertex_create_buffer();

    static __rand = function(_n) { return frac(sin(_n * 127.1 + 3.7) * 43758.5453); };      // always the same, so a film can be made twice

    /// A note lights the wall behind it: the light that is there already moves a little, else the weakest one is taken
    static __light = function(_x, _side, _s)
    {
        var _best = -1, _weak = 0;
        for (var _i = 0; _i < 40; _i += 4)
        {
            if (pools[_i + 1] * _side > 0.05 && abs(pools[_i] - _x) < 2.5) { _best = _i; break; }
            if (abs(pools[_i + 1]) < abs(pools[_weak + 1])) _weak = _i;
        }
        if (_best >= 0) pools[_best] += (_x - pools[_best]) * 0.3;
        else { _best = _weak; pools[_best] = _x; pools[_best + 2] = 0; }
        pools[_best + 1] = _side * max(abs(pools[_best + 1]), _s);
    };

    /// _now: seconds in the piece; _dt: since the last step
    static step = function(_now, _dt)
    {
        if (_now < now - 0.5 || _now > now + 1.5)       // a jump: find the place again
        {
            first = 0;
            begun = 0;
            while (begun < array_length(notes) && notes[begun].at <= _now) begun++;
        }
        now = _now;
        clock += _dt;
        var _look = __look_at(now);
        if (_look != now_look) { now_look = _look; colours = [__col(_look.right_hand), __col(_look.left_hand)]; }
        for (var _i = 0; _i < 3; _i++) mood[_i] += (_look.mood[_i] - mood[_i]) * (1 - exp(-_dt * 5));
        var _want = array_create(88, 0), _n = array_length(notes), _sum = 0;
        while (begun < _n && notes[begun].at <= now)
        {
            var _q = notes[begun++];
            loud = max(loud, _q.strong);
            dense += _q.strong * _q.strong;
            __light(_q.x, _q.hand == 0 ? 1 : -1, 0.3 + 0.8 * _q.strong);
            down[_q.key - 21] *= 0.35;                  // the same key again: it comes up first
            if (now - _q.at > 0.3) continue;
            if (space > 0.02 && array_length(rings) < 26) array_push(rings, { x: _q.x, age: 0, life: 0.25 + 2.6 * space, hand: _q.hand, strong: _q.strong * min(1, space * 2) });
            repeat (3 + round(_q.strong * 5))
            {
                made++;
                array_push(bits, { x: _q.x + (__rand(made) - 0.5) * 0.6, z: FS_EDGE + 0.1, vx: (__rand(made + 0.3) - 0.5) * 2.6, vz: 1.5 + 5.5 * _q.strong * __rand(made + 0.6), age: 0, life: 0.5 + 0.8 * __rand(made + 0.8), hand: _q.hand, size: 0.10 + 0.13 * __rand(made + 0.9) });
            }
        }
        while (first < _n && first < begun && notes[first].to < now - 1) first++;
        for (var _i = 0; _i < 40; _i++) lamps[_i] = 0;
        var _l = 0;
        for (var _i = begun - 1; _i >= max(first, begun - 400); _i--)
        {
            var _q = notes[_i];
            if (_q.to < now) continue;
            _want[_q.key - 21] = _q.hand == 0 ? 1 : -1;
            if (_l >= 10) continue;
            var _s = (0.25 + 0.75 * exp(-(now - _q.at) * 2.6)) * (0.35 + 0.8 * _q.strong);
            lamps[_l * 4] = _q.x;
            lamps[_l * 4 + 1] = FS_EDGE;
            lamps[_l * 4 + 2] = _q.hand == 0 ? _s : -_s;
            _l++;
        }
        for (var _k = 0; _k < 88; _k++)
        {
            if (live[_k]) _want[_k] = 1;
            if (_want[_k] != 0 && down[_k] * _want[_k] < 0) down[_k] = -down[_k];
            down[_k] += (_want[_k] - down[_k]) * (1 - exp(-_dt * (_want[_k] != 0 ? 45 : 16)));
        }
        loud *= exp(-_dt * 0.8);
        dense *= exp(-_dt * 1.7);
        for (var _i = 0; _i < 40; _i += 4)
        {
            pools[_i + 1] *= exp(-_dt * 2.4);
            pools[_i + 2] += (pools[_i + 1] - pools[_i + 2]) * (1 - exp(-_dt * 14));
        }
        glow += (1 - exp(-dense * 0.28) - glow) * (1 - exp(-_dt * 9));
        for (var _i = array_length(rings) - 1; _i >= 0; _i--) { rings[_i].age += _dt; if (rings[_i].age > rings[_i].life) array_delete(rings, _i, 1); }
        for (var _i = array_length(bits) - 1; _i >= 0; _i--)
        {
            var _p = bits[_i];
            _p.age += _dt;
            _p.x += _p.vx * _dt;
            _p.z += _p.vz * _dt;
            _p.vz -= 5 * _dt;
            if (_p.age > _p.life || _p.z < FS_EDGE - 0.1) array_delete(bits, _i, 1);
        }
    };

    static __matrices = function(_w, _h)
    {
        // Windows and OpenGL draw on surfaces the other way round. The aspect has the other sign: else x would grow to the left
        var _way = os_type == os_windows ? 1 : -1;
        matrix_set(matrix_projection, matrix_build_projection_perspective_fov(_way * fov, -_way * _w / _h, 1, 200));
        matrix_set(matrix_view, matrix_build_lookat(eye[0], eye[1], eye[2], at[0], at[1], at[2], 0, 0, 1));
        matrix_set(matrix_world, matrix_build_identity());
    };
    static draw_canvas = function(_pixels)
    {
        var _w = _pixels, _h = round(_pixels * 9 / 16);
        if (surface_exists(canvas) && surface_get_width(canvas) != _w) surface_free(canvas);
        if (!surface_exists(canvas)) canvas = surface_create(_w, _h);
        // light in the air: a beam above every key that is held, and the sparks
        vertex_begin(air, __format());
        for (var _i = 0; _i < 10; _i++)
        {
            var _s = lamps[_i * 4 + 2];
            if (_s == 0) continue;
            var _c = colours[_s > 0 ? 0 : 1], _x = lamps[_i * 4];
            _s = abs(_s);
            __quad(air, _x, 6.42, FS_EDGE + 4, 1.0, 4, _c, 1, 0, -2, 0.55 * _s, -1, 1, 0, 1);
            __quad(air, _x, 6.40, FS_EDGE, 2.6, 2.0, _c, 1, 0, -1, 0.95 * _s, -1, 1, -1, 1);
            __quad(air, _x, 6.38, FS_EDGE, 0.9, 0.7, c_white, 1, 0, -1, 0.8 * _s, -1, 1, -1, 1);
        }
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _p = bits[_i], _a = 1 - _p.age / _p.life;
            __quad(air, _p.x, 6.3, _p.z, _p.size * 1.6, _p.size * 1.6, colours[_p.hand], 1, 0, -1, 2.2 * _a, -1, 1, -1, 1);
        }
        for (var _i = 0; _i < array_length(rings); _i++)
        {
            var _p = rings[_i], _a = 1 - _p.age / _p.life, _s = 2 + 15 * _p.age;
            __quad(air, _p.x, 21.5, FS_EDGE - 0.5 + _s / 2, _s, (_s + 3) / 2, colours[_p.hand], 1, 0, -3, 0.40 * _a * _a * _p.strong, -1, 1, -3 / _s, 1);       // not below the piano
        }
        vertex_end(air);

        gpu_push_state();
        surface_set_target(canvas);
        draw_clear(c_black);
        __matrices(_w, _h);
        gpu_set_cullmode(cull_noculling);
        gpu_set_blendenable(false);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(false);
        shader_set(shd_fs_hall);
        shader_set_uniform_f(shader_get_uniform(shd_fs_hall, "u_now"), clock, loud, space, glow);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_hall, "u_lamps"), pools);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_hall, "u_right"), now_look.right_hand);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_hall, "u_left"), now_look.left_hand);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_hall, "u_mood"), mood);
        vertex_submit(hall, pr_trianglelist, -1);
        gpu_set_zwriteenable(true);
        shader_set(shd_fs_grand);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_grand, "u_keys"), down);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_grand, "u_lamps"), lamps);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_grand, "u_eye"), eye);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_grand, "u_right"), now_look.right_hand);
        shader_set_uniform_f_array(shader_get_uniform(shd_fs_grand, "u_left"), now_look.left_hand);
        vertex_submit(__piano(), pr_trianglelist, -1);
        gpu_set_zwriteenable(false);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
        shader_set(shd_fs_notes);
        var _u = shader_get_uniform(shd_fs_notes, "u_line"), _z = now * fall;
        // what the black board mirrors, then the notes themselves
        shader_set_uniform_f(_u, FS_EDGE - 0.1, 1, 0, 0.55 + 0.4 * glow);
        matrix_set(matrix_world, [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -0.6, 0, 0, 6.45, FS_EDGE + 0.6 * _z, 1]);
        vertex_submit(bars, pr_trianglelist, -1);
        shader_set_uniform_f(_u, FS_EDGE, 0, 27, 1);
        matrix_set(matrix_world, matrix_build(0, 6.7, FS_EDGE - _z, 0, 0, 0, 1, 1, 1));
        vertex_submit(bars, pr_trianglelist, -1);
        matrix_set(matrix_world, matrix_build_identity());
        vertex_submit(air, pr_trianglelist, -1);
        shader_reset();
        surface_reset_target();
        gpu_pop_state();
        return canvas;
    };
    static draw = function(_x, _y, _w, _h, _pixels)
    {
        draw_canvas(_pixels);
        gpu_set_tex_filter(true);
        gpu_set_blendenable(false);
        draw_surface_stretched(canvas, _x, _y, _w, _h);
        gpu_set_blendenable(true);
        gpu_set_tex_filter(false);
    };
    /// The key under a spot of the picture (0 to 1 from the left and from the top), or -1
    static key_at = function(_sx, _sy)
    {
        var _wx = at[0] - eye[0], _wy = at[1] - eye[1], _wz = at[2] - eye[2], _l = sqrt(_wx * _wx + _wy * _wy + _wz * _wz);
        _wx /= _l; _wy /= _l; _wz /= _l;
        var _f = sqrt(_wx * _wx + _wy * _wy), _rx = _wy / _f, _ry = -_wx / _f, _ux = _ry * _wz, _uy = -_rx * _wz, _uz = _rx * _wy - _ry * _wx;
        var _t = dtan(fov / 2), _a = (_sx * 2 - 1) * _t * 16 / 9, _b = (1 - _sy * 2) * _t;
        var _dx = _wx + _rx * _a + _ux * _b, _dy = _wy + _ry * _a + _uy * _b, _dz = _wz + _uz * _b;
        for (var _black = 1; _black >= 0; _black--)
        {
            var _k = ((_black ? 0.5 : 0) - eye[2]) / _dz, _px = eye[0] + _dx * _k, _py = eye[1] + _dy * _k;
            if (_k < 0 || _py < (_black ? 2.35 : 0) || _py > 6.5) continue;
            for (var _key = 21; _key <= 108; _key++)
            {
                var _p = fs_key_place(_key);
                if (_p[1] == _black && abs(_px - _p[0]) < (_black ? 0.31 : 0.5)) return _key;
            }
        }
        return -1;
    };
    /// Where the front of a white key is on the picture: 0 to 1 from the left and from the top
    static key_place_on_picture = function(_key)
    {
        var _v = matrix_transform_vertex(matrix_build_lookat(eye[0], eye[1], eye[2], at[0], at[1], at[2], 0, 0, 1), fs_key_place(_key)[0], 1, 0), _t = dtan(fov / 2) * _v[2];
        return [0.5 - _v[0] / _t * 9 / 32, 0.5 - _v[1] / _t / 2];
    };
    static free = function()
    {
        if (surface_exists(canvas)) surface_free(canvas);
        vertex_delete_buffer(bars);
        vertex_delete_buffer(hall);
        vertex_delete_buffer(air);
    };
}

/// A piece of fs_pieces(), ready to look at
function fs_concert_open(_piece)
{
    var _b = buffer_load(_piece.file), _c = new FsConcert(fs_midi_read(_b), _piece);
    buffer_delete(_b);
    return _c;
}

/// The film: the three pieces, one after the other. Pictures in show/, their sound in show/<piece>.wav
function FsConcertFilm() constructor
{
    picture = 0;
    part = -1;
    left = 0;
    concert = undefined;
    // piece, from which second, how many pictures, and the camera: [second of the part, eye x y z, at x y z, fov]
    static parts = [
        [0, 0.55, 30 * 34, [[0, 0, -25, 15, 0, 6, 6.4, 42], [4, -4, -14, 9, -4, 7, 4.6, 46], [11, -8, -10, 7.5, -6, 7, 4.0, 46], [14, 3, -11, 8.5, 0, 7, 4.6, 46], [21, 0, -28, 19, 0, 6, 6.6, 42], [27, 7, -13, 9, 1, 7, 5.0, 46], [34, 0, -31, 18, 0, 6, 7.2, 42]]]
    ];
    static step = function()
    {
        if (left <= 0)
        {
            part++;
            if (concert != undefined) concert.free();
            if (part >= array_length(parts)) return false;
            concert = fs_concert_open(fs_pieces()[parts[part][0]]);
            left = parts[part][2];
        }
        var _p = parts[part], _s = (_p[2] - left) / 30, _c = _p[3], _i = 0;
        repeat (2) concert.step(_p[1] + _s, 1 / 60);
        while (_i < array_length(_c) - 2 && _s >= _c[_i + 1][0]) _i++;
        var _a = _c[_i], _b = _c[_i + 1], _t = clamp((_s - _a[0]) / (_b[0] - _a[0]), 0, 1);
        _t = _t * _t * (3 - 2 * _t);
        for (var _k = 0; _k < 3; _k++) { concert.eye[_k] = lerp(_a[1 + _k], _b[1 + _k], _t); concert.at[_k] = lerp(_a[4 + _k], _b[4 + _k], _t); }
        concert.fov = lerp(_a[7], _b[7], _t);
        left--;
        return true;
    };
    static draw = function(_w, _h)
    {
        var _p = parts[part], _s = (_p[2] - left) / 30, _end = left / 30, _l = concert.look;
        concert.draw(0, 0, _w, _h, _w * 2);
        // from and to black
        draw_set_alpha(1 - clamp(min(_s * 3, _end * 2.5), 0, 1));
        draw_set_colour(c_black);
        draw_rectangle(0, 0, _w, _h, false);
        draw_set_font(fnt_fs_demo);
        draw_set_alpha(clamp(min(_s * 2, 6 - _s, _end * 3), 0, 1));
        fs_big_text(36, 24, _l.title, c_white, fa_left, 1.3);
        fs_big_text(38, 74, _l.by, make_colour_rgb(215, 215, 235), fa_left, 0.8);
        draw_set_alpha(clamp(min(_s - 7, _end * 3), 0, 1));
        fs_big_text(38, 28, _s < 18 ? "A SoundFont piano, played live in GameMaker" : string(array_length(concert.notes)) + " notes from a " + string(round(film_size(_l.file) / 1024)) + " KB file", make_colour_rgb(230, 230, 245), fa_left, 0.85);
        draw_set_alpha(1);
        draw_set_font(-1);
        screen_save("show/" + string_replace_all(string_format(picture, 4, 0), " ", "0") + ".png");
        picture++;
    };
    static film_size = function(_name)
    {
        static _known = {};
        if (!struct_exists(_known, _name)) { var _b = buffer_load(_name); _known[$ _name] = buffer_get_size(_b); buffer_delete(_b); }
        return _known[$ _name];
    };
}
