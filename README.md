# GMFluidSynth

SoundFont music and sound for GameMaker, built on [FluidSynth](https://www.fluidsynth.org/) 2.6.3.

![Chopin's Revolutionary Étude on the concert grand of the demo: the notes fall as light and the keys go down as they sound](docs/pictures/piano.jpg)

- Load `.sf2` and `.sf3` SoundFonts, from a file (also in the background) or from a buffer.
- Play notes live: program and bank select, controllers, pitch bend, pressure, all-notes-off.
- Play `.mid` files: play, stop, loop N times or forever, tempo multiplier or a fixed BPM, seek, position, and a
  callback at the end of each loop. Several players can play at once.
- Reverb, chorus, gain, polyphony and interpolation.
- Render offline to a WAV file (in the background) or into a GameMaker buffer (16-bit or float), for buffer sounds
  and sound effects made from SoundFont notes.

The MIDI keyboard / port side (RtMidi) is a separate extension: GMRtMidi.

| Platform | Status |
|---|---|
| Windows x64 | Built and verified: the demo's autotest passes (93/93) on a Windows 10 PC (2026-12-28), with real audio output. |
| macOS (arm64 + x86_64) | Built and verified: the autotest passes (94/94) on a Mac mini (Apple silicon, 2026-12-31), through its real output device. |
| iOS (device, simulator) | Built (`GMFluidSynth.xcframework` + `fluidsynth.xcframework`). The autotest passes (76/76) on an iPhone 13, out loud through its speaker with no audio underruns (2026-12-12 and 2026-12-23). A person listened (2026-12-23): "clean". See *iOS* below. |
| Android (arm64-v8a, armeabi-v7a, x86_64) | Built (NDK r27c, API 21+, 16 KB page aligned). The autotest passes (76/76) on a Pixel 9 (2026-12-23), out loud through AAudio's low-latency stream, with no audio underruns. A person listened (2026-12-23): "clean". Not run on 32-bit ARM or x86_64 devices. |
| Linux x64 | Built on Ubuntu 22.04 (needs glibc 2.34+) and the autotest passes (93/93) on an Ubuntu 24.04 VM (2026-12-29). The VM has no sound card: output went to PulseAudio's dummy device, not heard on real speakers. |

The two new pages of the demo, *The band* and *Concert grand*, and their 17 checks came on 2026-12-28 and ran on Windows and macOS only.
The choice of instrument and hall on *Concert grand*, and its check, came on 2026-12-31 and ran on macOS only.
The extension itself did not change.

## When to use it

**A good choice for:**

- Music that changes during play: speed, instruments and volume of a MIDI song, or single notes.
- Piano and music games that play notes at once with real instrument sounds from a SoundFont file.
- Many songs with one set of instruments, since MIDI files are tiny.

**Better with something else:**

- Songs that always sound the same: an OGG file with audio_play_sound is simpler and sounds as the musician made it.
- Web games: it doesn't run in HTML5, but GMOpenMPT plays small tracker songs there.
- iPhone games without extra work: you add one framework by hand in Xcode, and FluidSynth's LGPL licence has rules to follow.

## How the audio gets out

The extension opens its own audio device with [miniaudio](https://miniaud.io/) and renders FluidSynth into it from
the device's callback (`fluid_synth_write_float`), the same way GMSteamAudio outputs its audio:

- FluidSynth's own audio drivers would bring SDL3, glib or PortAudio, a different driver on every platform, and more
  libraries to ship and license.
- Feeding GameMaker queue/buffer sounds from GML every frame would add a frame or more of latency, and hitches when a
  frame is late. With the device callback, notes start within one audio period (512 frames, about 12 ms, by
  default) and MIDI files keep perfect time even while the game stalls.
- GameMaker sounds are still covered: render into a buffer and make a buffer sound of it (see *Rendering*).

MIDI players advance with the audio (FluidSynth's sample timer), so tempo never drifts from what you hear.

## Quick start

```gml
fluidsynth_init(undefined);                                        // default device, 44.1 kHz
var _sf = fluidsynth_soundfont_load(working_directory + "my.sf2", true);
fluidsynth_note_on(0, 60, 100);                                    // channel 0, middle C
// ...
fluidsynth_note_off(0, 60);

var _song = fluidsynth_player_load(working_directory + "song.mid");
fluidsynth_player_set_loop(_song, -1);                             // forever
fluidsynth_player_play(_song);
```

Every function returns `FluidSynthError.Ok` (0) or a negative error; `fluidsynth_last_error()` says what went wrong.
Call `fluidsynth_shutdown()` before the game ends (the extension also calls it as its final function).

The full API, with every argument, is in `docs/` and in the JSDoc of `scripts/GMFluidSynth_API`.

## The demo

`source/GMFluidSynth_gml/GMFluidSynth.yyp`:

- **The band:** five tin robots play *In the Hall of the Mountain King* live from a MIDI file of 9 KB. Tap a robot to silence it, give it another
  instrument, or change the tempo. The game reads the file too, so every hand arrives in time.
- **Concert grand**, where the demo starts: Chopin's *Revolutionary Étude* and *Fantaisie-Impromptu*, Mozart's *Turkish March*, Debussy's
  *Clair de lune* and Joplin's *Maple Leaf Rag* on a sampled grand piano with 88 keys.
  The notes fall as light. Play along with a finger or the keys A to K, change the speed, jump anywhere.
  While it plays, *Sound* (key I) gives the piece to other instruments and *Hall* (key R) turns the small room into a cathedral.
- `GMFS_FILM=grand+tempo` (an environment variable; the names are in `fs_clips()`) saves short clips as pictures, 60 for each second, each with the sound that
  FluidSynth rendered for it, in the save folder (`fluidsynth_show`). Nothing is played.
- **Keyboard, MIDI player, Reverb & chorus, SoundFonts, Render:** one page for each part of the API.

![Five tin robots play a MIDI file: bass, strings, drums, xylophone and organ](docs/pictures/band.jpg)

The real instruments are in `fs_demo_orchestra.sf3` (19 MB), 13 instruments cut from MuseScore General with `tools/make_demo_soundfont.py`. Once loaded
they take about 126 MB of memory. For a phone game, cut a smaller SoundFont with only the instruments that you play.

## Notes and pitfalls

- **Buffers filled by the extension:** the extension writes straight into the buffer's memory, which does not move
  GameMaker's *used size* of the buffer. Before `audio_create_buffer_sound` or `buffer_copy` on a rendered buffer,
  call `buffer_set_used_size(buffer, offset + result.bytes)`. Otherwise GameMaker reports "buffer ... is empty"
  (`audio_create_buffer_sound`) or copies nothing (`buffer_copy`).
- **Gain:** the default master gain is 0.2, FluidSynth's own default, which leaves headroom for many voices. A render
  result whose `peak` is over 1.0 was clipped: lower the gain or the song's volumes.
- **Starting in the middle of a song:** call `fluidsynth_player_seek` before `fluidsynth_player_play`. Straight after loading, stopping or
  another seek, a seek of a *playing* song is refused with `FluidSynthError.Busy` until the next block of sound (about 12 ms).
- **Players and channels:** all players and live notes share one synth with 16 MIDI channels. A song stopped or
  destroyed releases the notes on the channels it played; give each song and your live notes their own channels.
- **End of a song:** the end callback runs when the song's last event plays, after every loop, and the state is
  `Done` after the last loop. (FluidSynth's own player waits until the whole synth is silent plus 2 s, and on the
  final loop sends notes-off to all 16 channels; GMFluidSynth counts the loops itself so neither happens.)
- **MIDI files** are checked when loaded: a file FluidSynth cannot play, or one with no length, is refused
  (`LoadFailed`), so a looping player can never spin on a song that ends at once.
- **SF3 without libsndfile:** SF3 (Ogg Vorbis) SoundFonts are decoded with stb_vorbis when they are loaded, so the
  FluidSynth build needs no libsndfile / libvorbis. They take as much memory as the SF2 once loaded.
- **Datafiles on Linux:** GameMaker ships included files with lower-case names on Linux (`My.sf2` becomes `my.sf2`).
  When a SoundFont or MIDI file is not found under the name you pass, the extension also tries it in lower case, so
  the same GML works everywhere.
- **Datafiles on mobile:** included files may be inside the APK / app bundle. The demo copies them to `game_save_id`
  first (`fs_demo_datafile_path`), or loads them from a buffer (`fluidsynth_soundfont_load_buffer`).

## Building

The extension is laid out for YoYo's extgen: `source/.../extensions/GMFluidSynth/source/spec.gmidl` is the API,
`src/` is the hand-written code, and `code_gen/`, the GML API script, the `.yy` and `docs/` are generated:

```
cd source/GMFluidSynth_gml/extensions/GMFluidSynth/source
extgen --config config.json
```

FluidSynth itself is prebuilt into `third_party/fluidsynth/lib/<platform>` from the **unmodified** v2.6.3 source:

```
tools\build_fluidsynth_windows.cmd <fluidsynth-2.6.3 source>          (Windows x64, Visual Studio 2022 + CMake + Ninja)
tools/build_fluidsynth_unix.sh macos <fluidsynth-2.6.3 source>        (universal dylib)
tools/build_fluidsynth_unix.sh ios <fluidsynth-2.6.3 source>          (fluidsynth.xcframework)
tools/build_fluidsynth_unix.sh android-arm64-v8a <source>             (and android-armeabi-v7a, android-x86_64; set ANDROID_NDK)
tools/build_fluidsynth_unix.sh linux-x64 <fluidsynth-2.6.3 source>
```

The build has no audio or MIDI drivers, no glib (`osal=cpp11`), no libsndfile, no OpenMP, no readline, no network.
Then build the extension with its CMake presets (`win-x64-release`, `macos-release`,
`ios-xcframework-native-release` with `--target package_ios_xcframework`, `android-<abi>-release`,
`linux-clang-x64-release`). They copy our library and FluidSynth's next to the `.yy`.

Tests: `tools/autotest_windows_task.ps1` (Windows; builds the demo with Igor and runs it in the logged-in desktop
session) and `tools/autotest_mac.sh` (macOS). Both print the log and `AUTOTEST PASSED` when every check passed. The
demo runs its checks with the environment variable `GMFS_AUTOTEST=1` or the command-line flag `-gmfs_autotest`.

## iOS

`GMFluidSynth.xcframework` (in `iOSSourceFromMac/GMFluidSynth.zip`) is a static library with miniaudio and
stb_vorbis inside. FluidSynth stays a separate **dynamic** framework (LGPL, see below):
`third_party/fluidsynth/lib/ios/fluidsynth.xcframework`. Add it to the game's Xcode project under *Frameworks,
Libraries, and Embedded Content* with **Embed & Sign**.

## Support

GMFluidSynth is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

- GMFluidSynth: free to use, also in games you sell. Your game's credits must say "Uses GMFluidSynth by Kaguva". See [LICENSE](LICENSE).
- **FluidSynth** is LGPL-2.1-or-later (`third_party/fluidsynth/LICENSE`). GMFluidSynth links it **dynamically** and
  ships it as its own file (`libfluidsynth-3.dll`, `libfluidsynth.dylib`, `libfluidsynth.so`, `fluidsynth.framework`),
  built from the unmodified upstream source with the build scripts and flags above. Anyone may replace that file with
  their own build of FluidSynth 2.x (same ABI, `libfluidsynth` 3.x). A game that ships GMFluidSynth must keep that
  possible, include the LGPL text and FluidSynth's copyright notice, and offer FluidSynth's source (or a link to the
  exact release: https://github.com/FluidSynth/fluidsynth/releases/tag/v2.6.3). On iOS this means embedding
  `fluidsynth.framework` as a dynamic framework, never linking FluidSynth statically.
- **miniaudio** (public domain / MIT-0) and **stb_vorbis** (public domain / MIT) are compiled into the extension.
- **Demo SoundFont:** *Vintage Dreams Waves v2.0* by Ian Wilson, freeware, redistributable unaltered with its notice
  (`datafiles/VintageDreamsWaves-v2_COPYRIGHT.txt`). The `.sf3` is the FluidSynth project's conversion, which Ian
  Wilson explicitly allowed (in the same notice). Both are the files from FluidSynth's repository, unchanged.
- **Demo orchestra:** `datafiles/fs_demo_orchestra.sf3` is a part of *MuseScore General* 0.2 (MIT). If you ship it, ship
  `datafiles/fs_demo_orchestra_LICENSE.txt` too: it names everybody who made the samples.
- **Demo MIDI files:** `fs_demo_song.mid` and `fs_demo_jingle.mid` are original, and `fs_demo_band.mid` is our own arrangement of Edvard Grieg's *In the
  Hall of the Mountain King* (public domain), all made by `tools/make_demo_midi.py`. The piano pieces (`fs_piano_*.mid`, public domain) come from the
  [Mutopia Project](https://www.mutopiaproject.org/), typeset by Keith OHara (*Clair de lune*), Guy D. Lederfein (*Fantaisie-Impromptu*), Roland Goretzki
  (*Revolutionary Étude*), Rune Zedeler (*Turkish March*) and Chris Sawer (*Turkish March*, *Maple Leaf Rag*); `tools/make_piano_midi.py` added the loudness, the pedal and the small changes of speed.
- **Demo font:** Noto Sans (SIL Open Font License, `datafiles/ofl-notosans.txt`).
