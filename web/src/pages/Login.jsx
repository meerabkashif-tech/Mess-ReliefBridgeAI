import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { useTranslation } from "react-i18next";
import { Phone, Lock } from "lucide-react";
import Topbar from "../components/Topbar";
import Chip from "../components/Chip";
import OtpInput from "../components/OtpInput";
import { DEMO, setSession, homeForRole } from "../auth";
import { api } from "../api/client";

const EMPTY_OTP = ["", "", "", "", "", ""];

export default function Login() {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const [phone, setPhone] = useState("");
  const [otp, setOtp] = useState(EMPTY_OTP);
  const [step, setStep] = useState("phone");
  const [seconds, setSeconds] = useState(0);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (seconds <= 0) return;
    const timer = setTimeout(() => setSeconds((s) => s - 1), 1000);
    return () => clearTimeout(timer);
  }, [seconds]);

  const cleanPhone = phone.replace(/\s/g, "");
  const fullPhone = "+92" + cleanPhone;
  const mmss = `00:${String(seconds).padStart(2, "0")}`;

  const sendOtp = async () => {
    setError("");
    if (!/^3\d{9}$/.test(cleanPhone)) return setError(t("signIn.errPhone"));
    try {
      setBusy(true);
      // Real backend: POST /api/auth/send-otp  (endpoint ka naam backend team se confirm karo)
      if (!DEMO) await api.post("/api/auth/send-otp", { phone: fullPhone });
      setOtp(EMPTY_OTP);
      setStep("otp");
      setSeconds(60);
    } catch {
      setError(t("signIn.errServer"));
    } finally {
      setBusy(false);
    }
  };

  const verify = async () => {
    setError("");
    const code = otp.join("");
    if (code.length < 6) return setError(t("signIn.errOtp"));
    try {
      setBusy(true);
      let user = { phone: fullPhone, role: "admin" }; // demo user
      let token = null;
      if (!DEMO) {
        // Real backend: POST /api/auth/verify-otp -> { token, user: { role, ... } }
        const data = await api.post("/api/auth/verify-otp", { phone: fullPhone, code });
        user = data.user;
        token = data.token;
      }
      setSession(user, token);
      navigate(homeForRole(user.role), { replace: true });
    } catch {
      setError(t("signIn.errServer"));
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="app">
      <Topbar />
      <h2 className="page-title">{t("signIn.title")}</h2>

      <div className="card">
        <div className="row" style={{ marginBottom: 12 }}>
          <h3 className="section-title">{t("signIn.mobileSignIn")}</h3>
          {DEMO && <Chip>{t("demoData")}</Chip>}
        </div>
        <label htmlFor="phone" className="muted" style={{ display: "block", marginBottom: 6 }}>
          {t("signIn.phoneNumber")}
        </label>
        <div style={{ display: "flex", gap: 8, direction: "ltr" }}>
          <span className="chip soft" style={{ display: "grid", placeItems: "center", padding: "0 14px" }}>+92</span>
          <div className="input-icon">
            <Phone size={16} color="#0f7a5a" />
            <input
              id="phone"
              className="input"
              value={phone}
              inputMode="numeric"
              placeholder="300 1234567"
              onChange={(e) => setPhone(e.target.value)}
            />
          </div>
        </div>
        <button className="btn" style={{ marginTop: 14 }} onClick={sendOtp} disabled={busy}>
          {t("signIn.sendOtp")}
        </button>
        <p className="muted" style={{ display: "flex", gap: 6, alignItems: "center", margin: "12px 0 0" }}>
          <Lock size={14} color="#0f7a5a" /> {t("signIn.otpHint")}
        </p>
      </div>

      {step === "otp" && (
        <div className="card">
          <div className="row">
            <h3 className="section-title">{t("signIn.enterOtp")}</h3>
            {seconds > 0 && <small style={{ color: "var(--teal)" }}>{t("signIn.resendIn", { time: mmss })}</small>}
          </div>
          {DEMO && <small>{t("signIn.demoCode")}</small>}
          <OtpInput value={otp} onChange={setOtp} />
          <button className="btn" onClick={verify} disabled={busy}>
            {t("signIn.verify")}
          </button>
          <p style={{ textAlign: "center", margin: "12px 0 0" }}>
            <button className="link-btn" disabled={seconds > 0 || busy} onClick={sendOtp}>
              {t("signIn.resendOtp")}
            </button>
          </p>
        </div>
      )}

      {error && <p className="error" role="alert">{error}</p>}
    </div>
  );
}
