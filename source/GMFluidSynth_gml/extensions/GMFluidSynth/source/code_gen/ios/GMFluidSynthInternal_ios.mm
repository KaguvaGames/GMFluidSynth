// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMFluidSynthInternal_ios.h"
#import "native/GMFluidSynthInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMFluidSynthInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMFluidSynthInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (double)__EXT_NATIVE__fluidsynth_init:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__fluidsynth_init(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_shutdown
{
    return __EXT_NATIVE__fluidsynth_shutdown();
}
- (double)__EXT_NATIVE__fluidsynth_is_initialized
{
    return __EXT_NATIVE__fluidsynth_is_initialized();
}
- (char*)__EXT_NATIVE__fluidsynth_last_error
{
    return __EXT_NATIVE__fluidsynth_last_error();
}
- (char*)__EXT_NATIVE__fluidsynth_get_version
{
    return __EXT_NATIVE__fluidsynth_get_version();
}
- (double)__EXT_NATIVE__fluidsynth_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__fluidsynth_get_stats(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_device_count
{
    return __EXT_NATIVE__fluidsynth_device_count();
}
- (char*)__EXT_NATIVE__fluidsynth_device_name:(double)index
{
    return __EXT_NATIVE__fluidsynth_device_name(index);
}
- (double)__EXT_NATIVE__fluidsynth_set_gain:(double)gain
{
    return __EXT_NATIVE__fluidsynth_set_gain(gain);
}
- (double)__EXT_NATIVE__fluidsynth_get_gain
{
    return __EXT_NATIVE__fluidsynth_get_gain();
}
- (double)__EXT_NATIVE__fluidsynth_set_paused:(double)paused
{
    return __EXT_NATIVE__fluidsynth_set_paused(paused);
}
- (double)__EXT_NATIVE__fluidsynth_set_polyphony:(double)voices
{
    return __EXT_NATIVE__fluidsynth_set_polyphony(voices);
}
- (double)__EXT_NATIVE__fluidsynth_set_interpolation:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__fluidsynth_set_interpolation(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_soundfont_load:(char*)path arg1:(double)reset_presets
{
    return __EXT_NATIVE__fluidsynth_soundfont_load(path, reset_presets);
}
- (double)__EXT_NATIVE__fluidsynth_soundfont_load_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__fluidsynth_soundfont_load_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_soundfont_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__fluidsynth_soundfont_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_soundfont_unload:(double)soundfont arg1:(double)reset_presets
{
    return __EXT_NATIVE__fluidsynth_soundfont_unload(soundfont, reset_presets);
}
- (double)__EXT_NATIVE__fluidsynth_soundfont_is_valid:(double)soundfont
{
    return __EXT_NATIVE__fluidsynth_soundfont_is_valid(soundfont);
}
- (char*)__EXT_NATIVE__fluidsynth_soundfont_get_name:(double)soundfont
{
    return __EXT_NATIVE__fluidsynth_soundfont_get_name(soundfont);
}
- (double)__EXT_NATIVE__fluidsynth_soundfont_preset_count:(double)soundfont
{
    return __EXT_NATIVE__fluidsynth_soundfont_preset_count(soundfont);
}
- (double)__EXT_NATIVE__fluidsynth_soundfont_get_preset:(double)soundfont arg1:(double)index arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__fluidsynth_soundfont_get_preset(soundfont, index, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_program_select:(double)channel arg1:(double)soundfont arg2:(double)bank arg3:(double)program
{
    return __EXT_NATIVE__fluidsynth_program_select(channel, soundfont, bank, program);
}
- (double)__EXT_NATIVE__fluidsynth_program_change:(double)channel arg1:(double)program
{
    return __EXT_NATIVE__fluidsynth_program_change(channel, program);
}
- (double)__EXT_NATIVE__fluidsynth_bank_select:(double)channel arg1:(double)bank
{
    return __EXT_NATIVE__fluidsynth_bank_select(channel, bank);
}
- (double)__EXT_NATIVE__fluidsynth_channel_get_info:(double)channel arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__fluidsynth_channel_get_info(channel, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_note_on:(double)channel arg1:(double)key arg2:(double)velocity
{
    return __EXT_NATIVE__fluidsynth_note_on(channel, key, velocity);
}
- (double)__EXT_NATIVE__fluidsynth_note_off:(double)channel arg1:(double)key
{
    return __EXT_NATIVE__fluidsynth_note_off(channel, key);
}
- (double)__EXT_NATIVE__fluidsynth_key_is_down:(double)channel arg1:(double)key
{
    return __EXT_NATIVE__fluidsynth_key_is_down(channel, key);
}
- (double)__EXT_NATIVE__fluidsynth_all_notes_off:(double)channel
{
    return __EXT_NATIVE__fluidsynth_all_notes_off(channel);
}
- (double)__EXT_NATIVE__fluidsynth_all_sounds_off:(double)channel
{
    return __EXT_NATIVE__fluidsynth_all_sounds_off(channel);
}
- (double)__EXT_NATIVE__fluidsynth_cc:(double)channel arg1:(double)controller arg2:(double)value
{
    return __EXT_NATIVE__fluidsynth_cc(channel, controller, value);
}
- (double)__EXT_NATIVE__fluidsynth_get_cc:(double)channel arg1:(double)controller
{
    return __EXT_NATIVE__fluidsynth_get_cc(channel, controller);
}
- (double)__EXT_NATIVE__fluidsynth_pitch_bend:(double)channel arg1:(double)value
{
    return __EXT_NATIVE__fluidsynth_pitch_bend(channel, value);
}
- (double)__EXT_NATIVE__fluidsynth_pitch_wheel_sens:(double)channel arg1:(double)semitones
{
    return __EXT_NATIVE__fluidsynth_pitch_wheel_sens(channel, semitones);
}
- (double)__EXT_NATIVE__fluidsynth_channel_pressure:(double)channel arg1:(double)value
{
    return __EXT_NATIVE__fluidsynth_channel_pressure(channel, value);
}
- (double)__EXT_NATIVE__fluidsynth_key_pressure:(double)channel arg1:(double)key arg2:(double)value
{
    return __EXT_NATIVE__fluidsynth_key_pressure(channel, key, value);
}
- (double)__EXT_NATIVE__fluidsynth_system_reset
{
    return __EXT_NATIVE__fluidsynth_system_reset();
}
- (double)__EXT_NATIVE__fluidsynth_reverb_set_enabled:(double)enabled
{
    return __EXT_NATIVE__fluidsynth_reverb_set_enabled(enabled);
}
- (double)__EXT_NATIVE__fluidsynth_reverb_set:(double)room_size arg1:(double)damping arg2:(double)width arg3:(double)level
{
    return __EXT_NATIVE__fluidsynth_reverb_set(room_size, damping, width, level);
}
- (double)__EXT_NATIVE__fluidsynth_chorus_set_enabled:(double)enabled
{
    return __EXT_NATIVE__fluidsynth_chorus_set_enabled(enabled);
}
- (double)__EXT_NATIVE__fluidsynth_chorus_set:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__fluidsynth_chorus_set(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_player_load:(char*)path
{
    return __EXT_NATIVE__fluidsynth_player_load(path);
}
- (double)__EXT_NATIVE__fluidsynth_player_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__fluidsynth_player_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_player_destroy:(double)player
{
    return __EXT_NATIVE__fluidsynth_player_destroy(player);
}
- (double)__EXT_NATIVE__fluidsynth_player_is_valid:(double)player
{
    return __EXT_NATIVE__fluidsynth_player_is_valid(player);
}
- (double)__EXT_NATIVE__fluidsynth_player_play:(double)player
{
    return __EXT_NATIVE__fluidsynth_player_play(player);
}
- (double)__EXT_NATIVE__fluidsynth_player_stop:(double)player
{
    return __EXT_NATIVE__fluidsynth_player_stop(player);
}
- (double)__EXT_NATIVE__fluidsynth_player_get_state:(double)player arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__fluidsynth_player_get_state(player, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_player_set_loop:(double)player arg1:(double)count
{
    return __EXT_NATIVE__fluidsynth_player_set_loop(player, count);
}
- (double)__EXT_NATIVE__fluidsynth_player_set_tempo:(double)player arg1:(double)multiplier
{
    return __EXT_NATIVE__fluidsynth_player_set_tempo(player, multiplier);
}
- (double)__EXT_NATIVE__fluidsynth_player_set_bpm:(double)player arg1:(double)bpm
{
    return __EXT_NATIVE__fluidsynth_player_set_bpm(player, bpm);
}
- (double)__EXT_NATIVE__fluidsynth_player_get_bpm:(double)player
{
    return __EXT_NATIVE__fluidsynth_player_get_bpm(player);
}
- (double)__EXT_NATIVE__fluidsynth_player_seek:(double)player arg1:(double)tick
{
    return __EXT_NATIVE__fluidsynth_player_seek(player, tick);
}
- (double)__EXT_NATIVE__fluidsynth_player_get_tick:(double)player
{
    return __EXT_NATIVE__fluidsynth_player_get_tick(player);
}
- (double)__EXT_NATIVE__fluidsynth_player_get_total_ticks:(double)player
{
    return __EXT_NATIVE__fluidsynth_player_get_total_ticks(player);
}
- (double)__EXT_NATIVE__fluidsynth_player_get_division:(double)player
{
    return __EXT_NATIVE__fluidsynth_player_get_division(player);
}
- (double)__EXT_NATIVE__fluidsynth_player_set_end_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__fluidsynth_player_set_end_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_player_clear_end_callback:(double)player
{
    return __EXT_NATIVE__fluidsynth_player_clear_end_callback(player);
}
- (double)__EXT_NATIVE__fluidsynth_render_midi_to_wav:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__fluidsynth_render_midi_to_wav(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_render_midi_to_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__fluidsynth_render_midi_to_buffer(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__fluidsynth_render_note_to_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__fluidsynth_render_note_to_buffer(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__GMFluidSynth_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMFluidSynth_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMFluidSynth_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMFluidSynth_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

