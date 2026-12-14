// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum FluidSynthError
{
    Ok = 0,
    NotInitialized = -1,
    AlreadyInitialized = -2,
    DeviceFailed = -3,
    SynthFailed = -4,
    InvalidHandle = -5,
    FileNotFound = -6,
    LoadFailed = -7,
    InvalidArgument = -8,
    Unsupported = -9,
    Busy = -10,
    BufferTooSmall = -11,
    WriteFailed = -12
}

enum FluidSynthPlayerState
{
    Ready = 0,
    Playing = 1,
    Stopping = 2,
    Done = 3
}

enum FluidSynthChorusType
{
    Sine = 0,
    Triangle = 1
}

enum FluidSynthInterpolation
{
    None = 0,
    Linear = 1,
    FourthOrder = 4,
    SeventhOrder = 7
}

enum FluidSynthSampleFormat
{
    S16 = 0,
    F32 = 1
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.FluidSynthSettings}
 */
function FluidSynthSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4036570486;

    self.sample_rate = undefined;
    self.buffer_frames = undefined;
    self.polyphony = undefined;
    self.device = undefined;
    self.gain = undefined;
    self.reverb = undefined;
    self.chorus = undefined;
    self.cpu_cores = undefined;

}

/**
 * @returns {Struct.FluidSynthStats}
 */
function FluidSynthStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2445928246;

    self.sample_rate = undefined;
    self.buffer_frames = undefined;
    self.voices = undefined;
    self.polyphony = undefined;
    self.soundfonts = undefined;
    self.players = undefined;
    self.players_playing = undefined;
    self.dsp_load = undefined;
    self.peak = undefined;
    self.underruns = undefined;
    self.latency_ms = undefined;
    self.frames_rendered = undefined;

}

/**
 * @returns {Struct.FluidSynthPreset}
 */
function FluidSynthPreset() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 250664204;

    self.bank = undefined;
    self.program = undefined;
    self.name = undefined;

}

/**
 * @returns {Struct.FluidSynthChannelInfo}
 */
function FluidSynthChannelInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1434325626;

    self.soundfont = undefined;
    self.bank = undefined;
    self.program = undefined;
    self.name = undefined;

}

/**
 * @returns {Struct.FluidSynthRenderOptions}
 */
function FluidSynthRenderOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3117126651;

    self.sample_rate = undefined;
    self.gain = undefined;
    self.reverb = undefined;
    self.chorus = undefined;
    self.tail_seconds = undefined;
    self.max_seconds = undefined;
    self.loops = undefined;
    self.float_wav = undefined;

}

/**
 * @returns {Struct.FluidSynthRenderResult}
 */
function FluidSynthRenderResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4173429478;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.path = undefined;
    self.frames = undefined;
    self.bytes = undefined;
    self.sample_rate = undefined;
    self.seconds = undefined;
    self.peak = undefined;
    self.rms = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __FluidSynthSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FluidSynthSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FluidSynthSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sample_rate, type: optional<Int32>
        if (is_undefined(self.sample_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
            buffer_write(_buffer, buffer_s32, self.sample_rate);
        }

        // field: buffer_frames, type: optional<Int32>
        if (is_undefined(self.buffer_frames))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.buffer_frames)) show_error($"{_where} :: self.buffer_frames expected number", true);
            buffer_write(_buffer, buffer_s32, self.buffer_frames);
        }

        // field: polyphony, type: optional<Int32>
        if (is_undefined(self.polyphony))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.polyphony)) show_error($"{_where} :: self.polyphony expected number", true);
            buffer_write(_buffer, buffer_s32, self.polyphony);
        }

        // field: device, type: optional<Int32>
        if (is_undefined(self.device))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
            buffer_write(_buffer, buffer_s32, self.device);
        }

        // field: gain, type: optional<Float64>
        if (is_undefined(self.gain))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.gain)) show_error($"{_where} :: self.gain expected number", true);
            buffer_write(_buffer, buffer_f64, self.gain);
        }

        // field: reverb, type: optional<Bool>
        if (is_undefined(self.reverb))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.reverb)) show_error($"{_where} :: self.reverb expected bool", true);
            buffer_write(_buffer, buffer_bool, self.reverb);
        }

        // field: chorus, type: optional<Bool>
        if (is_undefined(self.chorus))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.chorus)) show_error($"{_where} :: self.chorus expected bool", true);
            buffer_write(_buffer, buffer_bool, self.chorus);
        }

        // field: cpu_cores, type: optional<Int32>
        if (is_undefined(self.cpu_cores))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.cpu_cores)) show_error($"{_where} :: self.cpu_cores expected number", true);
            buffer_write(_buffer, buffer_s32, self.cpu_cores);
        }

    }
}

/**
 * @func __FluidSynthSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FluidSynthSettings}
 * @ignore
 */
function __FluidSynthSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FluidSynthSettings();
    with (_inst)
    {
        // field: sample_rate, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sample_rate = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.sample_rate = undefined;
        }

        // field: buffer_frames, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.buffer_frames = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.buffer_frames = undefined;
        }

        // field: polyphony, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.polyphony = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.polyphony = undefined;
        }

        // field: device, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.device = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.device = undefined;
        }

        // field: gain, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.gain = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.gain = undefined;
        }

        // field: reverb, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.reverb = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.reverb = undefined;
        }

        // field: chorus, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.chorus = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.chorus = undefined;
        }

        // field: cpu_cores, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.cpu_cores = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.cpu_cores = undefined;
        }

    }

    return _inst;
}

/**
 * @func __FluidSynthStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FluidSynthStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FluidSynthStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sample_rate, type: Int32
        if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.sample_rate);

        // field: buffer_frames, type: Int32
        if (!is_numeric(self.buffer_frames)) show_error($"{_where} :: self.buffer_frames expected number", true);
        buffer_write(_buffer, buffer_s32, self.buffer_frames);

        // field: voices, type: Int32
        if (!is_numeric(self.voices)) show_error($"{_where} :: self.voices expected number", true);
        buffer_write(_buffer, buffer_s32, self.voices);

        // field: polyphony, type: Int32
        if (!is_numeric(self.polyphony)) show_error($"{_where} :: self.polyphony expected number", true);
        buffer_write(_buffer, buffer_s32, self.polyphony);

        // field: soundfonts, type: Int32
        if (!is_numeric(self.soundfonts)) show_error($"{_where} :: self.soundfonts expected number", true);
        buffer_write(_buffer, buffer_s32, self.soundfonts);

        // field: players, type: Int32
        if (!is_numeric(self.players)) show_error($"{_where} :: self.players expected number", true);
        buffer_write(_buffer, buffer_s32, self.players);

        // field: players_playing, type: Int32
        if (!is_numeric(self.players_playing)) show_error($"{_where} :: self.players_playing expected number", true);
        buffer_write(_buffer, buffer_s32, self.players_playing);

        // field: dsp_load, type: Float64
        if (!is_numeric(self.dsp_load)) show_error($"{_where} :: self.dsp_load expected number", true);
        buffer_write(_buffer, buffer_f64, self.dsp_load);

        // field: peak, type: Float64
        if (!is_numeric(self.peak)) show_error($"{_where} :: self.peak expected number", true);
        buffer_write(_buffer, buffer_f64, self.peak);

        // field: underruns, type: Int32
        if (!is_numeric(self.underruns)) show_error($"{_where} :: self.underruns expected number", true);
        buffer_write(_buffer, buffer_s32, self.underruns);

        // field: latency_ms, type: Float64
        if (!is_numeric(self.latency_ms)) show_error($"{_where} :: self.latency_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.latency_ms);

        // field: frames_rendered, type: Float64
        if (!is_numeric(self.frames_rendered)) show_error($"{_where} :: self.frames_rendered expected number", true);
        buffer_write(_buffer, buffer_f64, self.frames_rendered);

    }
}

/**
 * @func __FluidSynthStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FluidSynthStats}
 * @ignore
 */
function __FluidSynthStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FluidSynthStats();
    with (_inst)
    {
        // field: sample_rate, type: Int32
        self.sample_rate = buffer_read(_buffer, buffer_s32);

        // field: buffer_frames, type: Int32
        self.buffer_frames = buffer_read(_buffer, buffer_s32);

        // field: voices, type: Int32
        self.voices = buffer_read(_buffer, buffer_s32);

        // field: polyphony, type: Int32
        self.polyphony = buffer_read(_buffer, buffer_s32);

        // field: soundfonts, type: Int32
        self.soundfonts = buffer_read(_buffer, buffer_s32);

        // field: players, type: Int32
        self.players = buffer_read(_buffer, buffer_s32);

        // field: players_playing, type: Int32
        self.players_playing = buffer_read(_buffer, buffer_s32);

        // field: dsp_load, type: Float64
        self.dsp_load = buffer_read(_buffer, buffer_f64);

        // field: peak, type: Float64
        self.peak = buffer_read(_buffer, buffer_f64);

        // field: underruns, type: Int32
        self.underruns = buffer_read(_buffer, buffer_s32);

        // field: latency_ms, type: Float64
        self.latency_ms = buffer_read(_buffer, buffer_f64);

        // field: frames_rendered, type: Float64
        self.frames_rendered = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __FluidSynthPreset_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FluidSynthPreset} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FluidSynthPreset_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: bank, type: Int32
        if (!is_numeric(self.bank)) show_error($"{_where} :: self.bank expected number", true);
        buffer_write(_buffer, buffer_s32, self.bank);

        // field: program, type: Int32
        if (!is_numeric(self.program)) show_error($"{_where} :: self.program expected number", true);
        buffer_write(_buffer, buffer_s32, self.program);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

    }
}

/**
 * @func __FluidSynthPreset_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FluidSynthPreset}
 * @ignore
 */
function __FluidSynthPreset_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FluidSynthPreset();
    with (_inst)
    {
        // field: bank, type: Int32
        self.bank = buffer_read(_buffer, buffer_s32);

        // field: program, type: Int32
        self.program = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __FluidSynthChannelInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FluidSynthChannelInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FluidSynthChannelInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: soundfont, type: Int32
        if (!is_numeric(self.soundfont)) show_error($"{_where} :: self.soundfont expected number", true);
        buffer_write(_buffer, buffer_s32, self.soundfont);

        // field: bank, type: Int32
        if (!is_numeric(self.bank)) show_error($"{_where} :: self.bank expected number", true);
        buffer_write(_buffer, buffer_s32, self.bank);

        // field: program, type: Int32
        if (!is_numeric(self.program)) show_error($"{_where} :: self.program expected number", true);
        buffer_write(_buffer, buffer_s32, self.program);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

    }
}

/**
 * @func __FluidSynthChannelInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FluidSynthChannelInfo}
 * @ignore
 */
function __FluidSynthChannelInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FluidSynthChannelInfo();
    with (_inst)
    {
        // field: soundfont, type: Int32
        self.soundfont = buffer_read(_buffer, buffer_s32);

        // field: bank, type: Int32
        self.bank = buffer_read(_buffer, buffer_s32);

        // field: program, type: Int32
        self.program = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __FluidSynthRenderOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FluidSynthRenderOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FluidSynthRenderOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sample_rate, type: optional<Int32>
        if (is_undefined(self.sample_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
            buffer_write(_buffer, buffer_s32, self.sample_rate);
        }

        // field: gain, type: optional<Float64>
        if (is_undefined(self.gain))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.gain)) show_error($"{_where} :: self.gain expected number", true);
            buffer_write(_buffer, buffer_f64, self.gain);
        }

        // field: reverb, type: optional<Bool>
        if (is_undefined(self.reverb))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.reverb)) show_error($"{_where} :: self.reverb expected bool", true);
            buffer_write(_buffer, buffer_bool, self.reverb);
        }

        // field: chorus, type: optional<Bool>
        if (is_undefined(self.chorus))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.chorus)) show_error($"{_where} :: self.chorus expected bool", true);
            buffer_write(_buffer, buffer_bool, self.chorus);
        }

        // field: tail_seconds, type: optional<Float64>
        if (is_undefined(self.tail_seconds))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.tail_seconds)) show_error($"{_where} :: self.tail_seconds expected number", true);
            buffer_write(_buffer, buffer_f64, self.tail_seconds);
        }

        // field: max_seconds, type: optional<Float64>
        if (is_undefined(self.max_seconds))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_seconds)) show_error($"{_where} :: self.max_seconds expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_seconds);
        }

        // field: loops, type: optional<Int32>
        if (is_undefined(self.loops))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.loops)) show_error($"{_where} :: self.loops expected number", true);
            buffer_write(_buffer, buffer_s32, self.loops);
        }

        // field: float_wav, type: optional<Bool>
        if (is_undefined(self.float_wav))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.float_wav)) show_error($"{_where} :: self.float_wav expected bool", true);
            buffer_write(_buffer, buffer_bool, self.float_wav);
        }

    }
}

/**
 * @func __FluidSynthRenderOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FluidSynthRenderOptions}
 * @ignore
 */
function __FluidSynthRenderOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FluidSynthRenderOptions();
    with (_inst)
    {
        // field: sample_rate, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sample_rate = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.sample_rate = undefined;
        }

        // field: gain, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.gain = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.gain = undefined;
        }

        // field: reverb, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.reverb = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.reverb = undefined;
        }

        // field: chorus, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.chorus = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.chorus = undefined;
        }

        // field: tail_seconds, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tail_seconds = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.tail_seconds = undefined;
        }

        // field: max_seconds, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_seconds = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_seconds = undefined;
        }

        // field: loops, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.loops = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.loops = undefined;
        }

        // field: float_wav, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.float_wav = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.float_wav = undefined;
        }

    }

    return _inst;
}

/**
 * @func __FluidSynthRenderResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FluidSynthRenderResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FluidSynthRenderResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: path, type: String
        if (!is_string(self.path)) show_error($"{_where} :: self.path expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.path));
        buffer_write(_buffer, buffer_string, self.path);

        // field: frames, type: Int32
        if (!is_numeric(self.frames)) show_error($"{_where} :: self.frames expected number", true);
        buffer_write(_buffer, buffer_s32, self.frames);

        // field: bytes, type: Int32
        if (!is_numeric(self.bytes)) show_error($"{_where} :: self.bytes expected number", true);
        buffer_write(_buffer, buffer_s32, self.bytes);

        // field: sample_rate, type: Int32
        if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.sample_rate);

        // field: seconds, type: Float64
        if (!is_numeric(self.seconds)) show_error($"{_where} :: self.seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.seconds);

        // field: peak, type: Float64
        if (!is_numeric(self.peak)) show_error($"{_where} :: self.peak expected number", true);
        buffer_write(_buffer, buffer_f64, self.peak);

        // field: rms, type: Float64
        if (!is_numeric(self.rms)) show_error($"{_where} :: self.rms expected number", true);
        buffer_write(_buffer, buffer_f64, self.rms);

    }
}

/**
 * @func __FluidSynthRenderResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FluidSynthRenderResult}
 * @ignore
 */
function __FluidSynthRenderResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FluidSynthRenderResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: path, type: String
        buffer_read(_buffer, buffer_u32);
        self.path = buffer_read(_buffer, buffer_string);

        // field: frames, type: Int32
        self.frames = buffer_read(_buffer, buffer_s32);

        // field: bytes, type: Int32
        self.bytes = buffer_read(_buffer, buffer_s32);

        // field: sample_rate, type: Int32
        self.sample_rate = buffer_read(_buffer, buffer_s32);

        // field: seconds, type: Float64
        self.seconds = buffer_read(_buffer, buffer_f64);

        // field: peak, type: Float64
        self.peak = buffer_read(_buffer, buffer_f64);

        // field: rms, type: Float64
        self.rms = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

/**
 * @param {Struct.FluidSynthSettings} _settings
 * @returns {Enum.FluidSynthError}
 */
function fluidsynth_init(_settings)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _settings, type: optional<struct FluidSynthSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 4036570486) show_error($"{_GMFUNCTION_} :: _settings expected FluidSynthSettings", true);
        __FluidSynthSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __fluidsynth_init(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

// Skipping function fluidsynth_shutdown (no wrapper is required)


// Skipping function fluidsynth_is_initialized (no wrapper is required)


// Skipping function fluidsynth_last_error (no wrapper is required)


// Skipping function fluidsynth_get_version (no wrapper is required)


/**
 * @returns {Struct.FluidSynthStats}
 */
function fluidsynth_get_stats()
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __fluidsynth_get_stats(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __FluidSynthStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function fluidsynth_device_count (no wrapper is required)


// Skipping function fluidsynth_device_name (no wrapper is required)


// Skipping function fluidsynth_set_gain (no wrapper is required)


// Skipping function fluidsynth_get_gain (no wrapper is required)


// Skipping function fluidsynth_set_paused (no wrapper is required)


// Skipping function fluidsynth_set_polyphony (no wrapper is required)


/**
 * @param {Real} _channel
 * @param {Enum.FluidSynthInterpolation} _method
 * @returns {Real}
 */
function fluidsynth_set_interpolation(_channel, _method)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _channel, type: Int32
    if (!is_numeric(_channel)) show_error($"{_GMFUNCTION_} :: _channel expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channel);

    // param: _method, type: enum FluidSynthInterpolation

    if (!is_numeric(_method)) show_error($"{_GMFUNCTION_} :: _method expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _method);

    var __return_value__ = __fluidsynth_set_interpolation(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function fluidsynth_soundfont_load (no wrapper is required)


/**
 * @param {String} _path
 * @param {Bool} _reset_presets
 * @param {Function} _callback
 * @returns {Real}
 */
function fluidsynth_soundfont_load_async(_path, _reset_presets, _callback)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFluidSynth_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _reset_presets, type: Bool
    if (!is_bool(_reset_presets)) show_error($"{_GMFUNCTION_} :: _reset_presets expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _reset_presets);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __fluidsynth_soundfont_load_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Bool} _reset_presets
 * @returns {Real}
 */
function fluidsynth_soundfont_load_buffer(_data, _offset, _size, _reset_presets)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMFluidSynth_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _reset_presets, type: Bool
    if (!is_bool(_reset_presets)) show_error($"{_GMFUNCTION_} :: _reset_presets expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _reset_presets);

    var __return_value__ = __fluidsynth_soundfont_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function fluidsynth_soundfont_unload (no wrapper is required)


// Skipping function fluidsynth_soundfont_is_valid (no wrapper is required)


// Skipping function fluidsynth_soundfont_get_name (no wrapper is required)


// Skipping function fluidsynth_soundfont_preset_count (no wrapper is required)


/**
 * @param {Real} _soundfont
 * @param {Real} _index
 * @returns {Struct.FluidSynthPreset}
 */
function fluidsynth_soundfont_get_preset(_soundfont, _index)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __fluidsynth_soundfont_get_preset(_soundfont, _index, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __FluidSynthPreset_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function fluidsynth_program_select (no wrapper is required)


// Skipping function fluidsynth_program_change (no wrapper is required)


// Skipping function fluidsynth_bank_select (no wrapper is required)


/**
 * @param {Real} _channel
 * @returns {Struct.FluidSynthChannelInfo}
 */
function fluidsynth_channel_get_info(_channel)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __fluidsynth_channel_get_info(_channel, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __FluidSynthChannelInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function fluidsynth_note_on (no wrapper is required)


// Skipping function fluidsynth_note_off (no wrapper is required)


// Skipping function fluidsynth_key_is_down (no wrapper is required)


// Skipping function fluidsynth_all_notes_off (no wrapper is required)


// Skipping function fluidsynth_all_sounds_off (no wrapper is required)


// Skipping function fluidsynth_cc (no wrapper is required)


// Skipping function fluidsynth_get_cc (no wrapper is required)


// Skipping function fluidsynth_pitch_bend (no wrapper is required)


// Skipping function fluidsynth_pitch_wheel_sens (no wrapper is required)


// Skipping function fluidsynth_channel_pressure (no wrapper is required)


// Skipping function fluidsynth_key_pressure (no wrapper is required)


// Skipping function fluidsynth_system_reset (no wrapper is required)


// Skipping function fluidsynth_reverb_set_enabled (no wrapper is required)


// Skipping function fluidsynth_reverb_set (no wrapper is required)


// Skipping function fluidsynth_chorus_set_enabled (no wrapper is required)


/**
 * @param {Real} _voices
 * @param {Real} _level
 * @param {Real} _speed
 * @param {Real} _depth
 * @param {Enum.FluidSynthChorusType} _type
 * @returns {Real}
 */
function fluidsynth_chorus_set(_voices, _level, _speed, _depth, _type)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _voices, type: Int32
    if (!is_numeric(_voices)) show_error($"{_GMFUNCTION_} :: _voices expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _voices);

    // param: _level, type: Float64
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _level);

    // param: _speed, type: Float64
    if (!is_numeric(_speed)) show_error($"{_GMFUNCTION_} :: _speed expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _speed);

    // param: _depth, type: Float64
    if (!is_numeric(_depth)) show_error($"{_GMFUNCTION_} :: _depth expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _depth);

    // param: _type, type: enum FluidSynthChorusType

    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _type);

    var __return_value__ = __fluidsynth_chorus_set(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function fluidsynth_player_load (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function fluidsynth_player_load_buffer(_data, _offset, _size)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMFluidSynth_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __fluidsynth_player_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function fluidsynth_player_destroy (no wrapper is required)


// Skipping function fluidsynth_player_is_valid (no wrapper is required)


// Skipping function fluidsynth_player_play (no wrapper is required)


// Skipping function fluidsynth_player_stop (no wrapper is required)


/**
 * @param {Real} _player
 * @returns {Enum.FluidSynthPlayerState}
 */
function fluidsynth_player_get_state(_player)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __fluidsynth_player_get_state(_player, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

// Skipping function fluidsynth_player_set_loop (no wrapper is required)


// Skipping function fluidsynth_player_set_tempo (no wrapper is required)


// Skipping function fluidsynth_player_set_bpm (no wrapper is required)


// Skipping function fluidsynth_player_get_bpm (no wrapper is required)


// Skipping function fluidsynth_player_seek (no wrapper is required)


// Skipping function fluidsynth_player_get_tick (no wrapper is required)


// Skipping function fluidsynth_player_get_total_ticks (no wrapper is required)


// Skipping function fluidsynth_player_get_division (no wrapper is required)


/**
 * @param {Real} _player
 * @param {Function} _callback
 * @returns {Real}
 */
function fluidsynth_player_set_end_callback(_player, _callback)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFluidSynth_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _player, type: Int32
    if (!is_numeric(_player)) show_error($"{_GMFUNCTION_} :: _player expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _player);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __fluidsynth_player_set_end_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function fluidsynth_player_clear_end_callback (no wrapper is required)


/**
 * @param {String} _midi_path
 * @param {String} _wav_path
 * @param {Struct.FluidSynthRenderOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function fluidsynth_render_midi_to_wav(_midi_path, _wav_path, _options, _callback)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMFluidSynth_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _midi_path, type: String
    if (!is_string(_midi_path)) show_error($"{_GMFUNCTION_} :: _midi_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_midi_path));
    buffer_write(__args_buffer__, buffer_string, _midi_path);

    // param: _wav_path, type: String
    if (!is_string(_wav_path)) show_error($"{_GMFUNCTION_} :: _wav_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_wav_path));
    buffer_write(__args_buffer__, buffer_string, _wav_path);

    // param: _options, type: optional<struct FluidSynthRenderOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 3117126651) show_error($"{_GMFUNCTION_} :: _options expected FluidSynthRenderOptions", true);
        __FluidSynthRenderOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __fluidsynth_render_midi_to_wav(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _midi_path
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Enum.FluidSynthSampleFormat} _format
 * @param {Struct.FluidSynthRenderOptions} _options
 * @returns {Struct.FluidSynthRenderResult}
 */
function fluidsynth_render_midi_to_buffer(_midi_path, _data, _offset, _format, _options)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _midi_path, type: String
    if (!is_string(_midi_path)) show_error($"{_GMFUNCTION_} :: _midi_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_midi_path));
    buffer_write(__args_buffer__, buffer_string, _midi_path);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMFluidSynth_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _format, type: enum FluidSynthSampleFormat

    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _options, type: optional<struct FluidSynthRenderOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 3117126651) show_error($"{_GMFUNCTION_} :: _options expected FluidSynthRenderOptions", true);
        __FluidSynthRenderOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __fluidsynth_render_midi_to_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __FluidSynthRenderResult_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _bank
 * @param {Real} _program
 * @param {Real} _key
 * @param {Real} _velocity
 * @param {Real} _hold_seconds
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Enum.FluidSynthSampleFormat} _format
 * @param {Struct.FluidSynthRenderOptions} _options
 * @returns {Struct.FluidSynthRenderResult}
 */
function fluidsynth_render_note_to_buffer(_bank, _program, _key, _velocity, _hold_seconds, _data, _offset, _format, _options)
{
    var __available__ = __GMFluidSynth_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _bank, type: Int32
    if (!is_numeric(_bank)) show_error($"{_GMFUNCTION_} :: _bank expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _bank);

    // param: _program, type: Int32
    if (!is_numeric(_program)) show_error($"{_GMFUNCTION_} :: _program expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _program);

    // param: _key, type: Int32
    if (!is_numeric(_key)) show_error($"{_GMFUNCTION_} :: _key expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key);

    // param: _velocity, type: Int32
    if (!is_numeric(_velocity)) show_error($"{_GMFUNCTION_} :: _velocity expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _velocity);

    // param: _hold_seconds, type: Float64
    if (!is_numeric(_hold_seconds)) show_error($"{_GMFUNCTION_} :: _hold_seconds expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _hold_seconds);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMFluidSynth_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _format, type: enum FluidSynthSampleFormat

    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _options, type: optional<struct FluidSynthRenderOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 3117126651) show_error($"{_GMFUNCTION_} :: _options expected FluidSynthRenderOptions", true);
        __FluidSynthRenderOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __fluidsynth_render_note_to_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __FluidSynthRenderResult_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/// @ignore
function __GMFluidSynth_get_decoders()
{
    static __decoders__ = [
        __FluidSynthSettings_decode,
        __FluidSynthStats_decode,
        __FluidSynthPreset_decode,
        __FluidSynthChannelInfo_decode,
        __FluidSynthRenderOptions_decode,
        __FluidSynthRenderResult_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMFluidSynth_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMFluidSynth_invocation_handler, __GMFluidSynth_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMFluidSynth_is_available()
{
    static __available__ = extension_exists("GMFluidSynth");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export FluidSynthError, FluidSynthPlayerState, FluidSynthChorusType, FluidSynthInterpolation, FluidSynthSampleFormat, FluidSynthSettings, FluidSynthStats, FluidSynthPreset, FluidSynthChannelInfo, FluidSynthRenderOptions, FluidSynthRenderResult, fluidsynth_init, fluidsynth_get_stats, fluidsynth_set_interpolation, fluidsynth_soundfont_load_async, fluidsynth_soundfont_load_buffer, fluidsynth_soundfont_get_preset, fluidsynth_channel_get_info, fluidsynth_chorus_set, fluidsynth_player_load_buffer, fluidsynth_player_get_state, fluidsynth_player_set_end_callback, fluidsynth_render_midi_to_wav, fluidsynth_render_midi_to_buffer, fluidsynth_render_note_to_buffer
