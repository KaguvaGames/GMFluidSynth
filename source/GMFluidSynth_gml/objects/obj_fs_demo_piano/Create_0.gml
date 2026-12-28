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
