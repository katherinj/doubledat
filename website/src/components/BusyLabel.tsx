/** A button's label. While `busy`, dots stand in for it; the label stays in place as the button's name and width. */
export function BusyLabel({ busy, label }: { busy: boolean; label: string }) {
  return (
    <>
      <span className={busy ? "button-label is-loading" : "button-label"}>{label}</span>
      {busy && (
        <span className="loading-dots" aria-hidden="true">
          <span />
          <span />
          <span />
        </span>
      )}
    </>
  );
}
