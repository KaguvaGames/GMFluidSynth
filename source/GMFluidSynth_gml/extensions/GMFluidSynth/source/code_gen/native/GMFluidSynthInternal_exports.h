// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMFluidSynth_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMFluidSynth_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT double __EXT_NATIVE__fluidsynth_init(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_shutdown();
GMEXPORT double __EXT_NATIVE__fluidsynth_is_initialized();
GMEXPORT char* __EXT_NATIVE__fluidsynth_last_error();
GMEXPORT char* __EXT_NATIVE__fluidsynth_get_version();
GMEXPORT double __EXT_NATIVE__fluidsynth_get_stats(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_device_count();
GMEXPORT char* __EXT_NATIVE__fluidsynth_device_name(double index);
GMEXPORT double __EXT_NATIVE__fluidsynth_set_gain(double gain);
GMEXPORT double __EXT_NATIVE__fluidsynth_get_gain();
GMEXPORT double __EXT_NATIVE__fluidsynth_set_paused(double paused);
GMEXPORT double __EXT_NATIVE__fluidsynth_set_polyphony(double voices);
GMEXPORT double __EXT_NATIVE__fluidsynth_set_interpolation(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_load(char* path, double reset_presets);
GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_load_async(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_load_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_unload(double soundfont, double reset_presets);
GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_is_valid(double soundfont);
GMEXPORT char* __EXT_NATIVE__fluidsynth_soundfont_get_name(double soundfont);
GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_preset_count(double soundfont);
GMEXPORT double __EXT_NATIVE__fluidsynth_soundfont_get_preset(double soundfont, double index, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_program_select(double channel, double soundfont, double bank, double program);
GMEXPORT double __EXT_NATIVE__fluidsynth_program_change(double channel, double program);
GMEXPORT double __EXT_NATIVE__fluidsynth_bank_select(double channel, double bank);
GMEXPORT double __EXT_NATIVE__fluidsynth_channel_get_info(double channel, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_note_on(double channel, double key, double velocity);
GMEXPORT double __EXT_NATIVE__fluidsynth_note_off(double channel, double key);
GMEXPORT double __EXT_NATIVE__fluidsynth_key_is_down(double channel, double key);
GMEXPORT double __EXT_NATIVE__fluidsynth_all_notes_off(double channel);
GMEXPORT double __EXT_NATIVE__fluidsynth_all_sounds_off(double channel);
GMEXPORT double __EXT_NATIVE__fluidsynth_cc(double channel, double controller, double value);
GMEXPORT double __EXT_NATIVE__fluidsynth_get_cc(double channel, double controller);
GMEXPORT double __EXT_NATIVE__fluidsynth_pitch_bend(double channel, double value);
GMEXPORT double __EXT_NATIVE__fluidsynth_pitch_wheel_sens(double channel, double semitones);
GMEXPORT double __EXT_NATIVE__fluidsynth_channel_pressure(double channel, double value);
GMEXPORT double __EXT_NATIVE__fluidsynth_key_pressure(double channel, double key, double value);
GMEXPORT double __EXT_NATIVE__fluidsynth_system_reset();
GMEXPORT double __EXT_NATIVE__fluidsynth_reverb_set_enabled(double enabled);
GMEXPORT double __EXT_NATIVE__fluidsynth_reverb_set(double room_size, double damping, double width, double level);
GMEXPORT double __EXT_NATIVE__fluidsynth_chorus_set_enabled(double enabled);
GMEXPORT double __EXT_NATIVE__fluidsynth_chorus_set(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_load(char* path);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_load_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_destroy(double player);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_is_valid(double player);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_play(double player);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_stop(double player);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_state(double player, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_set_loop(double player, double count);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_set_tempo(double player, double multiplier);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_set_bpm(double player, double bpm);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_bpm(double player);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_seek(double player, double tick);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_tick(double player);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_total_ticks(double player);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_get_division(double player);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_set_end_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_player_clear_end_callback(double player);
GMEXPORT double __EXT_NATIVE__fluidsynth_render_midi_to_wav(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_render_midi_to_buffer(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__fluidsynth_render_note_to_buffer(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);

