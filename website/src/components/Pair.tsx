/** The logo's two overlapping circles, the page's only decoration. */
export function Pair({ className, size = 120 }: { className?: string; size?: number }) {
  return (
    <svg className={className} width={size} height={(size * 28) / 40} viewBox="0 0 40 28" aria-hidden="true">
      <circle cx="14" cy="14" r="12" fill="var(--dd-pink)" />
      <circle cx="26" cy="14" r="12" fill="var(--dd-blue)" fillOpacity="0.85" />
    </svg>
  );
}
