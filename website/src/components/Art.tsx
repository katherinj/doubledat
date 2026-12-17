// Drawn decoration. All of it is hidden from screen readers.

const ink = "var(--dd-ink)";
const heartPath = "M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10Z";
const sparkPath = "M12 1c1 7 4 10 11 11-7 1-10 4-11 11-1-7-4-10-11-11 7-1 10-4 11-11Z";

export function Heart({ color = "yellow" }: { color?: "yellow" | "pink" }) {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d={heartPath} fill={`var(--dd-${color})`} stroke={ink} strokeWidth="2.2" strokeLinejoin="round" />
    </svg>
  );
}

export function Cross() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M5 5l14 14M19 5L5 19" stroke={ink} strokeWidth="3.5" strokeLinecap="round" />
    </svg>
  );
}

export function Share() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path
        d="M12 15V4M7 9l5-5 5 5M5 13v6a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-6"
        fill="none"
        stroke="currentColor"
        strokeWidth="2.6"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}

/** The arrow on dropdowns. */
export function Chevron() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path
        d="M5 9l7 7 7-7"
        fill="none"
        stroke={ink}
        strokeWidth="3.5"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}

export function Check() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M5 13l5 5 9-11" fill="none" stroke={ink} strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

export function Star() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d={sparkPath} fill={ink} />
    </svg>
  );
}

export function Spark({ color, top, left, right }: { color: string; top: string; left?: string; right?: string }) {
  return (
    <svg className="spark" style={{ top, left, right }} viewBox="0 0 24 24" aria-hidden="true">
      <path d={sparkPath} fill={`var(--dd-${color})`} stroke={ink} strokeWidth="2" strokeLinejoin="round" />
    </svg>
  );
}

export function Pin() {
  return (
    <svg width="26" height="34" viewBox="0 0 26 34" aria-hidden="true">
      <path
        d="M13 32C6 23 2 18 2 12.500a11 11 0 0 1 22 0C24 18 20 23 13 32Z"
        fill="var(--dd-pink)"
        stroke={ink}
        strokeWidth="2.5"
        strokeLinejoin="round"
      />
      <circle cx="13" cy="12.5" r="4" fill="var(--dd-white)" stroke={ink} strokeWidth="2" />
    </svg>
  );
}

/** The heart is a stamp sealing the envelope: centered on the flap's tip (57, 48), 115% size, tilted -12 degrees. */
export function Envelope({ className }: { className: string }) {
  return (
    <svg className={className} viewBox="0 0 120 90" aria-hidden="true">
      <rect x="9" y="9" width="104" height="74" rx="8" fill={ink} />
      <rect x="5" y="5" width="104" height="74" rx="8" fill="var(--dd-cream)" stroke={ink} strokeWidth="4" />
      <path d="M7 9 57 48 107 9" fill="none" stroke={ink} strokeWidth="4" strokeLinejoin="round" />
      <path
        transform="rotate(-12 57 48) translate(57 48) scale(1.15) translate(-57 -63)"
        d="M57 58C48 50 40 58 49 66L57 73 65 66C74 58 66 50 57 58Z"
        fill="var(--dd-pink)"
        stroke={ink}
        strokeWidth="3.5"
        strokeLinejoin="round"
      />
    </svg>
  );
}

export function Glasses({ className }: { className: string }) {
  const glass = (color: string) => (
    <g stroke={ink} strokeWidth="4" strokeLinecap="round" strokeLinejoin="round">
      <path d="M-28 0h56C22 17 10 23 0 23S-22 17-28 0Z" fill={color} />
      <path d="M0 23v39M-15 64c8-4 22-4 30 0" fill="none" />
    </g>
  );
  return (
    <svg className={className} viewBox="0 0 140 110" aria-hidden="true">
      <g transform="translate(36 34) rotate(-20)">{glass("var(--dd-yellow)")}</g>
      <g transform="translate(104 30) rotate(7)">{glass("var(--dd-pink)")}</g>
      <path d="M56 12l-7-8M69 9V2M81 11l6-8" stroke={ink} strokeWidth="4" strokeLinecap="round" />
    </svg>
  );
}
