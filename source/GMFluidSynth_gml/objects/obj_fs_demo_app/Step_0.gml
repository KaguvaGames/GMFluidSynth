if (is_struct(clips)) exit;
if (keyboard_check_pressed(vk_escape))
{
    if (room != rm_fs_menu) room_goto(rm_fs_menu);
    else game_end();
}

if (global.fs_ok && --stats_timer <= 0)
{
    stats = fluidsynth_get_stats();
    stats_timer = 10;
}

if (global.fs_autotest && --autotest_timer <= 0)
{
    if (autotest_index >= 0)
    {
        var _name = room_get_name(room);
        screen_save(game_save_id + "gmfluidsynth_autotest_" + _name + ".png");
        var _s = fluidsynth_get_stats();
        fs_autotest_log($"{_name}: voices={_s.voices} soundfonts={_s.soundfonts} players={_s.players_playing}/{_s.players} dsp={_s.dsp_load} peak={_s.peak} underruns={_s.underruns} message='{global.fs_last_message}'");
    }
    autotest_index++;
    if (autotest_index < array_length(autotest_rooms))
    {
        room_goto(autotest_rooms[autotest_index]);
        autotest_timer = autotest_frames[autotest_index];
    }
    else
    {
        fs_autotest_log($"done pass={global.fs_pass} fail={global.fs_fail}");
        global.fs_autotest = false;   // game_end() does not close an iOS app: report once, then stay as the demo
        game_end();
    }
}
