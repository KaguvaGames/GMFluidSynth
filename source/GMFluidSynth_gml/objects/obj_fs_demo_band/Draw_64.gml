var _w = display_get_gui_width(), _h = display_get_gui_height();
if (wide == 0) wide = !is_undefined(film) ? 1280 : fs_best_width([480, 640, 800, 960, 1280], function(_p) { return band.draw_canvas(_p); });
band.draw(0, 0, _w, _h, wide);
draw_set_font(fnt_fs_demo);
if (!is_undefined(film))
{
    fs_big_text(28, 18, film.text, c_white, fa_left, 1.25);
    fs_big_text(30, 64, film.more, make_colour_rgb(215, 215, 235), fa_left, 0.78);
    if (film.text != "") fs_big_text(_w - 28, 18, string(round(film.bpm_at(max(0, band.beat)))), make_colour_rgb(255, 205, 90), fa_right, 1.6);
    if (film.text != "") fs_big_text(_w - 28, 72, "beats a minute", make_colour_rgb(215, 215, 235), fa_right, 0.62);
    draw_set_font(-1);
    film.keep();
    exit;
}
fs_big_text(26, 14, "The band", c_white, fa_left, 1);
fs_big_text(28, 52, "In the Hall of the Mountain King, played live from a MIDI file. Tap a robot to silence it", make_colour_rgb(215, 215, 235), fa_left, 0.6);
if (fs_ui_button(_w - 150, 12, 136, 44, "Menu")) room_goto(rm_fs_menu);
if (fs_ui_button(_w - 150, 64, 136, 40, wide < 1280 ? "Sharper" : "Faster")) wide = wide < 960 ? 960 : (wide < 1280 ? 1280 : 640);

// each robot: tap it, or change its instrument
var _tap = mouse_check_button_pressed(mb_left), _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
for (var _i = 0; _i < FsRobot.Count; _i++)
{
    var _p = FsBand.places[_i], _a = band.on_screen(_p[0], _p[1] + 1.95, _p[2], _w, _h), _b = band.on_screen(_p[0], _p[1], _p[2] + 0.4, _w, _h);
    if (is_undefined(_a) || is_undefined(_b)) continue;
    if (_tap && point_in_rectangle(_mx, _my, _a[0] - _a[2] * 0.7, _a[1], _a[0] + _a[2] * 0.7, _b[1])) silence(_i, !band.quiet[_i]);
}
var _y = _h - 92;
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _y - 10, _w, _h - 30, false);
draw_set_alpha(1);
var _order = [FsRobot.Bass, FsRobot.Strings, FsRobot.Drums, FsRobot.Xylophone, FsRobot.Organ];
for (var _k = 0; _k < FsRobot.Count; _k++)
{
    var _i = _order[_k], _x = 20 + _k * 190, _info = fluidsynth_channel_get_info(FsBand.channels[_i]);
    if (fs_ui_button(_x, _y, 180, 46, "")) { chosen[_i] = (chosen[_i] + 1) mod 5; fluidsynth_program_change(FsBand.channels[_i], choices[_i][chosen[_i]]); }
    draw_set_font(fnt_fs_demo);
    fs_big_text(_x + 90, _y + 1, names[_i], FsBand.colours[_i], fa_center, 0.6);
    fs_big_text(_x + 90, _y + 22, band.quiet[_i] ? "silent" : _info.name, c_white, fa_center, 0.55);
}
draw_set_font(-1);
var _nt = fs_ui_slider(_w - 290, _y, 260, "Tempo x", tempo, 0.4, 2, 2);
if (_nt != tempo) { tempo = _nt; fluidsynth_player_set_tempo(player, tempo); }

if (global.fs_autotest && t == 210)
{
    // how long the graphics card needs: reading a point makes it finish (first what still waits)
    surface_getpixel(band.canvas, 5, 5);
    var _t0 = get_timer();
    repeat (5) band.draw_canvas(wide);
    surface_getpixel(band.canvas, 5, 5);
    fs_autotest_log($"band: {(get_timer() - _t0) / 5000} ms a picture, {wide} wide");
}
