// Drawn decoration. All of it is hidden from screen readers.

const ink = "var(--dd-ink)";
const heartPath = "M12 20.5C5 15.5 3 12 3 8.700a4.7 4.7 0 0 1 9-2 4.7 4.7 0 0 1 9 2c0 3.3-2 6.8-9 11.800Z";
const sparkPath = "M12 1c1 7 4 10 11 11-7 1-10 4-11 11-1-7-4-10-11-11 7-1 10-4 11-11Z";

export function Heart() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d={heartPath} fill="var(--dd-yellow)" stroke={ink} strokeWidth="2.5" strokeLinejoin="round" />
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

export function Bookmark() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M5 3h14v18l-7-5-7 5Z" fill="none" stroke={ink} strokeWidth="3" strokeLinejoin="round" />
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

export function Envelope({ className }: { className: string }) {
  return (
    <svg className={className} viewBox="0 0 130 100" aria-hidden="true">
      <rect x="8" y="10" width="118" height="86" rx="10" fill={ink} />
      <rect x="3" y="3" width="118" height="86" rx="10" fill="var(--dd-cream)" stroke={ink} strokeWidth="5" />
      <path d="M5 7l57 43 57-43" fill="none" stroke={ink} strokeWidth="5" strokeLinejoin="round" />
      <g transform="translate(47 52) scale(1.25)">
        <path d={heartPath} fill="var(--dd-pink)" stroke={ink} strokeWidth="3.5" strokeLinejoin="round" />
      </g>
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
