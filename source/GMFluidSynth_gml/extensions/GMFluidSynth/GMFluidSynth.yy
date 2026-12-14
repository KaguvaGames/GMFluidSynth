{
  "$GMExtension": "",
  "%Name": "GMFluidSynth",
  "androidactivityinject": null,
  "androidclassname": "GMFluidSynth",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMFluidSynth",
  "copyToTargets": 3035426161732616398,
  "description": "SoundFont synthesizer (FluidSynth): SoundFonts, live notes, MIDI file player, offline rendering",
  "exportToGame": true,
  "extensionVersion": "0.1.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMFluidSynth.ext",
      "final": "fluidsynth_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_init",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_init",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_is_initialized",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_is_initialized",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_is_initialized",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__fluidsynth_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__fluidsynth_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_get_stats",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_get_stats",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_get_stats",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_device_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_device_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_device_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_device_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE__fluidsynth_device_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_device_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_set_gain",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} gain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_set_gain",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_set_gain",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_get_gain",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_get_gain",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_get_gain",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_set_paused",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} paused\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_set_paused",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_set_paused",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_set_polyphony",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} voices\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_set_polyphony",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_set_polyphony",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_set_interpolation",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_set_interpolation",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_set_interpolation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_soundfont_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} path\n@param {Real} reset_presets\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_soundfont_load",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_soundfont_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_soundfont_load_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_soundfont_load_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_soundfont_load_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_soundfont_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_soundfont_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_soundfont_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_soundfont_unload",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} soundfont\n@param {Real} reset_presets\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_soundfont_unload",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_soundfont_unload",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_soundfont_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} soundfont\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_soundfont_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_soundfont_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_soundfont_get_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} soundfont\n@returns {String}",
          "externalName": "__EXT_NATIVE__fluidsynth_soundfont_get_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_soundfont_get_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_soundfont_preset_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} soundfont\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_soundfont_preset_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_soundfont_preset_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_soundfont_get_preset",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} soundfont\n@param {Real} index\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_soundfont_get_preset",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_soundfont_get_preset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_program_select",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} soundfont\n@param {Real} bank\n@param {Real} program\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_program_select",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_program_select",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_program_change",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} program\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_program_change",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_program_change",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_bank_select",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} bank\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_bank_select",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_bank_select",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_channel_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_channel_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_channel_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_note_on",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} key\n@param {Real} velocity\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_note_on",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_note_on",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_note_off",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} key\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_note_off",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_note_off",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_key_is_down",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} key\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_key_is_down",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_key_is_down",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_all_notes_off",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_all_notes_off",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_all_notes_off",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_all_sounds_off",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_all_sounds_off",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_all_sounds_off",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_cc",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} controller\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_cc",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_cc",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_get_cc",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} controller\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_get_cc",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_get_cc",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_pitch_bend",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_pitch_bend",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_pitch_bend",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_pitch_wheel_sens",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} semitones\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_pitch_wheel_sens",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_pitch_wheel_sens",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_channel_pressure",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_channel_pressure",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_channel_pressure",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_key_pressure",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} key\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_key_pressure",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_key_pressure",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_system_reset",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_system_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_system_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_reverb_set_enabled",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_reverb_set_enabled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_reverb_set_enabled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_reverb_set",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} room_size\n@param {Real} damping\n@param {Real} width\n@param {Real} level\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_reverb_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_reverb_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_chorus_set_enabled",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_chorus_set_enabled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_chorus_set_enabled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_chorus_set",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_chorus_set",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_chorus_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_load",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_load",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_player_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_player_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_play",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_play",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_play",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_stop",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_player_get_state",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} player\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_get_state",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_player_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_set_loop",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} count\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_set_loop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_set_loop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_set_tempo",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} multiplier\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_set_tempo",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_set_tempo",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_set_bpm",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} bpm\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_set_bpm",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_set_bpm",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_get_bpm",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_get_bpm",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_get_bpm",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_seek",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} tick\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_seek",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_seek",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_get_tick",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_get_tick",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_get_tick",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_get_total_ticks",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_get_total_ticks",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_get_total_ticks",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_get_division",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_get_division",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_get_division",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_player_set_end_callback",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_set_end_callback",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_player_set_end_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "fluidsynth_player_clear_end_callback",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_player_clear_end_callback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "fluidsynth_player_clear_end_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_render_midi_to_wav",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_render_midi_to_wav",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_render_midi_to_wav",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_render_midi_to_buffer",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_render_midi_to_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_render_midi_to_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__fluidsynth_render_note_to_buffer",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__fluidsynth_render_note_to_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__fluidsynth_render_note_to_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMFluidSynth_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMFluidSynth_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMFluidSynth_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMFluidSynth_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMFluidSynth_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMFluidSynth_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMFluidSynth.dll",
          "name": "GMFluidSynth.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMFluidSynth.dylib",
          "name": "libGMFluidSynth.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMFluidSynth.so",
          "name": "libGMFluidSynth.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 64,
      "filename": "libfluidsynth-3.dll",
      "final": "",
      "functions": [],
      "init": "",
      "kind": 1,
      "name": "",
      "origname": "",
      "ProxyFiles": [],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 2,
      "filename": "libfluidsynth.dylib",
      "final": "",
      "functions": [],
      "init": "",
      "kind": 1,
      "name": "",
      "origname": "",
      "ProxyFiles": [],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 128,
      "filename": "libfluidsynth.so",
      "final": "",
      "functions": [],
      "init": "",
      "kind": 1,
      "name": "",
      "origname": "",
      "ProxyFiles": [],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMFluidSynth.xcframework",
      "embed": 0,
      "name": "GMFluidSynth.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "fluidsynth.xcframework",
      "embed": 1,
      "name": "fluidsynth.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "LGPL-2.1 (FluidSynth)",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMFluidSynth",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMFluidSynth",
    "path": "folders/GMFluidSynth.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}