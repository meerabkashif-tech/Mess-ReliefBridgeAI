import { useState } from "react";
import { useTranslation } from "react-i18next";
import Topbar from "../components/Topbar";
import BottomNav from "../components/BottomNav";
import Chip from "../components/Chip";

// Sample list. It will come from the events API (S1-12).
const AREAS = {
  Muzaffargarh: ["Union Council 1", "Union Council 2", "Union Council 3"],
  "Demo District": ["Union Council A", "Union Council B"],
};

export default function ReportFlood() {
  const { t, i18n } = useTranslation();
  const L = (en, ur) => (i18n.language?.startsWith("ur") ? ur : en);
  const [name, setName] = useState("");
  const [district, setDistrict] = useState("");
  const [councils, setCouncils] = useState([]);
  const [severity, setSeverity] = useState("");
  const [message, setMessage] = useState(null);

  const toggle = (uc) =>
    setCouncils((list) => (list.includes(uc) ? list.filter((x) => x !== uc) : [...list, uc]));

  const submit = () => {
    if (!name.trim() || !district || councils.length === 0 || !severity) {
      setMessage({ type: "warn", text: L("Fill all fields and choose an area.", "تمام خانے بھریں اور علاقہ منتخب کریں۔") });
      return;
    }
    setMessage({ type: "ok", text: L("Form is complete. Demo only: not saved yet.", "فارم مکمل ہے۔ صرف ڈیمو: ابھی محفوظ نہیں ہوا۔") });
  };

  return (
    <div className="app">
      <Topbar />
      <h2 className="page-title">{L("Report Flood Event", "سیلاب کی اطلاع دیں")}</h2>
      <Chip>{t("demo")}</Chip>
      <div className="card">
        <p>{L("Event name", "واقعے کا نام")}</p>
        <input className="input" value={name} onChange={(e) => setName(e.target.value)} />

        <p>{L("District", "ضلع")}</p>
        <select className="input" value={district} onChange={(e) => { setDistrict(e.target.value); setCouncils([]); }}>
          <option value="">{L("Choose", "منتخب کریں")}</option>
          {Object.keys(AREAS).map((d) => <option key={d}>{d}</option>)}
        </select>

        <p>{L("Union councils", "یونین کونسلیں")}</p>
        {(AREAS[district] || []).map((uc) => (
          <label key={uc} style={{ display: "block" }}>
            <input type="checkbox" checked={councils.includes(uc)} onChange={() => toggle(uc)} /> {uc}
          </label>
        ))}

        <p>{L("Severity", "شدت")}</p>
        <select className="input" value={severity} onChange={(e) => setSeverity(e.target.value)}>
          <option value="">{L("Choose", "منتخب کریں")}</option>
          <option value="LOW">{L("Low", "کم")}</option>
          <option value="MEDIUM">{L("Medium", "درمیانی")}</option>
          <option value="HIGH">{L("High", "زیادہ")}</option>
        </select>

        <p><button className="btn" onClick={submit}>{L("Submit", "جمع کریں")}</button></p>
        {message && <Chip type={message.type}>{message.text}</Chip>}
      </div>
      <BottomNav />
    </div>
  );
}