/// The band: five robots play a MIDI file. Tap one to silence it, change its instrument, change the tempo
var _b = buffer_load("fs_demo_band.mid");
band = new FsBand(fs_midi_read(_b));
player = fs_check(fluidsynth_player_load_buffer(_b, 0, buffer_get_size(_b)), "player_load_buffer");
buffer_delete(_b);
fluidsynth_player_set_loop(player, -1);
gain_before = fluidsynth_get_gain();
fluidsynth_set_gain(0.55);
tempo = 1;
t = 0;
wide = 0;                               // how many pixels wide the stage is drawn; 0: not measured yet
beat = -2;                              // two beats of silence first
names = ["Strings", "Organ", "Bass", "Xylophone", "Drums"];
// instruments that suit each robot, by their number in the orchestra (the drums: drum kits; the electric ones come from Vintage Dreams)
choices = [[48, 45, 73, 60, 46], [19, 0, 48, 4, 60], [32, 45, 47, 0, 60], [13, 8, 46, 0, 4], [0, 5, 2, 3, 4]];
chosen = [0, 0, 0, 0, 0];
set_up_again = false;                   // the song sets its instruments at its first tick: ours come after that

/// The player's choices, sent to the synth
send_choices = function()
{
    for (var _i = 0; _i < FsRobot.Count; _i++)
    {
        var _ch = FsBand.channels[_i];
        if (chosen[_i] > 0) fluidsynth_program_change(_ch, choices[_i][chosen[_i]]);
        if (band.quiet[_i]) fluidsynth_cc(_ch, 7, 0);
    }
};
volumes = [124, 104, 84, 127, 90];       // the same as in the song
silence = function(_who, _quiet)
{
    band.quiet[_who] = _quiet;
    fluidsynth_cc(FsBand.channels[_who], 7, _quiet ? 0 : volumes[_who]);
};

asked = 0;                              // for the self-test
right = 0;
film = global.fs_show == "band" ? new FsBandFilm(band) : undefined;
if (!is_undefined(film))
{
    // the film's sound: the same file, rendered at once instead of played
    directory_create("show");
    var _o = new FluidSynthRenderOptions();
    _o.gain = 0.55;
    _o.tail_seconds = 3;
    fluidsynth_render_midi_to_wav(fs_demo_datafile_path("fs_demo_band.mid"), game_save_id + "show/sound.wav", _o, function(_r) { show_debug_message("film sound: " + json_stringify(_r)); });
}
