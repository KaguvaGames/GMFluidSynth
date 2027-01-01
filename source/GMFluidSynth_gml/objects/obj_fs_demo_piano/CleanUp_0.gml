if (player > 0) fluidsynth_player_destroy(player);
fluidsynth_all_notes_off(-1);
if (hall) fluidsynth_reverb_set(0.2, 0, 0.5, 0.9);
for (var _c = 0; _c < 2; _c++) { fluidsynth_program_change(_c, 0); fluidsynth_cc(_c, 7, 100); fluidsynth_cc(_c, 91, 40); }
if (!is_undefined(concert)) concert.free();
fluidsynth_set_gain(gain_before);
