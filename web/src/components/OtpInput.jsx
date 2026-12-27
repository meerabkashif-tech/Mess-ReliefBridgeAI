import { useRef } from "react";

// 6 alag boxes: digit likhte hi agle box par jata hai, paste bhi chalta hai.
export default function OtpInput({ value, onChange }) {
  const refs = useRef([]);

  const setDigit = (i, v) => {
    const next = [...value];
    next[i] = v;
    onChange(next);
  };

  const handleChange = (i, v) => {
    if (!/^\d?$/.test(v)) return;
    setDigit(i, v);
    if (v && i < 5) refs.current[i + 1]?.focus();
  };

  const handleKeyDown = (i, e) => {
    if (e.key === "Backspace" && !value[i] && i > 0) refs.current[i - 1]?.focus();
  };

  const handlePaste = (e) => {
    const digits = e.clipboardData.getData("text").replace(/\D/g, "").slice(0, 6);
    if (!digits) return;
    e.preventDefault();
    const next = ["", "", "", "", "", ""];
    digits.split("").forEach((d, i) => (next[i] = d));
    onChange(next);
    refs.current[Math.min(digits.length, 5)]?.focus();
  };

  return (
    <div className="otp" onPaste={handlePaste}>
      {value.map((d, i) => (
        <input
          key={i}
          ref={(el) => (refs.current[i] = el)}
          value={d}
          maxLength={1}
          inputMode="numeric"
          autoComplete="one-time-code"
          aria-label={`OTP digit ${i + 1}`}
          onChange={(e) => handleChange(i, e.target.value)}
          onKeyDown={(e) => handleKeyDown(i, e)}
        />
      ))}
    </div>
  );
}
