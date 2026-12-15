import { useTranslation } from "react-i18next";
import Topbar from "../components/Topbar";
import BottomNav from "../components/BottomNav";

// Events, Risk Map, Aid abhi bane nahi: bottom tabs chalte rahein is liye ye khali page hai.
export default function Placeholder({ titleKey }) {
  const { t } = useTranslation();
  return (
    <div className="app">
      <Topbar />
      <h2 className="page-title">{t(titleKey)}</h2>
      <div className="card">
        <p className="muted" style={{ margin: 0 }}>{t("comingSoon")}</p>
      </div>
      <BottomNav />
    </div>
  );
}
