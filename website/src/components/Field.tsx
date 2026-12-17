import { type ReactNode, useId } from "react";
import type { Option } from "../waitlist-locations";
import { Chevron } from "./Art";

type FieldProps = { label: string; name: string; required?: boolean; error?: string; className?: string };
type ControlProps = { id: string; "aria-invalid"?: true; "aria-describedby"?: string };

/** The star is for the eye; screen readers hear "required" from the field itself. */
function LabelText({ label, required }: { label: string; required?: boolean }) {
  return (
    <>
      {label}
      {required && <span aria-hidden="true">{"\u00a0"}*</span>}
    </>
  );
}

export function FieldError({ id, children }: { id: string; children?: string }) {
  return (
    children && (
      <p id={id} className="field-error">
        {children}
      </p>
    )
  );
}

function useControl(error?: string): { control: ControlProps; errorId: string } {
  const id = useId();
  const errorId = `${id}-error`;
  return { control: { id, ...(error && { "aria-invalid": true, "aria-describedby": errorId }) }, errorId };
}

/** A label above a control, with its error below. */
export function Field({
  label,
  required,
  error,
  className = "",
  children,
}: Omit<FieldProps, "name"> & { children: (control: ControlProps) => ReactNode }) {
  const { control, errorId } = useControl(error);
  return (
    <div className={`field ${className}`.trim()}>
      <label htmlFor={control.id}>
        <LabelText label={label} required={required} />
      </label>
      {children(control)}
      <FieldError id={errorId}>{error}</FieldError>
    </div>
  );
}

export function SelectField<Value extends string>({
  name,
  placeholder,
  options,
  value,
  disabled,
  onChange,
  ...field
}: FieldProps & {
  placeholder: string;
  options: readonly Option<Value>[];
  value: Value | "";
  disabled?: boolean;
  onChange: (value: Value | "") => void;
}) {
  return (
    <Field {...field}>
      {(control) => (
        <span className="select">
          <select
            {...control}
            className="control"
            name={name}
            required={field.required}
            disabled={disabled}
            value={value}
            onChange={(event) => onChange(options.find((option) => option.value === event.target.value)?.value ?? "")}
          >
            <option value="" disabled={field.required}>
              {placeholder}
            </option>
            {options.map((option) => (
              <option key={option.value} value={option.value}>
                {option.label}
              </option>
            ))}
          </select>
          <Chevron />
        </span>
      )}
    </Field>
  );
}

export function TextField({
  name,
  placeholder,
  maxLength,
  value,
  onChange,
  ...field
}: FieldProps & { placeholder: string; maxLength: number; value: string; onChange: (value: string) => void }) {
  return (
    <Field {...field}>
      {(control) => (
        <input
          {...control}
          className="control"
          type="text"
          name={name}
          required={field.required}
          placeholder={placeholder}
          maxLength={maxLength}
          value={value}
          onChange={(event) => onChange(event.target.value)}
        />
      )}
    </Field>
  );
}

export function CheckField({
  label,
  name,
  required,
  error,
  checked,
  onChange,
}: FieldProps & { checked: boolean; onChange: (checked: boolean) => void }) {
  const { control, errorId } = useControl(error);
  return (
    <div className="field">
      <label className="check-label" htmlFor={control.id}>
        <input
          {...control}
          type="checkbox"
          name={name}
          required={required}
          checked={checked}
          onChange={(event) => onChange(event.target.checked)}
        />
        <span>
          <LabelText label={label} required={required} />
        </span>
      </label>
      <FieldError id={errorId}>{error}</FieldError>
    </div>
  );
}
