import glyphData from "../sticker-glyphs.json";

type Glyph = { w: number; d: string; o?: string };

const glyphs: Record<string, Glyph | undefined> = glyphData;

/** In thousandths of the font size, like the letter outlines. */
const ascent = 950;
const lineHeight = 1120;

/**
 * Sticker lettering, drawn from letter outlines instead of live text so the font can't be swapped. The edge and the
 * shadow use only each letter's outer shape (`o`), so letter holes are always filled with the edge color.
 */
export function Sticker({ lines, className = "" }: { lines: string[]; className?: string }) {
  const letters = lines.flatMap((line, row) => {
    let x = 0;
    return [...line].map((char, index) => {
      const glyph = glyphs[char];
      if (!glyph) throw new Error(`no sticker outline for "${char}": run tool/sticker_glyphs.py`);
      const letter = { key: `${row}-${index}`, glyph, place: `translate(${x} ${ascent + row * lineHeight})` };
      x += glyph.w;
      return { ...letter, end: x };
    });
  });
  const width = Math.max(...letters.map((letter) => letter.end));
  const height = lines.length * lineHeight;
  const shapes = (outline: (glyph: Glyph) => string) =>
    letters.map(({ key, glyph, place }) => glyph.d && <path key={key} transform={place} d={outline(glyph)} />);

  return (
    <span className={`sticker ${className}`.trim()}>
      <svg
        viewBox={`0 0 ${width} ${height}`}
        style={{ width: `${width / 1000}em`, aspectRatio: `${width} / ${height}` }}
        aria-hidden="true"
      >
        <g className="sticker-shadow">{shapes((glyph) => glyph.o ?? glyph.d)}</g>
        <g className="sticker-edge">{shapes((glyph) => glyph.o ?? glyph.d)}</g>
        <g className="sticker-letters">{shapes((glyph) => glyph.d)}</g>
      </svg>
      <span className="visually-hidden">{lines.join(" ")}</span>
    </span>
  );
}
