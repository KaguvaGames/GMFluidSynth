"""Writes the demo's MIDI files (original music made for this repository, free to redistribute with it).

    python tools/make_demo_midi.py

Outputs into source/GMFluidSynth_gml/datafiles:
  fs_demo_song.mid    ~35 s, 5 channels: lead (0), pad (1), bass (2), bells (3), drums (9, TR-808 kit)
  fs_demo_band.mid    ~40 s, "In the Hall of the Mountain King" for five tin robots: strings (0), organ (1), bass (2),
                      xylophone (3), drums (9). Edvard Grieg wrote it in 1875 (he died in 1907: public domain); this
                      arrangement is ours. It gets faster in every bar: tempo events in the file
  fs_demo_jingle.mid  ~2 s, one channel: used by the player end-callback test
The song and the jingle are made for VintageDreamsWaves-v2 (synthesizers), the band for fs_demo_orchestra (General MIDI numbers).
The piano pieces come from tools/make_piano_midi.py.
"""
import os
import struct

PPQ = 480
OUT = os.path.join(os.path.dirname(__file__), "..", "source", "GMFluidSynth_gml", "datafiles")


def vlq(n):
    out = [n & 0x7F]
    n >>= 7
    while n:
        out.append(0x80 | (n & 0x7F))
        n >>= 7
    return bytes(reversed(out))


def track(events):
    """events: list of (tick, bytes). Returns an MTrk chunk."""
    events = sorted(events, key=lambda e: (e[0], 0 if (e[1][0] & 0xF0) == 0x80 else 1))
    data = b""
    last = 0
    for t, b in events:
        data += vlq(t - last) + b
        last = t
    data += vlq(0) + b"\xFF\x2F\x00"
    return b"MTrk" + struct.pack(">I", len(data)) + data


def note(ch, key, start, length, vel):
    return [(start, bytes([0x90 | ch, key, vel])), (start + length, bytes([0x80 | ch, key, 0]))]


def setup(ch, program, bank=0, volume=100, pan=64, reverb=40, chorus=0):
    ev = [(0, bytes([0xB0 | ch, 0, bank >> 7])), (0, bytes([0xB0 | ch, 32, bank & 0x7F])),
          (0, bytes([0xC0 | ch, program])), (0, bytes([0xB0 | ch, 7, volume])), (0, bytes([0xB0 | ch, 10, pan])),
          (0, bytes([0xB0 | ch, 91, reverb])), (0, bytes([0xB0 | ch, 93, chorus]))]
    return ev


def tempo_event(tick, bpm):
    us = int(60000000 / bpm)
    return (tick, b"\xFF\x51\x03" + us.to_bytes(3, "big"))


def write(name, tracks):
    hdr = b"MThd" + struct.pack(">IHHH", 6, 1, len(tracks), PPQ)
    with open(os.path.join(OUT, name), "wb") as f:
        f.write(hdr + b"".join(track(t) for t in tracks))
    print("wrote", name)


def song():
    bar = PPQ * 4
    # A minor - F - C - G, twice, then a lift to D minor - F - G - E and the start again
    chords = [[57, 60, 64], [53, 57, 60], [55, 60, 64], [55, 59, 62]] * 2 + [[50, 57, 62], [53, 57, 60], [55, 59, 62], [52, 56, 59]]
    roots = [45, 41, 48, 43] * 2 + [38, 41, 43, 40]
    melody = [  # (beat offset in the bar, key, beats) per bar
        [(0, 69, 1), (1, 72, 1), (2, 76, 1.5), (3.5, 74, 0.5)],
        [(0, 72, 1.5), (1.5, 69, 0.5), (2, 65, 2)],
        [(0, 67, 1), (1, 72, 1), (2, 76, 1), (3, 79, 1)],
        [(0, 78, 0.5), (0.5, 79, 0.5), (1, 74, 3)],
        [(0, 76, 1), (1, 74, 0.5), (1.5, 72, 0.5), (2, 69, 2)],
        [(0, 72, 1), (1, 74, 1), (2, 72, 1), (3, 69, 1)],
        [(0, 67, 1.5), (1.5, 72, 0.5), (2, 76, 1), (3, 74, 1)],
        [(0, 71, 4)],
        [(0, 74, 1), (1, 77, 1), (2, 81, 2)],
        [(0, 77, 1), (1, 76, 1), (2, 72, 2)],
        [(0, 74, 1), (1, 79, 1), (2, 83, 1), (3, 81, 1)],
        [(0, 80, 2), (2, 76, 2)],
    ]
    lead = setup(0, 41, volume=96, pan=70, reverb=50, chorus=30)
    pad = setup(1, 90, volume=70, pan=50, reverb=70, chorus=50)
    bass = setup(2, 21, volume=105, pan=64, reverb=10)
    bells = setup(3, 68, volume=72, pan=84, reverb=60)
    drums = setup(9, 2, bank=128, volume=100, reverb=20)
    meta = [tempo_event(0, 112), (0, b"\xFF\x03" + bytes([len(b"GMFluidSynth")]) + b"GMFluidSynth")]

    for b, (ch, root, mel) in enumerate(zip(chords, roots, melody)):
        t = b * bar
        for k in ch:
            pad += note(1, k, t, bar - 20, 70)
        for beat in range(4):
            bass += note(2, root, t + beat * PPQ, PPQ // 2, 100 if beat % 2 == 0 else 80)
            bass += note(2, root + 12, t + beat * PPQ + PPQ // 2, PPQ // 4, 70)
        for i in range(8):   # eighth-note arpeggio
            bells += note(3, ch[i % 3] + 12, t + i * PPQ // 2, PPQ // 2 - 10, 60 + (i % 2) * 15)
        for off, key, beats in mel:
            lead += note(0, key, t + int(off * PPQ), int(beats * PPQ) - 10, 100)
        if b >= 1:
            for beat in range(4):
                drums += note(9, 36 if beat % 2 == 0 else 38, t + beat * PPQ, PPQ // 4, 110)
                drums += note(9, 42, t + beat * PPQ + PPQ // 2, PPQ // 8, 70)
    meta.append((len(chords) * bar, b"\xFF\x06\x03end"))
    write("fs_demo_song.mid", [meta, lead, pad, bass, bells, drums])


def band():
    """The tune in steps above B: (eighth in the phrase, step, eighths long). One phrase is 4 bars of 8 eighths."""
    first = [(0, 0, 1), (1, 2, 1), (2, 3, 1), (3, 5, 1), (4, 7, 1), (5, 3, 1), (6, 7, 2),
             (8, 6, 1), (9, 2, 1), (10, 6, 2), (12, 5, 1), (13, 1, 1), (14, 5, 2),
             (16, 0, 1), (17, 2, 1), (18, 3, 1), (19, 5, 1), (20, 7, 1), (21, 3, 1), (22, 7, 1), (23, 12, 1),
             (24, 10, 1), (25, 7, 1), (26, 3, 1), (27, 7, 1), (28, 10, 4)]
    second = [(0, 7, 1), (1, 9, 1), (2, 11, 1), (3, 12, 1), (4, 14, 1), (5, 11, 1), (6, 14, 2),
              (8, 15, 1), (9, 11, 1), (10, 15, 2), (12, 14, 1), (13, 11, 1), (14, 14, 2),
              (16, 7, 1), (17, 9, 1), (18, 11, 1), (19, 12, 1), (20, 14, 1), (21, 11, 1), (22, 14, 2),
              (24, 15, 1), (25, 11, 1), (26, 15, 2), (28, 14, 4)]
    e = PPQ // 2
    bar = PPQ * 4
    strings = setup(0, 48, volume=BAND[0], pan=44, reverb=60)
    organ = setup(1, 19, volume=BAND[1], pan=84, reverb=70)
    bass = setup(2, 32, volume=BAND[2], pan=36, reverb=25)
    xylo = setup(3, 13, volume=BAND[3], pan=92, reverb=45)
    drums = setup(9, 0, volume=BAND[4], reverb=25)       # channel 9 always plays drums

    def tune(ch, at, phrase, base, vel, short=0.7):
        out = []
        for i, step, n in phrase:
            out += note(ch, base + step, at + i * e, int(n * e * short), vel + (10 if i % 4 == 0 else 0))
        return out

    def beats(at, bars, root, vel):          # the bass walks: root, fifth
        out = []
        for i in range(bars * 4):
            out += note(2, root + (7 if i % 2 else 0), at + i * PPQ, PPQ // 2, vel)
        return out

    def chords(at, bars, keys, vel, off=True):
        out = []
        for i in range(bars * 4):
            for k in keys:
                out += note(1, k, at + i * PPQ + (e if off else 0), e // 2, vel)
        return out

    bm, fs = [59, 62, 66], [58, 61, 66]
    # 1: the bass alone, then the xylophone answers
    bass += tune(2, 0, first, 47, 92)
    drums += [x for i in range(8) for x in note(9, 42, (2 * bar) + i * PPQ, 60, 105)]
    t = 4 * bar
    xylo += tune(3, t, second, 59, 88)
    bass += beats(t, 4, 42, 78)
    drums += [x for i in range(16) for x in note(9, 42, t + i * PPQ + (e if i % 2 else 0), 60, 115)]
    # 2: strings with the xylophone above, the organ breathes between the beats
    for part, phrase, root, keys in ((0, first, 47, bm), (1, second, 42, fs)):
        t = (8 + part * 4) * bar
        strings += tune(0, t, phrase, 59, 84, 0.8)
        xylo += tune(3, t, phrase, 71, 80)
        bass += beats(t, 4, root, 90)
        organ += chords(t, 4, keys, 62)
        for i in range(16):
            drums += note(9, 36 if i % 2 == 0 else 38, t + i * PPQ, 60, 112 if i % 2 == 0 else 96)
            drums += note(9, 42, t + i * PPQ + e, 60, 112)
    # 3: everybody
    for part, phrase, root, keys in ((0, first, 47, bm), (1, second, 42, fs)):
        t = (16 + part * 4) * bar
        drums += note(9, 49, t, 200, 110)
        for i, step, n in phrase:            # the bow goes to and fro on every note
            for k in range(n * 2):
                strings += note(0, 71 + step, t + i * e + k * e // 2, e // 2 - 20, 92)
        xylo += tune(3, t, phrase, 71, 100)
        organ += tune(1, t, phrase, 47, 88, 0.9) + chords(t, 4, keys, 74)
        bass += [x for i in range(32) for x in note(2, root + (12 if i % 2 else 0), t + i * e, e - 40, 98)]
        for i in range(16):
            drums += note(9, 36, t + i * PPQ, 60, 110)
            drums += note(9, 42, t + i * PPQ + e, 60, 120)
            if i % 2:
                drums += note(9, 38, t + i * PPQ, 60, 112)
        for i in range(4):
            drums += note(9, 38, t + 3 * bar + 3 * PPQ + i * e // 2, 60, 80 + i * 10)

    # the end: blows, a run up the scale, the last blow
    def blow(at, length, vel):
        out = []
        for ch, keys in ((0, [71, 74, 78, 83]), (1, [47, 59, 62, 66, 71]), (2, [35, 47]), (3, [83, 86, 90])):
            for k in keys:
                out += note(ch, k, at, length, vel)
        for k in (36, 38, 49):
            out += note(9, k, at, 60, 120)
        return out

    last = []
    t = 24 * bar
    for b in (0, 1):
        last += blow(t + b * bar, e, 112) + blow(t + b * bar + e, e, 100)
        for i in range(8):
            last += note(9, 38, t + b * bar + 2 * PPQ + i * e // 2, 60, 60 + i * 7)
            last += note(3, 71 + [0, 2, 3, 5, 6, 7, 10, 11][i] + 5 * b, t + b * bar + 2 * PPQ + i * e // 2, e // 2 - 20, 100)
    t += 2 * bar
    scale = [0, 2, 3, 5, 7, 8, 11, 12, 14, 15, 17, 19, 20, 23, 24, 24]
    for i, k in enumerate(scale):
        last += note(3, 71 + k, t + i * e // 2, e // 2 - 20, 90 + i) + note(0, 59 + k, t + i * e // 2, e // 2 - 20, 90 + i)
        last += note(9, 38, t + i * e // 2, 60, 50 + i * 4)
    last += blow(t + bar, PPQ * 3, 118)
    for ev in last:
        {0: strings, 1: organ, 2: bass, 3: xylo, 9: drums}[ev[1][0] & 15].append(ev)
    meta = [(0, b"\xFF\x03\x0DMountain King")]
    for i in range(27 * 2):                  # a little faster every half bar, much faster at the end
        meta.append(tempo_event(i * bar // 2, 112 * (232 / 112) ** min(1, i / 48)))
    meta.append((28 * bar, b"\xFF\x06\x03end"))
    write("fs_demo_band.mid", [meta, strings, organ, bass, xylo, drums])


BAND = [124, 104, 84, 127, 90]          # the volumes of strings, organ, bass, xylophone and drums


def jingle():
    meta = [tempo_event(0, 140)]
    ev = setup(0, 0, volume=80, reverb=40)   # preset 0 of Vintage Dreams is hot: leave headroom
    for i, k in enumerate([72, 76, 79, 84]):
        ev += note(0, k, i * PPQ // 2, PPQ // 2, 110)
    ev += note(0, 88, 4 * PPQ // 2, PPQ, 120)
    write("fs_demo_jingle.mid", [meta, ev])


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    song()
    band()
    jingle()
