t++;
if (keyboard_check_pressed(vk_space))
{
    if (fluidsynth_player_get_state(player) == FluidSynthPlayerState.Playing) fluidsynth_player_stop(player);
    else fluidsynth_player_play(player);
}

if (!global.fs_autotest) exit;

// Autotest: transport, position, tempo, seek, keys, end callback, a second player from a file path
if (t == 2)
{
    fs_test("player loaded from a buffer", player > 0, fluidsynth_last_error());
    fs_test("player state Ready before play", fluidsynth_player_get_state(player) == FluidSynthPlayerState.Ready);
    fs_test("division and length known before play", fluidsynth_player_get_division(player) == 480 && fluidsynth_player_get_total_ticks(player) > 20000,
            $"division={fluidsynth_player_get_division(player)} ticks={fluidsynth_player_get_total_ticks(player)}");
    fs_test("player_play", fluidsynth_player_play(player) == FluidSynthError.Ok);
}
if (t == 70)
{
    var _tick = fluidsynth_player_get_tick(player);
    fs_test("playing: state Playing and the tick advances", fluidsynth_player_get_state(player) == FluidSynthPlayerState.Playing && _tick > 0, $"tick={_tick}");
    var _any = false;
    for (var _c = 0; _c < array_length(channels); _c++) for (var _k = 24; _k < 108; _k++) if (fluidsynth_key_is_down(channels[_c], _k)) _any = true;
    fs_test("the song's notes light keys", _any);
    var _bpm = fluidsynth_player_get_bpm(player);
    fs_test("bpm is the song's 112", abs(_bpm - 112) < 1, _bpm);
    fluidsynth_player_set_tempo(player, 2);
    ticks_before = _tick;
}
if (t == 80)
{
    var _bpm = fluidsynth_player_get_bpm(player);
    fs_test("tempo x2 doubles the bpm", abs(_bpm - 224) < 2, _bpm);
    fluidsynth_player_set_tempo(player, 1);
    fluidsynth_player_set_bpm(player, 60);
}
if (t == 90)
{
    fs_test("set_bpm forces a tempo", abs(fluidsynth_player_get_bpm(player) - 60) < 1, fluidsynth_player_get_bpm(player));
    fluidsynth_player_set_bpm(player, 0);
    var _half = fluidsynth_player_get_total_ticks(player) div 2;
    fs_test("seek", fluidsynth_player_seek(player, _half) == FluidSynthError.Ok, fluidsynth_last_error());
    ticks_before = _half;
}
if (t == 110)
{
    var _tick = fluidsynth_player_get_tick(player);
    fs_test("seek moved the position", _tick >= ticks_before, $"tick={_tick} target={ticks_before}");
    fluidsynth_player_stop(player);
}
if (t == 120)
{
    fs_test("stop: state Ready (paused)", fluidsynth_player_get_state(player) == FluidSynthPlayerState.Ready);
    var _tick = fluidsynth_player_get_tick(player);
    fs_test("stop keeps the position", _tick >= ticks_before, _tick);
    var _released = true;
    for (var _k = 0; _k < 128; _k++) if (fluidsynth_key_is_down(0, _k)) _released = false;
    fs_test("stop releases the song's keys", _released);
    fs_test("seek outside the song is refused", fluidsynth_player_seek(player, 100000000) == FluidSynthError.InvalidArgument);
    fs_test("bad player handle is InvalidHandle", fluidsynth_player_play(12345) == FluidSynthError.InvalidHandle);
    global.fs_last_message = "";
    fluidsynth_player_play(player);

    // Second player from a file path, plays once, end callback
    jingle = fluidsynth_player_load(fs_demo_datafile_path("fs_demo_jingle.mid"));
    fs_test("player loaded from a file", jingle > 0, fluidsynth_last_error());
    fluidsynth_player_set_end_callback(jingle, function(_p) { jingle_ends++; jingle_last = _p; });
    jingle_last = -1;
    fluidsynth_player_set_loop(jingle, 2);   // ~1.4 s twice: a callback after each pass, then Done
    fluidsynth_player_play(jingle);
}
if (t == 390)   // the jingle (~1.3 s) has played twice
{
    fs_test("end callback ran after each of the 2 loops, with the player handle", jingle_ends == 2 && jingle_last == jingle, $"ends={jingle_ends} arg={jingle_last}");
    fs_test("ended player: state Done", fluidsynth_player_get_state(jingle) == FluidSynthPlayerState.Done);
    fluidsynth_player_play(jingle);   // plays again from the start
}
if (t == 400)
{
    fs_test("Done player plays again", fluidsynth_player_get_state(jingle) == FluidSynthPlayerState.Playing);
    fs_test("player_destroy", fluidsynth_player_destroy(jingle) == FluidSynthError.Ok && !fluidsynth_player_is_valid(jingle));
    jingle = -1;
}
