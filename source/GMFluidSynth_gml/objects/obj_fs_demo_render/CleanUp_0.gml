audio_stop_all();
free_sound(wav_sound, wav_buffer);
free_sound(clip_sound, clip_buffer);
for (var _i = 0; _i < array_length(note_sounds); _i++) free_sound(note_sounds[_i][0], note_sounds[_i][1]);
