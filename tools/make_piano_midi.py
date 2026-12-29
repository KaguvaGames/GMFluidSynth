"""Plays five piano pieces like a person would, and writes them as the demo's MIDI files.

    python tools/make_piano_midi.py

The notes come from Mutopia (tools/assets/mutopia, https://www.mutopiaproject.org, all marked public domain there):
  debussy_Ste_Bergamesq_Clair.mid   Claude Debussy (1862-1918), Clair de lune. Typeset by Keith OHara
  chopin_fantaisie-impromptu.mid    Frederic Chopin (1810-1849), Fantaisie-Impromptu, op. 66. Typeset by Guy D. Lederfein
  chopin_op-10-12.mid               Frederic Chopin, Etude op. 10 no. 12, "Revolutionary". Typeset by Roland Goretzki
  mozart_KV331_3_RondoAllaTurca.mid Wolfgang Amadeus Mozart (1756-1791), Rondo alla turca from the sonata KV 331
  maple.mid                         Scott Joplin (1868-1917), Maple Leaf Rag. Typeset by Chris Sawer
In those files every note is equally loud and exactly on the beat. This script adds what a pianist does: how loud each note is (the tune above
the rest, phrases that rise and fall), a tempo that breathes, chords that are not struck all at once, and the pedal.
Written into source/GMFluidSynth_gml/datafiles as fs_piano_*.mid: the right hand on channel 0, the left on channel 1. The time runs at a steady
120 beats a minute, as in a recording: half a second is one beat.
"""
import os
import random
import struct

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "source", "GMFluidSynth_gml", "datafiles")
PPQ = 480


def read(path):
    """[(start, length, key, hand)] in quarter notes; hand 0 right, 1 left"""
    d = open(path, "rb").read()
    ppq, p, notes, hand = struct.unpack(">H", d[12:14])[0], 14, [], -2
    while p < len(d):
        end = p + 8 + struct.unpack(">I", d[p + 4:p + 8])[0]
        p, t, status, on, hand = p + 8, 0, 0, {}, hand + 1

        def number(p):
            v = 0
            while True:
                b = d[p]
                p, v = p + 1, v << 7 | b & 127
                if b < 128:
                    return v, p
        while p < end:
            n, p = number(p)
            t += n
            if d[p] & 128:
                status, p = d[p], p + 1
            if status == 0xFF:
                n, p = number(p + 1)
                p += n
            elif status in (0xF0, 0xF7):
                n, p = number(p)
                p += n
            elif status >> 4 in (12, 13):
                p += 1
            else:
                key, v = d[p], d[p + 1]
                p += 2
                if status >> 4 in (8, 9):
                    if key in on:
                        notes.append((on[key] / ppq, max(0.05, (t - on.pop(key)) / ppq), key, hand))
                    if status >> 4 == 9 and v:
                        on[key] = t
    notes.sort()
    return notes


def curve(points, x):
    for (a, u), (b, v) in zip(points, points[1:]):
        if x < b:
            return u + (v - u) * max(0.0, (x - a) / (b - a))
    return points[-1][1]


def play(name, source, title, bar, tempo, loud, phrase, breath, touch, tune, pedal, slow_ends=(), roll=0.006, volume=112):
    """bar: quarters in a bar. tempo, loud: [(bar, quarters a minute)] and [(bar, velocity)], straight lines between them.
    phrase: bars in a phrase; breath: how much its middle moves on. touch(note, place in the bar) -> (louder or softer, how long it is held).
    tune: how much louder the top note is. pedal(bar) -> where in the bar it is changed, or ()"""
    rnd = random.Random(7)
    notes = read(os.path.join(HERE, "assets", "mutopia", source))
    last = max(s + l for s, l, _, _ in notes)

    def speed(q):
        b = q / bar
        x = (b % phrase) / phrase
        v = curve(tempo, b + 1) * (1 - breath + 2 * breath * (4 * x * (1 - x)) ** 0.7)
        for at, how in slow_ends:                   # slower towards the end of these bars
            if at - 1 <= b + 1 < at + 1:
                v *= 1 - how * (1 - abs(b + 1 - at)) ** 1.5 if b + 1 >= at - 1 else 1
        return v
    # the time of every 1/48 of a quarter
    clock, q = [1.0], 0
    while q / 48 < last + 8:
        clock.append(clock[-1] + 60 / speed(q / 48) / 48)
        q += 1

    def at(q):
        i = int(q * 48)
        return clock[i] + (clock[i + 1] - clock[i]) * (q * 48 - i)
    groups = {}
    for n in notes:
        groups.setdefault((round(n[0] * 96), n[3]), []).append(n)
    ev = [[], []]
    for (_, hand), chord in sorted(groups.items()):
        chord.sort(key=lambda n: n[2])
        sag = rnd.gauss(0, 0.004)
        for i, (s, l, key, _) in enumerate(chord):
            b = s / bar + 1
            x = ((b - 1) % phrase) / phrase
            add, hold = touch(s % bar, l, key, hand, b, i, len(chord))
            v = curve(loud, b) + add + 5 * (4 * x * (1 - x)) - 2 + rnd.gauss(0, 2.0)
            if hand == 0:
                v += tune if i == len(chord) - 1 else -4
                v += (key - 74) * 0.18
            t0 = at(s) + sag + roll * (i if hand == 1 else i * 0.6) - (0.008 if hand == 0 and i == len(chord) - 1 else 0)
            t1 = at(s) + (at(s + l) - at(s)) * hold
            ev[hand].append((max(0.0, t0), max(t1, t0 + 0.045), key, int(max(8, min(124, v)))))
    # the same key again: the first note ends before the second begins, whichever hand plays it
    by_key = {}
    for h in (0, 1):
        for i, n in enumerate(ev[h]):
            by_key.setdefault(n[2], []).append((n[0], h, i))
    for seq in by_key.values():
        seq.sort()
        for (_, h, i), (t, _, _) in zip(seq, seq[1:]):
            s, e, k, v = ev[h][i]
            ev[h][i] = (s, max(s + 0.02, min(e, t - 0.012)), k, v)
    tick = lambda t: int(round(t * 2 * PPQ))
    tracks = [[(0, b"\xFF\x03" + bytes([len(title)]) + title.encode()), (0, b"\xFF\x51\x03" + (500000).to_bytes(3, "big"))]]
    for h in (0, 1):
        t = [(0, bytes([0xC0 | h, 0])), (0, bytes([0xB0 | h, 7, volume])), (0, bytes([0xB0 | h, 10, 68 if h == 0 else 58])), (0, bytes([0xB0 | h, 91, 52])), (0, bytes([0xB0 | h, 93, 0]))]
        for s, e, k, v in ev[h]:
            t += [(tick(s), bytes([0x90 | h, k, v])), (tick(e), bytes([0x80 | h, k, 0]))]
        for b in range(int(last / bar) + 1):
            for place in pedal(b + 1):
                w = at(b * bar + place)
                t += [(tick(max(0, w - 0.005)), bytes([0xB0 | h, 64, 0])), (tick(w + 0.07), bytes([0xB0 | h, 64, 127]))]
        t.append((tick(at(last) + 2.5), bytes([0xB0 | h, 64, 0])))
        tracks.append(t)
    d = b"MThd" + struct.pack(">IHHH", 6, 1, len(tracks), PPQ)
    for t in tracks:
        body, before = b"", 0
        t.sort(key=lambda e: (e[0], 0 if e[1][0] >> 4 == 8 else 1))
        for w, b in t:
            n, v = w - before, []
            before = w
            v.append(n & 127)
            while n > 127:
                n >>= 7
                v.append(n & 127 | 128)
            body += bytes(reversed(v)) + b
        body += b"\0\xFF\x2F\0"
        d += b"MTrk" + struct.pack(">I", len(body)) + body
    open(os.path.join(OUT, name), "wb").write(d)
    vs = [v for h in ev for *_, v in h]
    print("%-28s %4d notes, %5.1f s, velocities %d to %d" % (name, len(vs), at(last), min(vs), max(vs)))


# ---------------------------------------------------------------- Clair de lune: 72 bars of 9/8, very quiet, it moves on in the middle
def clair(place, length, key, hand, b, i, n):
    if 27 <= b < 51:                                # broken chords below a singing tune
        if hand == 1:
            return (2 if i == 0 and place < 0.1 else -9), 1.0
        return (3 if length >= 0.7 else -10), 1.0
    if hand == 1:
        return -6, 1.0
    return (2 if length > 1 else 0), 1.0


play("fs_piano_clair.mid", "debussy_Ste_Bergamesq_Clair.mid", "Clair de lune", 4.5,
     tempo=[(1, 60), (9, 64), (15, 66), (19, 74), (25, 70), (27, 80), (37, 90), (41, 92), (43, 80), (50, 66), (51, 60), (66, 58), (70, 50), (73, 40)],
     loud=[(1, 44), (4, 50), (9, 50), (14, 46), (15, 48), (19, 56), (24, 76), (25, 62), (27, 48), (31, 54), (37, 62), (40, 80), (41.9, 82), (43, 58), (50, 46), (51, 38), (59, 46), (66, 40), (73, 28)],
     phrase=4, breath=0.07, touch=clair, tune=13,
     pedal=lambda b: (0, 1.5, 3) if 27 <= b < 51 else ((0, 3) if 19 <= b < 27 else (0,)),
     slow_ends=[(9, 0.12), (15, 0.18), (27, 0.25), (43, 0.15), (51, 0.25), (66, 0.15)], roll=0.012, volume=122)


# ---------------------------------------------------------------- Fantaisie-Impromptu: 138 bars of 2/2: a storm, a song, the storm again
def storm(place, length, key, hand, b, i, n):
    beat = place % 1.0
    if 41 <= b < 83:                                # the song
        if hand == 1:
            return (3 if place % 2 < 0.05 else -13), 1.0
        return (4 if length >= 0.9 else -1), 1.0
    if hand == 1:
        return (3 if place % 2 < 0.05 else (-7 if beat < 0.05 else -13)), 1.0
    return (9 if beat < 0.05 else -4) if length < 0.4 else 7, 1.02


play("fs_piano_fantaisie.mid", "chopin_fantaisie-impromptu.mid", "Fantaisie-Impromptu", 4.0,
     tempo=[(1, 132), (3, 148), (5, 160), (13, 164), (25, 162), (37, 166), (40, 140), (41, 92), (43, 88), (60, 84), (80, 80), (82.5, 60), (83, 158), (95, 166), (119, 170), (129, 150), (135, 104), (139, 60)],
     loud=[(1, 98), (3, 70), (5, 62), (7, 70), (8.9, 84), (9, 64), (12, 78), (13, 84), (17, 78), (21, 90), (25, 66), (29, 74), (33, 84), (36, 100), (37, 104), (40, 88), (41, 72), (43, 62), (59, 70), (72, 66), (82, 46), (83, 64), (90, 80),
           (95, 86), (103, 92), (112, 100), (119, 108), (126, 96), (129, 70), (135, 50), (139, 34)],
     phrase=4, breath=0.045, touch=storm, tune=9, pedal=lambda b: (0, 2), slow_ends=[(5, 0.10), (43, 0.12), (83, 0.20)], roll=0.005)


# ---------------------------------------------------------------- Maple Leaf Rag: 144 bars of 2/4 with every repeat, A A B B A C C D D
def rag(place, length, key, hand, b, i, n):
    if hand == 1:                                   # low note, chord, low note, chord
        strong = place % 1.0 < 0.05
        return (6 if strong else -7), (0.80 if strong else 0.60)
    off = place % 0.5 > 0.05                        # the notes beside the beat are what makes it a rag
    return (6 if off else 0) - (8 if length < 0.2 and n == 1 else 0), 0.86 if length < 0.6 else 0.92


play("fs_piano_maple.mid", "maple.mid", "Maple Leaf Rag", 2.0,
     tempo=[(1, 96), (17, 98), (80, 98), (81, 96), (113, 100), (142, 100), (145, 84)],
     loud=[(1, 84), (5, 78), (7, 66), (9, 92), (16.9, 88), (17, 80), (23, 68), (25, 90), (33, 72), (48.9, 80), (49, 78), (64.9, 90), (65, 82), (73, 92), (81, 88), (112, 92), (113, 86), (129, 94), (145, 100)],
     phrase=4, breath=0.012, touch=rag, tune=10, pedal=lambda b: (), slow_ends=[(145, 0.15)], roll=0.003)


# ---------------------------------------------------------------- The "Revolutionary" Etude: 84 bars of 4/4. The left hand never rests
def revolution(place, length, key, hand, b, i, n):
    beat = place % 1.0
    if hand == 1:                                   # runs: the first of each four carries them
        lead = 5 if place % 2 < 0.05 else (0 if beat < 0.05 else -8)
        return lead + (2 if n > 1 else 0), 1.0
    if length < 0.3:                                # the short chord before the long one
        return -7, 0.75
    return (7 if length >= 1 else 1), (0.95 if length > 0.4 else 0.8)


play("fs_piano_revolution.mid", "chopin_op-10-12.mid", "Revolutionary Etude", 4.0,
     tempo=[(1, 150), (3, 158), (9, 164), (10, 156), (25, 162), (37, 168), (41, 152), (43, 160), (50, 158), (65, 166), (73, 156), (77, 138), (81, 120), (81.5, 164), (83, 150), (84, 96), (85, 70)],
     loud=[(1, 108), (1.6, 92), (3, 106), (5, 96), (7, 104), (9, 92), (10, 88), (13, 94), (15, 80), (18, 96), (21, 92), (27, 104), (29, 96), (33, 90), (37, 108), (41, 106), (45, 98), (49, 88), (53, 92), (57, 98), (61, 104),
           (65, 106), (71, 96), (75, 78), (78, 58), (80.9, 50), (81, 110), (83, 116), (85, 116)],
     phrase=2, breath=0.035, touch=revolution, tune=8, pedal=lambda b: (0, 1, 2, 3) if b not in (9, 41, 81) else (0, 2), slow_ends=[(41, 0.10), (81, 0.15)], roll=0.004)


# ---------------------------------------------------------------- Rondo alla turca: 127 bars of 2/4 that begin with half a bar
def turkish(place, length, key, hand, b, i, n):
    strong = abs(place - 1.0) < 0.05                # the file begins with the four notes before the first bar
    big = 25 <= b < 33 or 57 <= b < 65 or b >= 89   # the band with its drums
    if hand == 1:
        return (7 if strong else -8) + (4 if big else 0), 0.62 if length >= 0.45 else 0.9
    if n > 1 or length >= 0.45:
        return (5 if strong else 0), 0.72
    return (4 if strong else (-3 if place % 0.5 < 0.05 else -6)), 0.92


play("fs_piano_turca.mid", "mozart_KV331_3_RondoAllaTurca.mid", "Rondo alla turca", 2.0,
     tempo=[(1, 134), (25, 138), (33, 140), (57, 138), (65, 136), (89, 142), (97, 144), (122, 146), (126, 132), (129, 110)],
     loud=[(1, 66), (6, 78), (9, 70), (17, 66), (22, 76), (25, 74), (25.4, 100), (33, 98), (33.4, 68), (41, 82), (49, 70), (57, 74), (57.4, 100), (65, 98), (65.4, 66), (73, 76), (81, 66), (88, 78), (89.4, 104), (97, 104), (105, 92), (110, 80),
           (117, 98), (124, 110), (129, 114)],
     phrase=4, breath=0.012, touch=turkish, tune=9, pedal=lambda b: (1,) if 25 <= b < 33 or 57 <= b < 65 or b >= 97 else (), slow_ends=[(128, 0.15)], roll=0.003)
