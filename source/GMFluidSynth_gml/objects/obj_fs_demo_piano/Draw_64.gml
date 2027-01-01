var _w = display_get_gui_width(), _h = display_get_gui_height();
if (!is_undefined(film)) { if (!is_undefined(film.concert)) film.draw(_w, _h); exit; }
if (wide == 0) wide = fs_best_width([640, 960, 1280, 1920, 2560], function(_p) { return concert.draw_canvas(_p); });
concert.draw(0, 0, _w, _h, wide);
draw_set_font(fnt_fs_demo);
fs_big_text(26, 14, pieces[piece].title, c_white, fa_left, 1);
fs_big_text(28, 52, pieces[piece].by + ". " + (fs_orchestra_ready() ? "Tap the keys, or press A to K, to play along" : "The grand piano is loading..."), make_colour_rgb(215, 215, 235), fa_left, 0.6);
draw_set_font(-1);
if (fs_ui_button(_w - 150, 12, 136, 44, "Menu")) { room_goto(rm_fs_menu); exit; }
// who plays, and where: both change while the music goes on
if (fs_ui_button(_w - 300, 66, 286, 44, "Sound: " + sounds[sound][0], sound > 0)) set_sound((sound + 1) mod array_length(sounds), max(now, 0));
if (fs_ui_button(_w - 300, 118, 286, 44, hall ? "Hall: a cathedral" : "Hall: a small room", hall)) set_hall(!hall);
var _y = _h - 92;
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _y - 62, _w, _h - 30, false);
draw_set_alpha(1);
var _playing = fluidsynth_player_get_state(player) == FluidSynthPlayerState.Playing;
if (fs_ui_button(20, _y, 90, 46, _playing ? "Pause" : "Play", _playing) && now >= 0) { if (_playing) fluidsynth_player_stop(player); else fluidsynth_player_play(player); }
for (var _i = 0; _i < array_length(pieces); _i++) if (fs_ui_button(20 + _i * 230, _y - 54, 220, 46, string_replace(pieces[_i].title, "É", "E"), _i == piece) && _i != piece) open_piece(_i);
// how far it is: tap to go there
var _x = 130, _long = _w - 290 - _x - 30;
draw_set_colour(FS_COL_BTN);
draw_rectangle(_x, _y + 18, _x + _long, _y + 28, false);
draw_set_colour(FS_COL_ACCENT);
draw_rectangle(_x, _y + 18, _x + _long * clamp(now / concert.seconds, 0, 1), _y + 28, false);
if (mouse_check_button_pressed(mb_left) && fs_ui_mouse_in_rect(_x, _y, _x + _long, _y + 46) && now >= 0)
{
    if (sound > 0) set_sound(sound, -1000);
    fs_check(fluidsynth_player_seek(player, floor(fluidsynth_player_get_total_ticks(player) * clamp((device_mouse_x_to_gui(0) - _x) / _long, 0, 0.99))), "seek");
}
var _nt = fs_ui_slider(_w - 290, _y, 260, "Tempo x", tempo, 0.25, 2, 2);
if (_nt != tempo) { tempo = _nt; fluidsynth_player_set_tempo(player, tempo); }

if (global.fs_autotest && t == 205)
{
    concert.draw_canvas(wide);
    surface_getpixel(concert.canvas, 5, 5);
    var _t0 = get_timer();
    repeat (5) concert.draw_canvas(wide);
    surface_getpixel(concert.canvas, 5, 5);
    fs_autotest_log($"piano: {(get_timer() - _t0) / 5000} ms a picture, {wide} wide");
}
