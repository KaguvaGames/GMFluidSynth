/// Concert grand: piano pieces, seen as light that falls on the keys. Tap the keys to play along
pieces = fs_pieces();
piece = 0;
concert = undefined;
player = -1;
gain_before = fluidsynth_get_gain();
fluidsynth_set_gain(0.9);               // one piano alone may be loud
tempo = 1;
wide = 0;                               // how many pixels wide it is drawn; 0: not measured yet
now = -1.5;
clicked = -1;                           // the key under the finger
channel = 2;                            // the visitor plays on this one
t = 0;

sounds = fs_piano_sounds();
sound = 0;                              // which of them plays the piece
hall = false;                           // a cathedral instead of a dry room
/// The piece is played by another instrument, from a second of it on
set_sound = function(_i, _from)
{
    sound = _i;
    var _q = sounds[_i];
    if (_q[5] == undefined) concert.change_look(_from, pieces[piece].right_hand, pieces[piece].left_hand, pieces[piece].mood);
    else concert.change_look(_from, _q[5], _q[6], _q[7]);
    send_sound();
};
/// Said again now and then: the MIDI file chooses its own instrument when it starts again
send_sound = function()
{
    var _q = sounds[sound];
    for (var _c = 0; _c < 2; _c++)
    {
        fluidsynth_program_change(_c, _q[1 + _c]);
        fluidsynth_cc(_c, 7, _q[3 + _c]);
        fluidsynth_cc(_c, 91, hall ? 127 : 40);
    }
};
set_hall = function(_on)
{
    hall = _on;
    if (hall) fluidsynth_reverb_set(0.92, 0.12, 1, 1); else fluidsynth_reverb_set(0.2, 0, 0.5, 0.9);
    send_sound();
};

open_piece = function(_i)
{
    piece = _i;
    if (player > 0) fluidsynth_player_destroy(player);
    if (!is_undefined(concert)) concert.free();
    concert = fs_concert_open(pieces[_i]);
    player = fs_check(fs_demo_load_player_buffer(pieces[_i].file), "player_load_buffer");
    fluidsynth_player_set_loop(player, 1);
    fluidsynth_player_set_tempo(player, tempo);
    now = -1.5;
    if (sound > 0) set_sound(sound, -1000);
};
film = undefined;
if (global.fs_show == "piano")
{
    // the film's sound: the same files, rendered at once instead of played
    directory_create("show");
    film = new FsConcertFilm();
    for (var _i = 0; _i < array_length(pieces); _i++)
    {
        var _o = new FluidSynthRenderOptions();
        _o.gain = 0.9;
        fluidsynth_render_midi_to_wav(fs_demo_datafile_path(pieces[_i].file), game_save_id + "show/piece" + string(_i) + ".wav", _o, function(_r) { show_debug_message("film sound: " + json_stringify(_r)); });
    }
}
else open_piece(0);
asked = 0;                              // for the self-test
right = 0;
