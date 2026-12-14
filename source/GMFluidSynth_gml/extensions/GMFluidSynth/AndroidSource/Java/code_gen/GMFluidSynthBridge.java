package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMFluidSynthBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMFluidSynth");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMFluidSynth_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMFluidSynth_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__fluidsynth_init(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__fluidsynth_shutdown();
    public static native double __EXT_JNI__fluidsynth_is_initialized();
    public static native String __EXT_JNI__fluidsynth_last_error();
    public static native String __EXT_JNI__fluidsynth_get_version();
    public static native double __EXT_JNI__fluidsynth_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__fluidsynth_device_count();
    public static native String __EXT_JNI__fluidsynth_device_name(double index);
    public static native double __EXT_JNI__fluidsynth_set_gain(double gain);
    public static native double __EXT_JNI__fluidsynth_get_gain();
    public static native double __EXT_JNI__fluidsynth_set_paused(double paused);
    public static native double __EXT_JNI__fluidsynth_set_polyphony(double voices);
    public static native double __EXT_JNI__fluidsynth_set_interpolation(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__fluidsynth_soundfont_load(String path, double reset_presets);
    public static native double __EXT_JNI__fluidsynth_soundfont_load_async(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__fluidsynth_soundfont_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__fluidsynth_soundfont_unload(double soundfont, double reset_presets);
    public static native double __EXT_JNI__fluidsynth_soundfont_is_valid(double soundfont);
    public static native String __EXT_JNI__fluidsynth_soundfont_get_name(double soundfont);
    public static native double __EXT_JNI__fluidsynth_soundfont_preset_count(double soundfont);
    public static native double __EXT_JNI__fluidsynth_soundfont_get_preset(double soundfont, double index, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__fluidsynth_program_select(double channel, double soundfont, double bank, double program);
    public static native double __EXT_JNI__fluidsynth_program_change(double channel, double program);
    public static native double __EXT_JNI__fluidsynth_bank_select(double channel, double bank);
    public static native double __EXT_JNI__fluidsynth_channel_get_info(double channel, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__fluidsynth_note_on(double channel, double key, double velocity);
    public static native double __EXT_JNI__fluidsynth_note_off(double channel, double key);
    public static native double __EXT_JNI__fluidsynth_key_is_down(double channel, double key);
    public static native double __EXT_JNI__fluidsynth_all_notes_off(double channel);
    public static native double __EXT_JNI__fluidsynth_all_sounds_off(double channel);
    public static native double __EXT_JNI__fluidsynth_cc(double channel, double controller, double value);
    public static native double __EXT_JNI__fluidsynth_get_cc(double channel, double controller);
    public static native double __EXT_JNI__fluidsynth_pitch_bend(double channel, double value);
    public static native double __EXT_JNI__fluidsynth_pitch_wheel_sens(double channel, double semitones);
    public static native double __EXT_JNI__fluidsynth_channel_pressure(double channel, double value);
    public static native double __EXT_JNI__fluidsynth_key_pressure(double channel, double key, double value);
    public static native double __EXT_JNI__fluidsynth_system_reset();
    public static native double __EXT_JNI__fluidsynth_reverb_set_enabled(double enabled);
    public static native double __EXT_JNI__fluidsynth_reverb_set(double room_size, double damping, double width, double level);
    public static native double __EXT_JNI__fluidsynth_chorus_set_enabled(double enabled);
    public static native double __EXT_JNI__fluidsynth_chorus_set(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__fluidsynth_player_load(String path);
    public static native double __EXT_JNI__fluidsynth_player_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__fluidsynth_player_destroy(double player);
    public static native double __EXT_JNI__fluidsynth_player_is_valid(double player);
    public static native double __EXT_JNI__fluidsynth_player_play(double player);
    public static native double __EXT_JNI__fluidsynth_player_stop(double player);
    public static native double __EXT_JNI__fluidsynth_player_get_state(double player, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__fluidsynth_player_set_loop(double player, double count);
    public static native double __EXT_JNI__fluidsynth_player_set_tempo(double player, double multiplier);
    public static native double __EXT_JNI__fluidsynth_player_set_bpm(double player, double bpm);
    public static native double __EXT_JNI__fluidsynth_player_get_bpm(double player);
    public static native double __EXT_JNI__fluidsynth_player_seek(double player, double tick);
    public static native double __EXT_JNI__fluidsynth_player_get_tick(double player);
    public static native double __EXT_JNI__fluidsynth_player_get_total_ticks(double player);
    public static native double __EXT_JNI__fluidsynth_player_get_division(double player);
    public static native double __EXT_JNI__fluidsynth_player_set_end_callback(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__fluidsynth_player_clear_end_callback(double player);
    public static native double __EXT_JNI__fluidsynth_render_midi_to_wav(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__fluidsynth_render_midi_to_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__fluidsynth_render_note_to_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
}