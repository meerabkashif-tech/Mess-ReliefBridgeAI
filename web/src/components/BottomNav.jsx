import { NavLink } from "react-router-dom";
import { useTranslation } from "react-i18next";
import { Megaphone, Map, Archive, ShieldCheck } from "lucide-react";

const ITEMS = [
  { to: "/events", key: "nav.events", Icon: Megaphone },
  { to: "/risk-map", key: "nav.riskMap", Icon: Map },
  { to: "/aid", key: "nav.aid", Icon: Archive },
  { to: "/admin", key: "nav.admin", Icon: ShieldCheck },
];

export default function BottomNav() {
  const { t } = useTranslation();
  return (
    <nav className="bottom-nav">
      {ITEMS.map(({ to, key, Icon }) => (
        <NavLink key={to} to={to} className={({ isActive }) => (isActive ? "active" : "")}>
          <Icon size={20} />
          {t(key)}
        </NavLink>
      ))}
    </nav>
  );
}
