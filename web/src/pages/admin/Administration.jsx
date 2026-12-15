import { useState } from "react";
import { Link } from "react-router-dom";
import { useTranslation } from "react-i18next";
import { Search } from "lucide-react";
import Topbar from "../../components/Topbar";
import BottomNav from "../../components/BottomNav";
import Chip from "../../components/Chip";
import { addLog } from "../../auditStore";

const NGOS = [
  { id: 1, name: "Al-Khidmat Sindh Chapter", status: "pending" },
  { id: 2, name: "Indus Relief Foundation", status: "docs" },
];

const USERS = [
  { id: 1, name: "Esha Munawar", phone: "+92 321 5540192", role: "volunteer", status: "active" },
  { id: 2, name: "Meerab Kashif", phone: "+92 333 9801124", role: "officer", status: "active" },
  { id: 3, name: "Sumra Maqbool", phone: "+92 345 7710293", role: "donor", status: "suspended" },
];

export default function Administration() {
  const { t } = useTranslation();
  const [ngos, setNgos] = useState(NGOS);
  const [users, setUsers] = useState(USERS);
  const [q, setQ] = useState("");

  // UM-03: NGO approve. Real project mein yahan API call aayegi (S1-10).
  const approve = (ngo) => {
    setNgos((list) => list.filter((n) => n.id !== ngo.id));
    addLog("System Admin", `Approved NGO: ${ngo.name}`);
  };

  // Review: documents check hone ke baad NGO "Pending Verification" mein jata hai, phir approve ho sakta hai.
  const review = (ngo) => {
    setNgos((list) => list.map((n) => (n.id === ngo.id ? { ...n, status: "pending" } : n)));
    addLog("System Admin", `Reviewed documents: ${ngo.name}`);
  };

  // UM-04: user ko suspend / activate karna.
  const toggleUser = (user) => {
    const next = user.status === "active" ? "suspended" : "active";
    setUsers((list) => list.map((u) => (u.id === user.id ? { ...u, status: next } : u)));
    addLog("System Admin", `${next === "suspended" ? "Suspended" : "Activated"} user: ${user.name}`);
  };

  const needle = q.trim().toLowerCase();
  const shown = users.filter(
    (u) => u.name.toLowerCase().includes(needle) || u.phone.replace(/\s/g, "").includes(needle.replace(/\s/g, ""))
  );

  return (
    <div className="app">
      <Topbar />
      <div className="row" style={{ alignItems: "flex-start" }}>
        <h2 className="page-title">{t("admin.title")}</h2>
        <Chip>{t("demo")}</Chip>
      </div>

      <div className="row" style={{ marginBottom: 8 }}>
        <h3 className="section-title">{t("admin.queue")}</h3>
        <Link to="/admin/logs" style={{ color: "var(--teal)" }}>{t("admin.auditLogs")}</Link>
      </div>
      <div className="card flush">
        {ngos.length === 0 && <div className="empty">{t("admin.noPending")}</div>}
        {ngos.map((n) => (
          <div key={n.id} className="list-item row">
            <div className="stack">
              <strong>{n.name}</strong>
              <span>{n.status === "pending" ? <Chip type="warn">{t("status.pending")}</Chip> : <small>{t("status.docs")}</small>}</span>
            </div>
            {n.status === "pending" ? (
              <button className="btn sm" onClick={() => approve(n)}>{t("admin.approve")}</button>
            ) : (
              <button className="btn sm outline" onClick={() => review(n)}>{t("admin.review")}</button>
            )}
          </div>
        ))}
      </div>

      <h3 className="section-title" style={{ marginBottom: 8 }}>{t("admin.users")}</h3>
      <div className="input-icon" style={{ marginBottom: 12 }}>
        <Search size={16} color="#0f7a5a" />
        <input className="input" placeholder={t("admin.search")} value={q} onChange={(e) => setQ(e.target.value)} />
      </div>
      <div className="card flush">
        {shown.length === 0 && <div className="empty">{t("admin.noUsers")}</div>}
        {shown.map((u) => (
          <div key={u.id} className="list-item row">
            <div className="stack">
              <strong>{u.name}</strong>
              <small dir="ltr" style={{ textAlign: "start" }}>{u.phone}</small>
            </div>
            <div className="stack" style={{ alignItems: "flex-end" }}>
              <div className="gap-6">
                <Chip>{t(`roles.${u.role}`)}</Chip>
                <Chip type={u.status === "active" ? "ok" : "danger"}>{t(`status.${u.status}`)}</Chip>
              </div>
              <button className="link-btn" onClick={() => toggleUser(u)}>
                {u.status === "active" ? t("admin.suspend") : t("admin.activate")}
              </button>
            </div>
          </div>
        ))}
      </div>

      <BottomNav />
    </div>
  );
}
