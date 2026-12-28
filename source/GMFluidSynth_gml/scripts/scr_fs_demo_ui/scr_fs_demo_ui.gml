// GMFluidSynth demo: small immediate-mode UI (Draw GUI only), file helpers and the autotest log.

#macro FS_COL_BG       make_colour_rgb(24, 26, 32)
#macro FS_COL_PANEL    make_colour_rgb(36, 40, 50)
#macro FS_COL_BTN      make_colour_rgb(52, 58, 72)
#macro FS_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro FS_COL_ACCENT   make_colour_rgb(120, 210, 140)
#macro FS_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro FS_COL_DIM      make_colour_rgb(140, 146, 160)
#macro FS_COL_KEY_ON   make_colour_rgb(255, 170, 60)

/// Path of an included file that native code can open with fopen. On desktop that is the file itself; elsewhere
/// (Android keeps included files inside the APK) it is copied once into the save folder.
function fs_demo_datafile_path(_name)
{
    if (os_type == os_windows || os_type == os_macosx || os_type == os_linux) return working_directory + _name;
    var _dst = game_save_id + _name;
    if (!file_exists(_dst))
    {
        var _b = buffer_load(_name);
        if (_b < 0) return "";
        buffer_save(_b, _dst);
        buffer_delete(_b);
    }
    return _dst;
}

/// Loads a SoundFont from an included file through a buffer (works on every platform). Returns the handle or < 0
function fs_demo_load_soundfont_buffer(_name, _reset_presets = true)
{
    var _b = buffer_load(_name);
    if (_b < 0) { global.fs_last_message = "buffer_load failed: " + _name; return FluidSynthError.FileNotFound; }
    var _h = fluidsynth_soundfont_load_buffer(_b, 0, buffer_get_size(_b), _reset_presets);
    buffer_delete(_b);
    return _h;
}

/// The SoundFont with the real instruments: it loads in the background when the demo starts
function fs_orchestra_ready() { return global.fs_orchestra > 0; }

/// Creates a player from an included .mid file (through a buffer). Returns the handle or < 0
function fs_demo_load_player_buffer(_name)
{
    var _b = buffer_load(_name);
    if (_b < 0) { global.fs_last_message = "buffer_load failed: " + _name; return FluidSynthError.FileNotFound; }
    var _h = fluidsynth_player_load_buffer(_b, 0, buffer_get_size(_b));
    buffer_delete(_b);
    return _h;
}

/// Logs a failed GMFluidSynth call (negative result) and shows it in the footer; returns the result
function fs_check(_result, _what)
{
    if (is_numeric(_result) && _result < 0)
    {
        global.fs_last_message = _what + " failed (" + string(_result) + "): " + fluidsynth_last_error();
        show_debug_message("[GMFluidSynth demo] " + global.fs_last_message);
    }
    return _result;
}

/// Appends a line to <save folder>/gmfluidsynth_autotest_log.txt (show_debug_message does not reach -debugoutput)
function fs_autotest_log(_line)
{
    show_debug_message("[GMFluidSynth autotest] " + _line);
    if (!global.fs_autotest) return;
    var _f = file_text_open_append(game_save_id + "gmfluidsynth_autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
}

/// One autotest check: logs PASS / FAIL and counts it
function fs_test(_name, _ok, _detail = "")
{
    if (_ok) global.fs_pass++; else global.fs_fail++;
    fs_autotest_log((_ok ? "PASS " : "FAIL ") + _name + (_detail != "" ? "  [" + string(_detail) + "]" : ""));
    return _ok;
}

/// Loudest absolute sample of an s16 stereo region of a buffer (0..1)
function fs_demo_buffer_peak_s16(_buf, _offset, _bytes)
{
    var _peak = 0;
    var _n = _bytes div 2;
    for (var _i = 0; _i < _n; _i++)
    {
        var _v = abs(buffer_peek(_buf, _offset + _i * 2, buffer_s16));
        if (_v > _peak) _peak = _v;
    }
    return _peak / 32767;
}

function fs_ui_text(_x, _y, _text, _col = FS_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

function fs_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(FS_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked. `_on` draws it highlighted (a selected option).
function fs_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? FS_COL_ACCENT : (_hot ? FS_COL_BTN_HOT : FS_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    fs_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : FS_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// A horizontal slider; returns the (possibly changed) value. `_fmt`: decimals shown.
function fs_ui_slider(_x, _y, _w, _label, _value, _min, _max, _fmt = 2)
{
    static __drag = "";
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _key = _label + "@" + string(_x) + "," + string(_y);
    var _ty = _y + 26;
    if (mouse_check_button_pressed(mb_left) && point_in_rectangle(_mx, _my, _x - 6, _ty - 10, _x + _w + 6, _ty + 10)) __drag = _key;
    if (!mouse_check_button(mb_left) && __drag == _key) __drag = "";
    if (__drag == _key) _value = lerp(_min, _max, clamp((_mx - _x) / _w, 0, 1));

    fs_ui_text(_x, _y, _label + ": " + string_format(_value, 1, _fmt), FS_COL_TEXT);
    draw_set_colour(FS_COL_BTN);
    draw_rectangle(_x, _ty - 3, _x + _w, _ty + 3, false);
    var _k = _x + _w * clamp((_value - _min) / (_max - _min), 0, 1);
    draw_set_colour(FS_COL_ACCENT);
    draw_rectangle(_x, _ty - 3, _k, _ty + 3, false);
    draw_circle(_k, _ty, 8, false);
    return _value;
}

/// A meter bar (0..1) with a label
function fs_ui_meter(_x, _y, _w, _label, _value, _col = FS_COL_ACCENT)
{
    fs_ui_text(_x, _y, _label + ": " + string_format(_value, 1, 3), FS_COL_DIM);
    draw_set_colour(FS_COL_BTN);
    draw_rectangle(_x, _y + 22, _x + _w, _y + 30, false);
    draw_set_colour(_col);
    draw_rectangle(_x, _y + 22, _x + _w * clamp(_value, 0, 1), _y + 30, false);
}

/// Title and help line, common to every demo page
function fs_draw_header(_title, _help)
{
    fs_ui_text(24, 14, _title, FS_COL_ACCENT);
    fs_ui_text(24, 38, _help, FS_COL_DIM);
    if (os_type == os_ios || os_type == os_android)   // no ESC key there: a button
    {
        var _bx = display_get_gui_width() - 190;
        draw_set_alpha(0.25);
        draw_roundrect(_bx, 4, _bx + 182, 50, false);
        draw_set_alpha(1);
        fs_ui_text(_bx + 91, 14, "Back to menu", FS_COL_DIM, fa_center);
        if (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _bx, 0, _bx + 190, 54)) room_goto(rm_fs_menu);
    }
    else fs_ui_text(display_get_gui_width() - 24, 14, "ESC: back to the menu", FS_COL_DIM, fa_right);
}

function fs_is_black_key(_key)
{
    var _n = _key mod 12;
    return _n == 1 || _n == 3 || _n == 6 || _n == 8 || _n == 10;
}

/// Draws a piano from key _first to _last (inclusive, starting on a white key). Keys held on `_channel` light up
/// (fluidsynth_key_is_down). Returns the key under the mouse, or -1.
function fs_draw_piano(_x, _y, _w, _h, _first, _last, _channel)
{
    var _whites = 0;
    for (var _k = _first; _k <= _last; _k++) if (!fs_is_black_key(_k)) _whites++;
    var _ww = _w / _whites;
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hover = -1;

    // white keys
    var _i = 0;
    for (var _k = _first; _k <= _last; _k++)
    {
        if (fs_is_black_key(_k)) continue;
        var _kx = _x + _i * _ww;
        var _on = fluidsynth_key_is_down(_channel, _k);
        draw_set_colour(_on ? FS_COL_KEY_ON : c_white);
        draw_rectangle(_kx + 1, _y, _kx + _ww - 1, _y + _h, false);
        if (point_in_rectangle(_mx, _my, _kx, _y, _kx + _ww, _y + _h)) _hover = _k;
        if (_k mod 12 == 0) fs_ui_text(_kx + _ww / 2, _y + _h - 22, "C" + string(_k div 12 - 1), c_gray, fa_center);
        _i++;
    }
    // black keys on top
    _i = 0;
    for (var _k = _first; _k <= _last; _k++)
    {
        if (!fs_is_black_key(_k)) { _i++; continue; }
        var _kx = _x + _i * _ww - _ww * 0.3;
        var _on = fluidsynth_key_is_down(_channel, _k);
        draw_set_colour(_on ? FS_COL_KEY_ON : c_black);
        draw_rectangle(_kx, _y, _kx + _ww * 0.6, _y + _h * 0.6, false);
        if (point_in_rectangle(_mx, _my, _kx, _y, _kx + _ww * 0.6, _y + _h * 0.6)) _hover = _k;
    }
    return _hover;
}

/// True when the mouse is inside the GUI rectangle
function fs_ui_mouse_in_rect(_x1, _y1, _x2, _y2)
{
    return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x1, _y1, _x2, _y2);
}
