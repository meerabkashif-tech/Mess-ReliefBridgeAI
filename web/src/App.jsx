import { Routes, Route, Navigate } from "react-router-dom";
import Login from "./pages/Login";
import Administration from "./pages/admin/Administration";
import AuditLogs from "./pages/admin/AuditLogs";
import Placeholder from "./pages/Placeholder";
import ReportFlood from "./pages/ReportFlood";
import { getUser, homeForRole } from "./auth";

// role=undefined ho to bas login hona kaafi hai. role diya ho to wahi role page khol sakta hai (UM-02).
function Protected({ role, children }) {
  const user = getUser();
  if (!user) return <Navigate to="/login" replace />;
  if (role && user.role !== role) return <Navigate to={homeForRole(user.role)} replace />;
  return children;
}

function Home() {
  const user = getUser();
  return <Navigate to={user ? homeForRole(user.role) : "/login"} replace />;
}

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<Home />} />
      <Route path="/login" element={<Login />} />
      <Route path="/admin" element={<Protected role="admin"><Administration /></Protected>} />
      <Route path="/admin/logs" element={<Protected role="admin"><AuditLogs /></Protected>} />
      <Route path="/events" element={<Protected><ReportFlood /></Protected>} />
      <Route path="/risk-map" element={<Protected><Placeholder titleKey="nav.riskMap" /></Protected>} />
      <Route path="/aid" element={<Protected><Placeholder titleKey="nav.aid" /></Protected>} />
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
