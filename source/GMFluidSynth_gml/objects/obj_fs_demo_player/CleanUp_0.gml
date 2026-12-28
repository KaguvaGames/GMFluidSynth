if (jingle > 0) fluidsynth_player_destroy(jingle);
if (player > 0) fluidsynth_player_destroy(player);   // also releases its notes
fluidsynth_set_gain(gain_before);
