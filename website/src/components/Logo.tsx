export function Logo() {
  return (
    <span className="logo">
      <svg width="40" height="28" viewBox="0 0 40 28" aria-hidden="true">
        <circle cx="14" cy="14" r="12" fill="var(--dd-pink)" />
        <circle cx="26" cy="14" r="12" fill="var(--dd-blue)" fillOpacity="0.85" />
      </svg>
      <span className="logo-word">double dat</span>
    </span>
  );
}
