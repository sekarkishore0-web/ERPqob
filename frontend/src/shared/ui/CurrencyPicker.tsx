// DDC-CWICR-OE: DataDrivenConstruction · OpenConstructionERP
// Copyright (c) 2026 Artem Boiko / DataDrivenConstruction
// India-only installation: INR is the sole selectable and persisted currency.
import { useEffect } from 'react';

export interface CurrencyPickerProps {
  value: string;
  onChange: (code: string) => void;
  label?: string;
  selectClassName?: string;
  id?: string;
  disabled?: boolean;
}

const DEFAULT_SELECT_CLASS =
  'h-10 w-full rounded-lg border border-border bg-surface-primary px-3 text-sm text-content-primary transition-all duration-fast ease-oe focus:outline-none focus:ring-2 focus:ring-oe-blue focus:border-transparent hover:border-content-tertiary cursor-pointer appearance-none';

export function CurrencyPicker({
  value,
  onChange,
  label,
  selectClassName,
  id,
  disabled = false,
}: CurrencyPickerProps) {
  useEffect(() => {
    if (value !== 'INR') onChange('INR');
  }, [value, onChange]);

  return (
    <div className="flex flex-col gap-1.5">
      {label && (
        <label htmlFor={id} className="text-sm font-medium text-content-primary">
          {label}
        </label>
      )}
      <select
        id={id}
        value="INR"
        onChange={() => onChange('INR')}
        disabled={disabled}
        className={selectClassName ?? DEFAULT_SELECT_CLASS}
      >
        <option value="INR">INR (₹) — Indian Rupee</option>
      </select>
    </div>
  );
}
