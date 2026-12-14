"""Writes the demo's MIDI files (original music made for this repository, free to redistribute with it).

    python tools/make_demo_midi.py

Outputs into source/GMFluidSynth_gml/datafiles:
  fs_demo_song.mid    ~35 s, 5 channels: lead (0), pad (1), bass (2), bells (3), drums (9, TR-808 kit)
  fs_demo_jingle.mid  ~2 s, one channel: used by the player end-callback test
Programs match VintageDreamsWaves-v2 (the demo SoundFont), but any General MIDI SoundFont works.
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
    jingle()
