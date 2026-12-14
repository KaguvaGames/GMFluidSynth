package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMFluidSynthBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMFluidSynthInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMFluidSynth_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMFluidSynth_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMFluidSynth_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMFluidSynth_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_init(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__fluidsynth_init(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_shutdown()
    {
        return __EXT_JNI__fluidsynth_shutdown();
    }
    public double __EXT_NATIVE__fluidsynth_is_initialized()
    {
        return __EXT_JNI__fluidsynth_is_initialized();
    }
    public String __EXT_NATIVE__fluidsynth_last_error()
    {
        return __EXT_JNI__fluidsynth_last_error();
    }
    public String __EXT_NATIVE__fluidsynth_get_version()
    {
        return __EXT_JNI__fluidsynth_get_version();
    }
    public double __EXT_NATIVE__fluidsynth_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__fluidsynth_get_stats(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_device_count()
    {
        return __EXT_JNI__fluidsynth_device_count();
    }
    public String __EXT_NATIVE__fluidsynth_device_name(double index)
    {
        return __EXT_JNI__fluidsynth_device_name(index);
    }
    public double __EXT_NATIVE__fluidsynth_set_gain(double gain)
    {
        return __EXT_JNI__fluidsynth_set_gain(gain);
    }
    public double __EXT_NATIVE__fluidsynth_get_gain()
    {
        return __EXT_JNI__fluidsynth_get_gain();
    }
    public double __EXT_NATIVE__fluidsynth_set_paused(double paused)
    {
        return __EXT_JNI__fluidsynth_set_paused(paused);
    }
    public double __EXT_NATIVE__fluidsynth_set_polyphony(double voices)
    {
        return __EXT_JNI__fluidsynth_set_polyphony(voices);
    }
    public double __EXT_NATIVE__fluidsynth_set_interpolation(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__fluidsynth_set_interpolation(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_soundfont_load(String path, double reset_presets)
    {
        return __EXT_JNI__fluidsynth_soundfont_load(path, reset_presets);
    }
    public double __EXT_NATIVE__fluidsynth_soundfont_load_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__fluidsynth_soundfont_load_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_soundfont_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__fluidsynth_soundfont_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_soundfont_unload(double soundfont, double reset_presets)
    {
        return __EXT_JNI__fluidsynth_soundfont_unload(soundfont, reset_presets);
    }
    public double __EXT_NATIVE__fluidsynth_soundfont_is_valid(double soundfont)
    {
        return __EXT_JNI__fluidsynth_soundfont_is_valid(soundfont);
    }
    public String __EXT_NATIVE__fluidsynth_soundfont_get_name(double soundfont)
    {
        return __EXT_JNI__fluidsynth_soundfont_get_name(soundfont);
    }
    public double __EXT_NATIVE__fluidsynth_soundfont_preset_count(double soundfont)
    {
        return __EXT_JNI__fluidsynth_soundfont_preset_count(soundfont);
    }
    public double __EXT_NATIVE__fluidsynth_soundfont_get_preset(double soundfont, double index, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__fluidsynth_soundfont_get_preset(soundfont, index, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_program_select(double channel, double soundfont, double bank, double program)
    {
        return __EXT_JNI__fluidsynth_program_select(channel, soundfont, bank, program);
    }
    public double __EXT_NATIVE__fluidsynth_program_change(double channel, double program)
    {
        return __EXT_JNI__fluidsynth_program_change(channel, program);
    }
    public double __EXT_NATIVE__fluidsynth_bank_select(double channel, double bank)
    {
        return __EXT_JNI__fluidsynth_bank_select(channel, bank);
    }
    public double __EXT_NATIVE__fluidsynth_channel_get_info(double channel, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__fluidsynth_channel_get_info(channel, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_note_on(double channel, double key, double velocity)
    {
        return __EXT_JNI__fluidsynth_note_on(channel, key, velocity);
    }
    public double __EXT_NATIVE__fluidsynth_note_off(double channel, double key)
    {
        return __EXT_JNI__fluidsynth_note_off(channel, key);
    }
    public double __EXT_NATIVE__fluidsynth_key_is_down(double channel, double key)
    {
        return __EXT_JNI__fluidsynth_key_is_down(channel, key);
    }
    public double __EXT_NATIVE__fluidsynth_all_notes_off(double channel)
    {
        return __EXT_JNI__fluidsynth_all_notes_off(channel);
    }
    public double __EXT_NATIVE__fluidsynth_all_sounds_off(double channel)
    {
        return __EXT_JNI__fluidsynth_all_sounds_off(channel);
    }
    public double __EXT_NATIVE__fluidsynth_cc(double channel, double controller, double value)
    {
        return __EXT_JNI__fluidsynth_cc(channel, controller, value);
    }
    public double __EXT_NATIVE__fluidsynth_get_cc(double channel, double controller)
    {
        return __EXT_JNI__fluidsynth_get_cc(channel, controller);
    }
    public double __EXT_NATIVE__fluidsynth_pitch_bend(double channel, double value)
    {
        return __EXT_JNI__fluidsynth_pitch_bend(channel, value);
    }
    public double __EXT_NATIVE__fluidsynth_pitch_wheel_sens(double channel, double semitones)
    {
        return __EXT_JNI__fluidsynth_pitch_wheel_sens(channel, semitones);
    }
    public double __EXT_NATIVE__fluidsynth_channel_pressure(double channel, double value)
    {
        return __EXT_JNI__fluidsynth_channel_pressure(channel, value);
    }
    public double __EXT_NATIVE__fluidsynth_key_pressure(double channel, double key, double value)
    {
        return __EXT_JNI__fluidsynth_key_pressure(channel, key, value);
    }
    public double __EXT_NATIVE__fluidsynth_system_reset()
    {
        return __EXT_JNI__fluidsynth_system_reset();
    }
    public double __EXT_NATIVE__fluidsynth_reverb_set_enabled(double enabled)
    {
        return __EXT_JNI__fluidsynth_reverb_set_enabled(enabled);
    }
    public double __EXT_NATIVE__fluidsynth_reverb_set(double room_size, double damping, double width, double level)
    {
        return __EXT_JNI__fluidsynth_reverb_set(room_size, damping, width, level);
    }
    public double __EXT_NATIVE__fluidsynth_chorus_set_enabled(double enabled)
    {
        return __EXT_JNI__fluidsynth_chorus_set_enabled(enabled);
    }
    public double __EXT_NATIVE__fluidsynth_chorus_set(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__fluidsynth_chorus_set(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_player_load(String path)
    {
        return __EXT_JNI__fluidsynth_player_load(path);
    }
    public double __EXT_NATIVE__fluidsynth_player_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__fluidsynth_player_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_player_destroy(double player)
    {
        return __EXT_JNI__fluidsynth_player_destroy(player);
    }
    public double __EXT_NATIVE__fluidsynth_player_is_valid(double player)
    {
        return __EXT_JNI__fluidsynth_player_is_valid(player);
    }
    public double __EXT_NATIVE__fluidsynth_player_play(double player)
    {
        return __EXT_JNI__fluidsynth_player_play(player);
    }
    public double __EXT_NATIVE__fluidsynth_player_stop(double player)
    {
        return __EXT_JNI__fluidsynth_player_stop(player);
    }
    public double __EXT_NATIVE__fluidsynth_player_get_state(double player, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__fluidsynth_player_get_state(player, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_player_set_loop(double player, double count)
    {
        return __EXT_JNI__fluidsynth_player_set_loop(player, count);
    }
    public double __EXT_NATIVE__fluidsynth_player_set_tempo(double player, double multiplier)
    {
        return __EXT_JNI__fluidsynth_player_set_tempo(player, multiplier);
    }
    public double __EXT_NATIVE__fluidsynth_player_set_bpm(double player, double bpm)
    {
        return __EXT_JNI__fluidsynth_player_set_bpm(player, bpm);
    }
    public double __EXT_NATIVE__fluidsynth_player_get_bpm(double player)
    {
        return __EXT_JNI__fluidsynth_player_get_bpm(player);
    }
    public double __EXT_NATIVE__fluidsynth_player_seek(double player, double tick)
    {
        return __EXT_JNI__fluidsynth_player_seek(player, tick);
    }
    public double __EXT_NATIVE__fluidsynth_player_get_tick(double player)
    {
        return __EXT_JNI__fluidsynth_player_get_tick(player);
    }
    public double __EXT_NATIVE__fluidsynth_player_get_total_ticks(double player)
    {
        return __EXT_JNI__fluidsynth_player_get_total_ticks(player);
    }
    public double __EXT_NATIVE__fluidsynth_player_get_division(double player)
    {
        return __EXT_JNI__fluidsynth_player_get_division(player);
    }
    public double __EXT_NATIVE__fluidsynth_player_set_end_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__fluidsynth_player_set_end_callback(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_player_clear_end_callback(double player)
    {
        return __EXT_JNI__fluidsynth_player_clear_end_callback(player);
    }
    public double __EXT_NATIVE__fluidsynth_render_midi_to_wav(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__fluidsynth_render_midi_to_wav(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_render_midi_to_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__fluidsynth_render_midi_to_buffer(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__fluidsynth_render_note_to_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__fluidsynth_render_note_to_buffer(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
}