// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMFluidSynthInternal : NSObject
- (double)__EXT_NATIVE__fluidsynth_init:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_shutdown;
- (double)__EXT_NATIVE__fluidsynth_is_initialized;
- (char*)__EXT_NATIVE__fluidsynth_last_error;
- (char*)__EXT_NATIVE__fluidsynth_get_version;
- (double)__EXT_NATIVE__fluidsynth_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_device_count;
- (char*)__EXT_NATIVE__fluidsynth_device_name:(double)index;
- (double)__EXT_NATIVE__fluidsynth_set_gain:(double)gain;
- (double)__EXT_NATIVE__fluidsynth_get_gain;
- (double)__EXT_NATIVE__fluidsynth_set_paused:(double)paused;
- (double)__EXT_NATIVE__fluidsynth_set_polyphony:(double)voices;
- (double)__EXT_NATIVE__fluidsynth_set_interpolation:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_soundfont_load:(char*)path arg1:(double)reset_presets;
- (double)__EXT_NATIVE__fluidsynth_soundfont_load_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_soundfont_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_soundfont_unload:(double)soundfont arg1:(double)reset_presets;
- (double)__EXT_NATIVE__fluidsynth_soundfont_is_valid:(double)soundfont;
- (char*)__EXT_NATIVE__fluidsynth_soundfont_get_name:(double)soundfont;
- (double)__EXT_NATIVE__fluidsynth_soundfont_preset_count:(double)soundfont;
- (double)__EXT_NATIVE__fluidsynth_soundfont_get_preset:(double)soundfont arg1:(double)index arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_program_select:(double)channel arg1:(double)soundfont arg2:(double)bank arg3:(double)program;
- (double)__EXT_NATIVE__fluidsynth_program_change:(double)channel arg1:(double)program;
- (double)__EXT_NATIVE__fluidsynth_bank_select:(double)channel arg1:(double)bank;
- (double)__EXT_NATIVE__fluidsynth_channel_get_info:(double)channel arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_note_on:(double)channel arg1:(double)key arg2:(double)velocity;
- (double)__EXT_NATIVE__fluidsynth_note_off:(double)channel arg1:(double)key;
- (double)__EXT_NATIVE__fluidsynth_key_is_down:(double)channel arg1:(double)key;
- (double)__EXT_NATIVE__fluidsynth_all_notes_off:(double)channel;
- (double)__EXT_NATIVE__fluidsynth_all_sounds_off:(double)channel;
- (double)__EXT_NATIVE__fluidsynth_cc:(double)channel arg1:(double)controller arg2:(double)value;
- (double)__EXT_NATIVE__fluidsynth_get_cc:(double)channel arg1:(double)controller;
- (double)__EXT_NATIVE__fluidsynth_pitch_bend:(double)channel arg1:(double)value;
- (double)__EXT_NATIVE__fluidsynth_pitch_wheel_sens:(double)channel arg1:(double)semitones;
- (double)__EXT_NATIVE__fluidsynth_channel_pressure:(double)channel arg1:(double)value;
- (double)__EXT_NATIVE__fluidsynth_key_pressure:(double)channel arg1:(double)key arg2:(double)value;
- (double)__EXT_NATIVE__fluidsynth_system_reset;
- (double)__EXT_NATIVE__fluidsynth_reverb_set_enabled:(double)enabled;
- (double)__EXT_NATIVE__fluidsynth_reverb_set:(double)room_size arg1:(double)damping arg2:(double)width arg3:(double)level;
- (double)__EXT_NATIVE__fluidsynth_chorus_set_enabled:(double)enabled;
- (double)__EXT_NATIVE__fluidsynth_chorus_set:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_player_load:(char*)path;
- (double)__EXT_NATIVE__fluidsynth_player_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_player_destroy:(double)player;
- (double)__EXT_NATIVE__fluidsynth_player_is_valid:(double)player;
- (double)__EXT_NATIVE__fluidsynth_player_play:(double)player;
- (double)__EXT_NATIVE__fluidsynth_player_stop:(double)player;
- (double)__EXT_NATIVE__fluidsynth_player_get_state:(double)player arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_player_set_loop:(double)player arg1:(double)count;
- (double)__EXT_NATIVE__fluidsynth_player_set_tempo:(double)player arg1:(double)multiplier;
- (double)__EXT_NATIVE__fluidsynth_player_set_bpm:(double)player arg1:(double)bpm;
- (double)__EXT_NATIVE__fluidsynth_player_get_bpm:(double)player;
- (double)__EXT_NATIVE__fluidsynth_player_seek:(double)player arg1:(double)tick;
- (double)__EXT_NATIVE__fluidsynth_player_get_tick:(double)player;
- (double)__EXT_NATIVE__fluidsynth_player_get_total_ticks:(double)player;
- (double)__EXT_NATIVE__fluidsynth_player_get_division:(double)player;
- (double)__EXT_NATIVE__fluidsynth_player_set_end_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_player_clear_end_callback:(double)player;
- (double)__EXT_NATIVE__fluidsynth_render_midi_to_wav:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_render_midi_to_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__fluidsynth_render_note_to_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMFluidSynth_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMFluidSynth_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

