t++;
if (!is_undefined(film)) { if (!film.step()) game_end(); exit; }

var _dt = min(delta_time / 1000000, 0.1);
if (fluidsynth_player_get_state(player) == FluidSynthPlayerState.Playing)
{
    // the tick moves in small jumps, one for each block of sound: glide between them
    var _real = fluidsynth_player_get_tick(player) / band.song.division, _bpm = fluidsynth_player_get_bpm(player);
    if (_real < beat - 4) { beat = _real; set_up_again = true; }    // from the start again
    beat += _dt * _bpm / 60;
    beat += (_real - beat) * (abs(_real - beat) > 1 ? 1 : min(1, _dt * 8));
    if (set_up_again && _real > 0.05) { send_choices(); set_up_again = false; }
}
else if (beat < 0 && fs_orchestra_ready())
{
    beat += _dt * 2;
    if (beat >= 0) { beat = 0; fluidsynth_player_play(player); set_up_again = true; }
}
band.step(beat, _dt);
band.eye = [0.55 * sin(band.clock * 0.21), 2.05 + 0.12 * sin(band.clock * 0.17), 8.3, 2.2];
if (keyboard_check_pressed(vk_space))
{
    if (fluidsynth_player_get_state(player) == FluidSynthPlayerState.Playing) fluidsynth_player_stop(player);
    else fluidsynth_player_play(player);
}

if (!global.fs_autotest) exit;
var _song = band.song;
if (t == 2)
{
    began = current_time;   // a slow computer reaches the end of the song before the last check, and it starts again
    fs_test("band: every robot has notes", array_length(_song.notes[0]) > 100 && array_length(_song.notes[1]) > 100 && array_length(_song.notes[2]) > 100
        && array_length(_song.notes[3]) > 100 && array_length(_song.notes[9]) > 100);
    fs_test("band: the reader and the extension agree on the length", abs(_song.beats - fluidsynth_player_get_total_ticks(player) / fluidsynth_player_get_division(player)) < 0.01,
        $"{_song.beats} beats");
    fs_test("band: the reader found the tempo changes", array_length(_song.tempos) == 54 && abs(_song.tempos[0][1] - 112) < 0.1, array_length(_song.tempos));
    beat = 0;
    fs_test("band: seek before the first play", fluidsynth_player_seek(player, 68 * _song.division) == FluidSynthError.Ok, fluidsynth_last_error());   // where everybody plays
    fluidsynth_player_play(player);
}
if (t > 40 && t < 160)
{
    // what the reader says should sound now, does sound (keys held for a while, away from their edges)
    var _tick = fluidsynth_player_get_tick(player) / _song.division, _n = _song.notes[1];
    for (var _i = 0; _i < array_length(_n); _i++)
        if (_n[_i].at < _tick - 0.12 && _n[_i].to > _tick + 0.12) { asked++; if (fluidsynth_key_is_down(1, _n[_i].key)) right++; }
}
if (t == 160)
{
    fs_test("band: the notes that should sound do", asked > 3 && right >= asked - 1, $"{right} of {asked}");
    silence(FsRobot.Bass, true);
    fs_test("band: a silenced robot", fluidsynth_get_cc(2, 7) == 0);
}
if (t == 200) { silence(FsRobot.Bass, false); fs_test("band: and playing again", fluidsynth_get_cc(2, 7) == volumes[FsRobot.Bass]); }
if (t == 205)
{
    fs_test("band: the picture follows the song", (beat > 68 || current_time - began > 12000) && abs(beat - fluidsynth_player_get_tick(player) / _song.division) < 0.5, beat);
    var _s = fluidsynth_get_stats();
    fs_test("band: not louder than full", _s.peak <= 1, _s.peak);
}
