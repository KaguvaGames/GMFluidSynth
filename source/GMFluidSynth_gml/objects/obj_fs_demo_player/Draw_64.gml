fs_draw_header("4. MIDI player", "Space: play / stop.  Click the bar to seek.  The pianos show fluidsynth_key_is_down().");
var _w = display_get_gui_width();
if (player <= 0) { fs_ui_text(24, 90, "No player: " + global.fs_last_message, c_red); exit; }

var _state = fluidsynth_player_get_state(player);
var _playing = _state == FluidSynthPlayerState.Playing;
fs_ui_panel(24, 76, _w - 48, 150);
if (fs_ui_button(40, 92, 120, 44, _playing ? "Stop" : "Play", _playing))
{
    if (_playing) fluidsynth_player_stop(player); else fluidsynth_player_play(player);
}
if (fs_ui_button(170, 92, 120, 44, "Rewind")) fluidsynth_player_seek(player, 0);
if (fs_ui_button(300, 92, 140, 44, looping ? "Loop: forever" : "Loop: once", looping))
{
    looping = !looping;
    fluidsynth_player_set_loop(player, looping ? -1 : 1);
}
var _nt = fs_ui_slider(470, 92, 260, "Tempo x", tempo, 0.25, 3, 2);
if (_nt != tempo) { tempo = _nt; fluidsynth_player_set_tempo(player, tempo); }

for (var _i = 0; _i < 2; _i++) if (fs_ui_button(_w - 330 + _i * 146, 176, 138, 38, songs[_i][0], _i == song) && _i != song) open_song(_i);

var _names = ["Ready", "Playing", "Stopping", "Done"];
fs_ui_text(770, 92, $"State: {_names[_state]}   BPM: {round(fluidsynth_player_get_bpm(player))}   End callbacks: {end_count}", FS_COL_TEXT);

// Seek bar
var _tick = fluidsynth_player_get_tick(player), _total = max(1, fluidsynth_player_get_total_ticks(player));
var _div = max(1, fluidsynth_player_get_division(player));
var _bx = 40, _by = 160, _bw = _w - 80;
draw_set_colour(FS_COL_BTN);
draw_rectangle(_bx, _by, _bx + _bw, _by + 14, false);
draw_set_colour(FS_COL_ACCENT);
draw_rectangle(_bx, _by, _bx + _bw * clamp(_tick / _total, 0, 1), _by + 14, false);
fs_ui_text(_bx, _by + 22, $"tick {_tick} / {_total}   (beat {floor(_tick / _div) + 1} of {ceil(_total / _div)})", FS_COL_DIM);
if (mouse_check_button_pressed(mb_left) && fs_ui_mouse_in_rect(_bx, _by - 6, _bx + _bw, _by + 20))
{
    fs_check(fluidsynth_player_seek(player, floor(_total * clamp((device_mouse_x_to_gui(0) - _bx) / _bw, 0, 1))), "seek");
}

// One small piano per channel
var _y = 250;
for (var _i = 0; _i < array_length(channels); _i++)
{
    fs_ui_text(24, _y + 18, $"{channel_names[_i]} (ch {channels[_i]})", FS_COL_DIM);
    fs_draw_piano(170, _y, _w - 194, 70, 24, 107, channels[_i]);
    _y += 86;
}
