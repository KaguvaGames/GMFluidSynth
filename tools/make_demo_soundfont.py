"""Cuts the demo's small SoundFont out of MuseScore_General.sf3 (MIT licence, see datafiles/fs_demo_orchestra_LICENSE.txt).

    python tools/make_demo_soundfont.py <MuseScore_General.sf3>

The original (38 MB, 0.2 of 2020-05-13) is at https://ftp.osuosl.org/pub/musescore/soundfont/MuseScore_General/
The samples are copied as they are (Ogg Vorbis): only presets, instruments and samples that nothing uses are left out.
"""
import os
import struct
import sys

KEEP = [(0, 0), (0, 4), (0, 8), (0, 13), (0, 19), (0, 32), (0, 45), (0, 46), (0, 47), (0, 48), (0, 60), (0, 73), (128, 0)]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source", "GMFluidSynth_gml", "datafiles", "fs_demo_orchestra.sf3")
INSTRUMENT, SAMPLE = 41, 53         # generators that point at an instrument / a sample


def chunks(d):
    info, c, p = b"", {}, 12
    while p < len(d):
        n = struct.unpack("<I", d[p + 4:p + 8])[0]
        q, end = p + 12, p + 8 + n
        if d[p + 8:p + 12] == b"INFO":
            info = d[p:end + (n & 1)]
        while q < end:
            m = struct.unpack("<I", d[q + 4:q + 8])[0]
            c[d[q:q + 4].decode()] = d[q + 8:q + 8 + m]
            q += 8 + m + (m & 1)
        p = end + (n & 1)
    return info, c


def rows(b, n):
    return [b[i:i + n] for i in range(0, len(b), n)]


def u16(b, at):
    return struct.unpack_from("<H", b, at)[0]


def zones(bags, gens, mods, first, last):
    """[(generators, modulators)] of the bags first..last-1"""
    return [(gens[u16(bags[i], 0):u16(bags[i + 1], 0)], mods[u16(bags[i], 2):u16(bags[i + 1], 2)]) for i in range(first, last)]


def pack(heads, all_zones, head_at, end_name, head_size):
    """head records (with the bag index at head_at), and the bag / modulator / generator lists behind them"""
    h, bag, mod, gen, nb, nm, ng = b"", b"", b"", b"", 0, 0, 0
    for head, zs in zip(heads, all_zones):
        h += head[:head_at] + struct.pack("<H", nb) + head[head_at + 2:]
        for g, m in zs:
            bag += struct.pack("<HH", ng, nm)
            nb, ng, nm = nb + 1, ng + len(g), nm + len(m)
            gen += b"".join(g)
            mod += b"".join(m)
    last = bytearray(head_size)
    last[:len(end_name)] = end_name
    struct.pack_into("<H", last, head_at, nb)
    return h + bytes(last), bag + struct.pack("<HH", ng, nm), mod + bytes(10), gen + bytes(4)


def main(path):
    info, c = chunks(open(path, "rb").read())
    ph, pb, pm, pg = rows(c["phdr"], 38), rows(c["pbag"], 4), rows(c["pmod"], 10), rows(c["pgen"], 4)
    ih, ib, im, ig, sh = rows(c["inst"], 22), rows(c["ibag"], 4), rows(c["imod"], 10), rows(c["igen"], 4), rows(c["shdr"], 46)
    presets = sorted((i for i in range(len(ph) - 1) if (u16(ph[i], 22), u16(ph[i], 20)) in KEEP), key=lambda i: (u16(ph[i], 22), u16(ph[i], 20)))
    pz = [zones(pb, pg, pm, u16(ph[i], 24), u16(ph[i + 1], 24)) for i in presets]
    insts, samples = [], []

    def number(seen, i):
        if i not in seen:
            seen.append(i)
        return seen.index(i)

    def point(zs, oper, seen):
        return [([struct.pack("<HH", oper, number(seen, u16(g, 2))) if u16(g, 0) == oper else g for g in gs], ms) for gs, ms in zs]

    pz = [point(z, INSTRUMENT, insts) for z in pz]
    iz = [zones(ib, ig, im, u16(ih[i], 20), u16(ih[i + 1], 20)) for i in insts]
    iz = [point(z, SAMPLE, samples) for z in iz]
    # stereo pairs stay together
    i = 0
    while i < len(samples):
        s = sh[samples[i]]
        if u16(s, 44) & 0xF in (2, 4) and u16(s, 42) < len(sh) - 1:
            number(samples, u16(s, 42))
        i += 1
    smpl, heads = b"", b""
    for i in samples:
        s = sh[i]
        a, b, la, lb = struct.unpack_from("<IIII", s, 20)       # in an .sf3 these are bytes, and the loop counts from the sample's start
        link = samples.index(u16(s, 42)) if u16(s, 44) & 0xF in (2, 4) else 0
        heads += s[:20] + struct.pack("<IIII", len(smpl), len(smpl) + b - a, la, lb) + s[36:42] + struct.pack("<H", link) + s[44:]
        smpl += c["smpl"][a:b]
    heads += b"EOS".ljust(46, b"\0")
    smpl += b"\0" * (len(smpl) & 1)
    P, PB, PM, PG = pack([ph[i] for i in presets], pz, 24, b"EOP", 38)
    I, IB, IM, IG = pack([ih[i] for i in insts], iz, 20, b"EOI", 22)

    def chunk(name, body):
        return name + struct.pack("<I", len(body)) + body + b"\0" * (len(body) & 1)

    pdta = b"".join(chunk(n, b) for n, b in ((b"phdr", P), (b"pbag", PB), (b"pmod", PM), (b"pgen", PG), (b"inst", I), (b"ibag", IB), (b"imod", IM), (b"igen", IG), (b"shdr", heads)))
    body = b"sfbk" + info + chunk(b"LIST", b"sdta" + chunk(b"smpl", smpl)) + chunk(b"LIST", b"pdta" + pdta)
    open(OUT, "wb").write(chunk(b"RIFF", body))
    print("%d presets, %d instruments, %d samples, %.2f MB" % (len(presets), len(insts), len(samples), (len(body) + 8) / 1048576))
    size = {}
    for k, i in enumerate(presets):
        used = {u16(g, 2) for gs, _ in pz[k] for g in gs if u16(g, 0) == INSTRUMENT}
        smp = {u16(g, 2) for n in used for gs, _ in iz[n] for g in gs if u16(g, 0) == SAMPLE}
        t = sum(struct.unpack_from("<I", sh[samples[x]], 24)[0] - struct.unpack_from("<I", sh[samples[x]], 20)[0] for x in smp)
        print("  %3d:%-3d %-22s %7.0f KB, %d samples" % (u16(ph[i], 22), u16(ph[i], 20), ph[i][:20].split(b"\0")[0].decode(), t / 1024, len(smp)))


main(sys.argv[1])
