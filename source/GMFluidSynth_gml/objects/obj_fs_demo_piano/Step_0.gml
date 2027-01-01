t++;
if (!is_undefined(film)) { if (!film.step()) game_end(); exit; }

var _dt = min(delta_time / 1000000, 0.1);
if (now < 0)
{
    // first the piano has to be there, then a moment of silence while the notes come down
    if (fs_orchestra_ready()) now += _dt;
    if (now >= 0) { now = 0; fluidsynth_program_change(channel, 0); fluidsynth_player_play(player); }
}
else if (fluidsynth_player_get_state(player) == FluidSynthPlayerState.Playing)
{
    // the tick moves in small jumps, one for each block of sound: glide between them
    var _real = fluidsynth_player_get_tick(player) / fluidsynth_player_get_division(player) / 2;
    now += _dt * tempo;
    now += (_real - now) * (abs(_real - now) > 0.5 ? 1 : min(1, _dt * 8));
}
else if (fluidsynth_player_get_state(player) == FluidSynthPlayerState.Done) open_piece((piece + 1) mod array_length(pieces));

// the visitor's own notes: a finger, or the letters A to K
var _letters = ["A", "W", "S", "E", "D", "F", "T", "G", "Y", "H", "U", "J", "K"];
for (var _i = 0; _i < 13; _i++)
{
    if (keyboard_check_pressed(ord(_letters[_i]))) fluidsynth_note_on(channel, 72 + _i, 96);
    if (keyboard_check_released(ord(_letters[_i]))) fluidsynth_note_off(channel, 72 + _i);
}
var _w = display_get_gui_width(), _h = display_get_gui_height(), _my = device_mouse_y_to_gui(0);
var _over = mouse_check_button(mb_left) && _my < _h - 156 && _my > 60 && !(device_mouse_x_to_gui(0) > _w - 300 && _my < 170) ? concert.key_at(device_mouse_x_to_gui(0) / _w, _my / _h) : -1;
if (_over != clicked)
{
    if (clicked >= 0) fluidsynth_note_off(channel, clicked);
    clicked = _over;
    if (clicked >= 0) fluidsynth_note_on(channel, clicked, 96);
}
for (var _k = 0; _k < 88; _k++) concert.live[_k] = fluidsynth_key_is_down(channel, _k + 21);
if ((sound > 0 || hall) && t mod 20 == 0) send_sound();
concert.space += ((hall ? 1 : 0) - concert.space) * (1 - exp(-_dt * 2));
concert.step(now, _dt);
concert.eye = [2.2 * sin(concert.clock * 0.16), -31, 21 + 0.7 * sin(concert.clock * 0.13)];
if (keyboard_check_pressed(ord("I"))) set_sound((sound + 1) mod array_length(sounds), max(now, 0));
if (keyboard_check_pressed(ord("R"))) set_hall(!hall);
if (keyboard_check_pressed(vk_space) && now > 0)
{
    if (fluidsynth_player_get_state(player) == FluidSynthPlayerState.Playing) fluidsynth_player_stop(player); else fluidsynth_player_play(player);
}

if (!global.fs_autotest) exit;
if (t == 2)
{
    fs_test("piano: the orchestra SoundFont is loaded", fs_orchestra_ready() && fluidsynth_soundfont_preset_count(global.fs_orchestra) == 13);
    fs_test("piano: every note of the piece", array_length(concert.notes) == 2082, array_length(concert.notes));
    var _all = true;
    for (var _i = 0; _i < array_length(concert.notes); _i++) if (concert.notes[_i].key < 21 || concert.notes[_i].key > 108) _all = false;
    fs_test("piano: all on the 88 keys", _all);
    var _p = fs_key_place(21), _q = fs_key_place(108);
    fs_test("piano: the first and the last key", _p[0] == -25.5 && _q[0] == 25.5, $"{_p[0]} {_q[0]}");
}
if (now > 1 && t < 200)
{
    // what is drawn is what sounds (held for a while, away from the edges of a note)
    for (var _i = concert.first; _i < concert.begun; _i++)
    {
        var _n = concert.notes[_i];
        if (_n.at < now - 0.08 && _n.to > now + 0.08) { asked++; if (fluidsynth_key_is_down(_n.hand, _n.key)) right++; }
    }
}
if (t == 200)
{
    // another instrument and another hall, while the piece plays
    set_sound(1, now);
    set_hall(true);
    var _info = fluidsynth_channel_get_info(0);
    fs_test("piano: another instrument while it plays", _info.program == 13, _info.program);
    set_hall(false);
    set_sound(0, -1000);
    fs_test("piano: the keys that are drawn down do sound", asked > 3 && right >= asked * 0.95, $"{right} of {asked}");
    var _peak = fluidsynth_get_stats().peak;            // asking starts it again
    fs_test("piano: heard", _peak > 0.01 && _peak < 1, _peak);
    var _s = concert.key_place_on_picture(64), _hit = concert.key_at(_s[0], _s[1]);
    fs_test("piano: a finger finds a key in the middle", _hit == 64, _hit);
}
