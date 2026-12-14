window_set_caption("GMFluidSynth demo");
pages = [
    ["Keyboard",          rm_fs_keyboard,   "Play a SoundFont live: mouse or keys A..K, presets, velocity, pitch bend, mod wheel, sustain."],
    ["MIDI player",       rm_fs_player,     "Play a .mid file: play / stop, loop, tempo, seek, end callback, keys lit per channel."],
    ["Reverb & chorus",   rm_fs_effects,    "The built-in effects and the master gain, on a looping arpeggio."],
    ["SoundFonts",        rm_fs_soundfonts, "Load .sf2 / .sf3 (file, buffer, async), unload, browse presets, what each channel plays."],
    ["Render",            rm_fs_render,     "Render MIDI to a WAV file or a buffer, and notes to buffers: GameMaker buffer sounds."],
];
