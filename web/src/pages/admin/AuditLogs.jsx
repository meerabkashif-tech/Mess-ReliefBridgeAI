import { useState } from "react";
import { useTranslation } from "react-i18next";
import { Search } from "lucide-react";
import Topbar from "../../components/Topbar";
import BottomNav from "../../components/BottomNav";
import { getLogs } from "../../auditStore";

// UM-05: audit logs, user ya action se search.
export default function AuditLogs() {
  const { t } = useTranslation();
  const [q, setQ] = useState("");
  const needle = q.trim().toLowerCase();
  const rows = getLogs().filter(
    (l) => l.user.toLowerCase().includes(needle) || l.action.toLowerCase().includes(needle)
  );

  return (
    <div className="app">
      <Topbar />
      <h2 className="page-title">{t("logs.title")}</h2>

      <div className="input-icon" style={{ marginBottom: 12 }}>
        <Search size={16} color="#0f7a5a" />
        <input className="input" placeholder={t("logs.search")} value={q} onChange={(e) => setQ(e.target.value)} />
      </div>

      <div className="card flush" style={{ overflowX: "auto" }}>
        {rows.length === 0 ? (
          <div className="empty">{t("logs.empty")}</div>
        ) : (
          <table className="table">
            <thead>
              <tr>
                <th>{t("logs.user")}</th>
                <th>{t("logs.action")}</th>
                <th>{t("logs.date")}</th>
              </tr>
            </thead>
            <tbody>
              {rows.map((l) => (
                <tr key={l.id}>
                  <td>{l.user}</td>
                  <td>{l.action}</td>
                  <td dir="ltr" style={{ whiteSpace: "nowrap" }}>{l.date}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>

      <BottomNav />
    </div>
  );
}
