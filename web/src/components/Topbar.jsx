import { useNavigate } from "react-router-dom";
import { useTranslation } from "react-i18next";
import { ArrowLeft, User } from "lucide-react";
import { getUser, logout } from "../auth";

export default function Topbar() {
  const navigate = useNavigate();
  const { t, i18n } = useTranslation();
  const loggedIn = !!getUser();

  const signOut = () => {
    logout();
    navigate("/login");
  };

  return (
    <div className="topbar">
      <button className="icon-btn" aria-label={t("back")} onClick={() => navigate(-1)}>
        <ArrowLeft size={20} className="flip-rtl" />
      </button>

      <div className="lang" role="group" aria-label="Language">
        <button className={i18n.language === "en" ? "on" : ""} onClick={() => i18n.changeLanguage("en")}>
          EN
        </button>
        /
        <button className={i18n.language === "ur" ? "on" : ""} onClick={() => i18n.changeLanguage("ur")}>
          اردو
        </button>
      </div>

      <button
        className="icon-btn"
        aria-label={loggedIn ? t("logout") : "Profile"}
        title={loggedIn ? t("logout") : ""}
        onClick={loggedIn ? signOut : undefined}
      >
        <User size={20} />
      </button>
    </div>
  );
}
