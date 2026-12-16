import { Fragment } from "react";

/** Outlined sticker lettering. Each line is drawn three times in CSS, which is why it needs its text as data. */
export function Sticker({ lines, className = "" }: { lines: string[]; className?: string }) {
  return (
    <span className={`sticker ${className}`.trim()}>
      {lines.map((line, index) => (
        <Fragment key={line}>
          {index > 0 && " "}
          <span className="sticker-line" data-text={line}>
            {line}
          </span>
        </Fragment>
      ))}
    </span>
  );
}
