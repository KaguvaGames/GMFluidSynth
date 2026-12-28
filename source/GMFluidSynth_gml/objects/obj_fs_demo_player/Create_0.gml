/// MIDI player: one song, transport controls, a piano per channel
songs = [["Mountain King", "fs_demo_band.mid", ["Strings", "Organ", "Bass", "Xylophone", "Drums"], 0.55], ["Synthesizers", "fs_demo_song.mid", ["Lead", "Pad", "Bass", "Bells", "Drums"], 0.2]];
song = global.fs_autotest ? 1 : 0;
player = fs_check(fs_demo_load_player_buffer(songs[song][1]), "player_load_buffer");
gain_before = fluidsynth_get_gain();
fluidsynth_set_gain(songs[song][3]);
looping = true;
tempo = 1;
end_count = 0;
t = 0;
fluidsynth_player_set_loop(player, -1);
count_end = function(_player) { end_count++; };
fluidsynth_player_set_end_callback(player, count_end);
open_song = function(_i)
{
    song = _i;
    fluidsynth_player_destroy(player);
    player = fs_check(fs_demo_load_player_buffer(songs[_i][1]), "player_load_buffer");
    channel_names = songs[_i][2];
    fluidsynth_set_gain(songs[_i][3]);
    fluidsynth_player_set_loop(player, looping ? -1 : 1);
    fluidsynth_player_set_end_callback(player, count_end);
    fluidsynth_player_set_tempo(player, tempo);
    fluidsynth_player_play(player);
};
channels = [0, 1, 2, 3, 9];
channel_names = songs[song][2];

// Autotest: a short second song for the end callback
jingle = -1;
jingle_ends = 0;
ticks_before = 0;
