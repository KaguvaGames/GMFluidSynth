if (player > 0) fluidsynth_player_destroy(player);
fluidsynth_all_notes_off(-1);
if (!is_undefined(concert)) concert.free();
fluidsynth_set_gain(gain_before);
