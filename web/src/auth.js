// Demo mode: backend ke bina chalta hai. Real API ke liye .env mein VITE_DEMO_MODE=false karo.
export const DEMO = import.meta.env.VITE_DEMO_MODE !== "false";

export function getUser() {
  try {
    return JSON.parse(localStorage.getItem("user") || "null");
  } catch {
    return null;
  }
}

export function setSession(user, token) {
  localStorage.setItem("user", JSON.stringify(user));
  if (token) localStorage.setItem("token", token);
}

export function logout() {
  localStorage.removeItem("user");
  localStorage.removeItem("token");
}

// Login ke baad role ke hisab se pehla page. Baqi roles ke pages baad mein add honge.
export function homeForRole(role) {
  return role === "admin" ? "/admin" : "/events";
}
