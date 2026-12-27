// Demo audit log (UM-05). Real project mein ye backend se aayega.
let logs = [
  { id: 1, user: "Meerab Kashif", action: "Logged in", date: "2026-12-10 09:12" },
  { id: 2, user: "Saliha Ramzan", action: "Created flood event: Punjab Floods 2026", date: "2026-12-10 09:40" },
  { id: 3, user: "Sumra Maqbool", action: "Viewed household list", date: "2026-12-11 11:05" },
];

export const getLogs = () => logs;

export function addLog(user, action) {
  const d = new Date();
  const pad = (n) => String(n).padStart(2, "0");
  const date = `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`;
  logs = [{ id: Date.now(), user, action, date }, ...logs];
}
