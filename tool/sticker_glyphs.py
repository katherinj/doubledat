"""Extracts Fredoka Bold letter outlines for sticker headings and the logo (DD-DSS-003 section 4.4).

Usage: python3 tool/sticker_glyphs.py Fredoka-Bold.ttf out.json [characters]

The website keeps only the letters headings use, so the page stays small:
python3 tool/sticker_glyphs.py Fredoka-Bold.ttf website/src/sticker-glyphs.json \
  "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz .,!?'’&"

Each letter gets `w` (advance width), `d` (the full outline) and, when it has holes, `o` (the outer shapes only).
The colored edge is drawn from `o`, which is what keeps letter holes filled. `A` and `4` have none: Fredoka draws them as overlapping strokes, and the
edge is thick enough to cover the gap. Units are 1/1000 of the font size, with
y pointing down and 0 on the baseline. Standard library only.
"""

import json
import struct
import sys

CHARS = [chr(c) for c in range(0x20, 0x7F)] + list("’‘“”–…")


# The edge doesn't quite close the middle of "C", which left a dot of shadow showing. A small square there fills it.
PLUGS = {"C": "M300 -360L340 -360L340 -320L300 -320Z"}


class Font:
    def __init__(self, path):
        self.data = open(path, "rb").read()
        count = self.u16(4)
        self.tables = {
            self.data[12 + 16 * i : 16 + 16 * i].decode(): self.u32(20 + 16 * i) for i in range(count)
        }
        if self.u16(self.tables["head"] + 18) != 1000:
            sys.exit("expected 1000 units per em")
        self.long_loca = self.s16(self.tables["head"] + 50) == 1
        self.metrics = self.u16(self.tables["hhea"] + 34)
        self.cmap = self.read_cmap()

    def u16(self, at):
        return struct.unpack_from(">H", self.data, at)[0]

    def s16(self, at):
        return struct.unpack_from(">h", self.data, at)[0]

    def u32(self, at):
        return struct.unpack_from(">I", self.data, at)[0]

    def read_cmap(self):
        base = self.tables["cmap"]
        for i in range(self.u16(base + 2)):
            at = base + self.u32(base + 8 + 8 * i)
            if self.u16(at) != 4:
                continue
            segs = self.u16(at + 6) // 2
            found = {}
            for s in range(segs):
                end = self.u16(at + 14 + 2 * s)
                start = self.u16(at + 16 + 2 * segs + 2 * s)
                delta = self.u16(at + 16 + 4 * segs + 2 * s)
                range_at = at + 16 + 6 * segs + 2 * s
                offset = self.u16(range_at)
                for code in range(start, min(end, 0xFFFE) + 1):
                    glyph = code if offset == 0 else self.u16(range_at + offset + 2 * (code - start))
                    if glyph:
                        found[code] = (glyph + delta) & 0xFFFF
            return found
        sys.exit("no format 4 cmap")

    def advance(self, glyph):
        return self.u16(self.tables["hmtx"] + 4 * min(glyph, self.metrics - 1))

    def contours(self, glyph):
        """Lists of (x, y, on_curve) points."""
        loca = self.tables["loca"]
        if self.long_loca:
            start, end = self.u32(loca + 4 * glyph), self.u32(loca + 4 * glyph + 4)
        else:
            start, end = 2 * self.u16(loca + 2 * glyph), 2 * self.u16(loca + 2 * glyph + 2)
        if start == end:
            return []
        at = self.tables["glyf"] + start
        count = self.s16(at)
        return self.simple(at + 10, count) if count >= 0 else self.composite(at + 10)

    def simple(self, at, count):
        ends = [self.u16(at + 2 * i) for i in range(count)]
        at += 2 * count
        at += 2 + self.u16(at)
        flags = []
        while len(flags) <= ends[-1]:
            flag = self.data[at]
            at += 1
            repeat = 0
            if flag & 8:
                repeat = self.data[at]
                at += 1
            flags += [flag] * (repeat + 1)
        axes = []
        for short, same in ((2, 16), (4, 32)):
            value, values = 0, []
            for flag in flags:
                if flag & short:
                    value += self.data[at] if flag & same else -self.data[at]
                    at += 1
                elif not flag & same:
                    value += self.s16(at)
                    at += 2
                values.append(value)
            axes.append(values)
        points = [(x, y, bool(f & 1)) for x, y, f in zip(*axes, flags)]
        starts = [0] + [e + 1 for e in ends[:-1]]
        return [points[s : e + 1] for s, e in zip(starts, ends)]

    def composite(self, at):
        result = []
        while True:
            flags, glyph = self.u16(at), self.u16(at + 2)
            at += 4
            if not flags & 2 or flags & (8 | 64 | 128):
                sys.exit("unsupported composite glyph")
            if flags & 1:
                dx, dy = self.s16(at), self.s16(at + 2)
                at += 4
            else:
                dx, dy = struct.unpack_from(">bb", self.data, at)
                at += 2
            result += [[(x + dx, y + dy, on) for x, y, on in c] for c in self.contours(glyph)]
            if not flags & 32:
                return result


def area(points):
    return sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(points, points[1:] + points[:1])) / 2


def path(points):
    """Quadratic outline as absolute SVG path data. Two control points in a row have an implied point between them."""
    full = []
    for a, b in zip(points, points[1:] + points[:1]):
        full.append(a)
        if not a[2] and not b[2]:
            full.append(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, True))
    first = next(i for i, p in enumerate(full) if p[2])
    full = full[first:] + full[: first + 1]
    xy = lambda p: f"{round(p[0])} {round(-p[1])}"
    out, i = [f"M{xy(full[0])}"], 1
    while i < len(full):
        if full[i][2]:
            out.append(f"L{xy(full[i])}")
            i += 1
        else:
            out.append(f"Q{xy(full[i])} {xy(full[i + 1])}")
            i += 2
    return "".join(out) + "Z"


def main():
    font = Font(sys.argv[1])
    glyphs = {}
    for char in sys.argv[3] if len(sys.argv) > 3 else CHARS:
        glyph = font.cmap.get(ord(char))
        if glyph is None:
            sys.exit(f"the font has no {char!r}")
        contours = font.contours(glyph)
        entry = {"w": font.advance(glyph), "d": "".join(map(path, contours))}
        # TrueType draws outer shapes clockwise (negative area) and holes the other way.
        outer = [c for c in contours if area(c) < 0]
        plug = PLUGS.get(char, "")
        if len(outer) < len(contours) or plug:
            entry["o"] = "".join(map(path, outer)) + plug
        glyphs[char] = entry
    with open(sys.argv[2], "w", encoding="utf-8") as out:
        json.dump(glyphs, out, ensure_ascii=False, indent=0, separators=(",", ":"))
        out.write("\n")


main()
