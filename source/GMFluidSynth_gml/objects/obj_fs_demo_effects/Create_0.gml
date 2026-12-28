/// Reverb & chorus: the built-in effects on a looping arpeggio (live notes on channel 4)
channel = 4;
if (fs_orchestra_ready()) fs_check(fluidsynth_program_select(channel, global.fs_orchestra, 0, 46), "program_select");   // a harp
else fs_check(fluidsynth_program_select(channel, global.fs_sf2 > 0 ? global.fs_sf2 : global.fs_sf3, 0, 119), "program_select");   // Delicate Bells
fluidsynth_cc(channel, 91, 127);   // full reverb send for this channel
fluidsynth_cc(channel, 93, 100);   // chorus send

reverb_on = true;
room_size = 0.6; damping = 0.3; width = 50; level = 0.8;
chorus_on = true;
chorus_voices = 3; chorus_level = 2; chorus_speed = 0.4; chorus_depth = 8; chorus_tri = false;
gain = fluidsynth_get_gain();
gain_start = gain;
fluidsynth_reverb_set_enabled(true);
fluidsynth_chorus_set_enabled(true);
fluidsynth_reverb_set(room_size, damping, width, level);
fluidsynth_chorus_set(chorus_voices, chorus_level, chorus_speed, chorus_depth, FluidSynthChorusType.Sine);

arp = [60, 64, 67, 72, 76, 72, 67, 64];
arp_index = 0;
arp_timer = 0;
last_key = -1;
playing = true;
t = 0;
