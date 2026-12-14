/**
 * @function_partial fluidsynth_init
 * @param {Struct.FluidSynthSettings} [settings]
 * @returns {Enum.FluidSynthError}
 * @function_end
 */

/**
 * @function_partial fluidsynth_shutdown
 * @function_end
 */

/**
 * @function_partial fluidsynth_is_initialized
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial fluidsynth_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial fluidsynth_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial fluidsynth_get_stats
 * @returns {Struct.FluidSynthStats}
 * @function_end
 */

/**
 * @function_partial fluidsynth_device_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_device_name
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial fluidsynth_set_gain
 * @param {Real} gain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_get_gain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_set_paused
 * @param {Bool} paused
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_set_polyphony
 * @param {Real} voices
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_set_interpolation
 * @param {Real} channel
 * @param {Enum.FluidSynthInterpolation} method
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_soundfont_load
 * @param {String} path
 * @param {Bool} reset_presets
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_soundfont_load_async
 * @param {String} path
 * @param {Bool} reset_presets
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_soundfont_load_buffer
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Bool} reset_presets
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_soundfont_unload
 * @param {Real} soundfont
 * @param {Bool} reset_presets
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_soundfont_is_valid
 * @param {Real} soundfont
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial fluidsynth_soundfont_get_name
 * @param {Real} soundfont
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial fluidsynth_soundfont_preset_count
 * @param {Real} soundfont
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_soundfont_get_preset
 * @param {Real} soundfont
 * @param {Real} index
 * @returns {Struct.FluidSynthPreset}
 * @function_end
 */

/**
 * @function_partial fluidsynth_program_select
 * @param {Real} channel
 * @param {Real} soundfont
 * @param {Real} bank
 * @param {Real} program
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_program_change
 * @param {Real} channel
 * @param {Real} program
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_bank_select
 * @param {Real} channel
 * @param {Real} bank
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_channel_get_info
 * @param {Real} channel
 * @returns {Struct.FluidSynthChannelInfo}
 * @function_end
 */

/**
 * @function_partial fluidsynth_note_on
 * @param {Real} channel
 * @param {Real} key
 * @param {Real} velocity
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_note_off
 * @param {Real} channel
 * @param {Real} key
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_key_is_down
 * @param {Real} channel
 * @param {Real} key
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial fluidsynth_all_notes_off
 * @param {Real} channel
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_all_sounds_off
 * @param {Real} channel
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_cc
 * @param {Real} channel
 * @param {Real} controller
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_get_cc
 * @param {Real} channel
 * @param {Real} controller
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_pitch_bend
 * @param {Real} channel
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_pitch_wheel_sens
 * @param {Real} channel
 * @param {Real} semitones
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_channel_pressure
 * @param {Real} channel
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_key_pressure
 * @param {Real} channel
 * @param {Real} key
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_system_reset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_reverb_set_enabled
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_reverb_set
 * @param {Real} room_size
 * @param {Real} damping
 * @param {Real} width
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_chorus_set_enabled
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_chorus_set
 * @param {Real} voices
 * @param {Real} level
 * @param {Real} speed
 * @param {Real} depth
 * @param {Enum.FluidSynthChorusType} type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_load
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_load_buffer
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_destroy
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_is_valid
 * @param {Real} player
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_play
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_stop
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_get_state
 * @param {Real} player
 * @returns {Enum.FluidSynthPlayerState}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_set_loop
 * @param {Real} player
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_set_tempo
 * @param {Real} player
 * @param {Real} multiplier
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_set_bpm
 * @param {Real} player
 * @param {Real} bpm
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_get_bpm
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_seek
 * @param {Real} player
 * @param {Real} tick
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_get_tick
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_get_total_ticks
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_get_division
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_set_end_callback
 * @param {Real} player
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_player_clear_end_callback
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_render_midi_to_wav
 * @param {String} midi_path
 * @param {String} wav_path
 * @param {Struct.FluidSynthRenderOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial fluidsynth_render_midi_to_buffer
 * @param {String} midi_path
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Enum.FluidSynthSampleFormat} format
 * @param {Struct.FluidSynthRenderOptions} [options]
 * @returns {Struct.FluidSynthRenderResult}
 * @function_end
 */

/**
 * @function_partial fluidsynth_render_note_to_buffer
 * @param {Real} bank
 * @param {Real} program
 * @param {Real} key
 * @param {Real} velocity
 * @param {Real} hold_seconds
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Enum.FluidSynthSampleFormat} format
 * @param {Struct.FluidSynthRenderOptions} [options]
 * @returns {Struct.FluidSynthRenderResult}
 * @function_end
 */

/**
 * @struct_partial FluidSynthSettings
 * @member {Real} [sample_rate]
 * @member {Real} [buffer_frames]
 * @member {Real} [polyphony]
 * @member {Real} [device]
 * @member {Real} [gain]
 * @member {Bool} [reverb]
 * @member {Bool} [chorus]
 * @member {Real} [cpu_cores]
 * @struct_end
 */

/**
 * @struct_partial FluidSynthStats
 * @member {Real} sample_rate
 * @member {Real} buffer_frames
 * @member {Real} voices
 * @member {Real} polyphony
 * @member {Real} soundfonts
 * @member {Real} players
 * @member {Real} players_playing
 * @member {Real} dsp_load
 * @member {Real} peak
 * @member {Real} underruns
 * @member {Real} latency_ms
 * @member {Real} frames_rendered
 * @struct_end
 */

/**
 * @struct_partial FluidSynthPreset
 * @member {Real} bank
 * @member {Real} program
 * @member {String} name
 * @struct_end
 */

/**
 * @struct_partial FluidSynthChannelInfo
 * @member {Real} soundfont
 * @member {Real} bank
 * @member {Real} program
 * @member {String} name
 * @struct_end
 */

/**
 * @struct_partial FluidSynthRenderOptions
 * @member {Real} [sample_rate]
 * @member {Real} [gain]
 * @member {Bool} [reverb]
 * @member {Bool} [chorus]
 * @member {Real} [tail_seconds]
 * @member {Real} [max_seconds]
 * @member {Real} [loops]
 * @member {Bool} [float_wav]
 * @struct_end
 */

/**
 * @struct_partial FluidSynthRenderResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {String} path
 * @member {Real} frames
 * @member {Real} bytes
 * @member {Real} sample_rate
 * @member {Real} seconds
 * @member {Real} peak
 * @member {Real} rms
 * @struct_end
 */

/**
 * @enum_partial FluidSynthError
 * @member Ok
 * @member NotInitialized
 * @member AlreadyInitialized
 * @member DeviceFailed
 * @member SynthFailed
 * @member InvalidHandle
 * @member FileNotFound
 * @member LoadFailed
 * @member InvalidArgument
 * @member Unsupported
 * @member Busy
 * @member BufferTooSmall
 * @member WriteFailed
 * @enum_end
 */

/**
 * @enum_partial FluidSynthPlayerState
 * @member Ready
 * @member Playing
 * @member Stopping
 * @member Done
 * @enum_end
 */

/**
 * @enum_partial FluidSynthChorusType
 * @member Sine
 * @member Triangle
 * @enum_end
 */

/**
 * @enum_partial FluidSynthInterpolation
 * @member None
 * @member Linear
 * @member FourthOrder
 * @member SeventhOrder
 * @enum_end
 */

/**
 * @enum_partial FluidSynthSampleFormat
 * @member S16
 * @member F32
 * @enum_end
 */

