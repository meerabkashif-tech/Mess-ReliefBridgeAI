# ReliefBridge AI - Web (React)

Screens abhi bani hain: **Sign In & OTP** (UM-01/02) aur **User & NGO Administration** (UM-03/04) + **Audit Logs** (UM-05).
Events, Risk Map, Aid tabs abhi khali placeholder hain.

## Chalane ka tareeqa
```bash
npm install
npm run dev
```
Browser mein `http://localhost:5173` kholo.

Demo login: koi bhi number jaise `3001234567` likho, Send OTP dabao, koi bhi 6 digits daalo.

## Real backend lagana
1. `.env.example` ko copy karke `.env` banao.
2. `VITE_DEMO_MODE=false` karo aur `VITE_API_URL` mein backend ka link do.
3. `src/pages/Login.jsx` mein `/api/auth/send-otp` aur `/api/auth/verify-otp` ke naam backend team se confirm karo.

## Folders
- `src/pages` - screens (Login, admin/Administration, admin/AuditLogs)
- `src/components` - Topbar, BottomNav, OtpInput, Chip
- `src/i18n` - English aur Urdu text (`en.json`, `ur.json`), Urdu mein RTL khud lag jata hai
- `src/api/client.js` - backend calls
- `src/auditStore.js` - demo audit log (baad mein backend se)
