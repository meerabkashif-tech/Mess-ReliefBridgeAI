import i18n from "i18next";
import { initReactI18next } from "react-i18next";
import en from "./en.json";
import ur from "./ur.json";

const saved = localStorage.getItem("lang") || "en";

function applyDirection(lng) {
  document.documentElement.lang = lng;
  document.documentElement.dir = lng === "ur" ? "rtl" : "ltr";
}

i18n.use(initReactI18next).init({
  resources: { en: { translation: en }, ur: { translation: ur } },
  lng: saved,
  fallbackLng: "en",
  interpolation: { escapeValue: false },
});

applyDirection(saved);
i18n.on("languageChanged", (lng) => {
  localStorage.setItem("lang", lng);
  applyDirection(lng);
});

export default i18n;
