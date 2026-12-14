/// MIDI player: one song, transport controls, a piano per channel
player = fs_check(fs_demo_load_player_buffer("fs_demo_song.mid"), "player_load_buffer");
looping = true;
tempo = 1;
end_count = 0;
t = 0;
fluidsynth_player_set_loop(player, -1);
fluidsynth_player_set_end_callback(player, function(_player)
{
    end_count++;
});
channels = [0, 1, 2, 3, 9];
channel_names = ["Lead", "Pad", "Bass", "Bells", "Drums"];

// Autotest: a short second song for the end callback
jingle = -1;
jingle_ends = 0;
ticks_before = 0;
