import { useState } from 'react'

// Leave empty for demo mode. For the real backend: VITE_API=https://your-backend
const API = import.meta.env.VITE_API || ''
const DEMO_OTP = '482916'

const UR = {
  'Sign In': 'سائن ان', 'Mobile number': 'موبائل نمبر', 'Send OTP': 'او ٹی پی بھیجیں', '6-digit OTP': '6 ہندسوں کا او ٹی پی',
  'Verify & Sign In': 'تصدیق کریں اور سائن ان', 'Role (demo)': 'کردار (ڈیمو)', 'Register NGO': 'این جی او رجسٹر کریں',
  'Back to Sign In': 'سائن ان پر واپس', 'Logout': 'لاگ آؤٹ', 'Dashboard': 'ڈیش بورڈ', 'NGO Approvals': 'این جی او منظوریاں',
  'Report Flood Event': 'سیلاب کی اطلاع', 'NGO Registration': 'این جی او رجسٹریشن', 'Welcome back': 'خوش آمدید',
  'Admin': 'ایڈمن', 'Authority': 'اتھارٹی', 'NGO': 'این جی او', 'Donor': 'عطیہ دہندہ', 'Pending': 'زیر التوا',
  'Approved': 'منظور شدہ', 'Rejected': 'مسترد', 'Approve': 'منظور کریں', 'Reject': 'مسترد کریں', 'Name': 'نام', 'District': 'ضلع',
  'Status': 'حالت', 'Action': 'کارروائی', 'Contact person': 'رابطہ شخص', 'Phone number': 'فون نمبر', 'Registration number': 'رجسٹریشن نمبر',
  'NGO name': 'این جی او کا نام', 'Submit for approval': 'منظوری کے لیے جمع کریں', 'Union council': 'یونین کونسل',
  'Severity': 'شدت', 'Details': 'تفصیلات', 'Submit report': 'رپورٹ جمع کریں', 'Reported events': 'رپورٹ شدہ واقعات',
  'Low': 'کم', 'Medium': 'درمیانہ', 'High': 'زیادہ', 'Critical': 'نازک', 'Pending NGOs': 'زیر التوا این جی اوز',
  'Approved NGOs': 'منظور شدہ این جی اوز', 'Active users': 'فعال صارفین', 'Active event risk': 'فعال سانحے کا خطرہ',
  'Affected population': 'متاثرہ آبادی', 'Active teams': 'فعال ٹیمیں', 'Deliveries today': 'آج کی ترسیلات', 'Food packs': 'فوڈ پیک',
  'Active shelters': 'فعال پناہ گاہیں', 'Volunteers': 'رضاکار', 'Approval status': 'منظوری کی حالت', 'Active campaigns': 'فعال مہمات',
  'Families reached': 'مستفید خاندان', 'Funds used': 'استعمال شدہ فنڈ', 'Access denied: this page is not available for your role': 'رسائی ممنوع: یہ صفحہ آپ کے کردار کے لیے دستیاب نہیں',
  'Demo data: nothing is saved to a server.': 'ڈیمو ڈیٹا: سرور پر کچھ محفوظ نہیں ہوتا۔', 'No events yet': 'ابھی کوئی واقعہ نہیں',
  'Smart Relief. Fair Distribution.': 'ذہین امداد۔ منصفانہ تقسیم۔',
}

const ROLES = { admin: 'Admin', authority: 'Authority', ngo: 'NGO', donor: 'Donor' }
const NAV = {
  admin: [['dash', 'Dashboard', '🏠'], ['approvals', 'NGO Approvals', '✅']],
  authority: [['dash', 'Dashboard', '🏠'], ['event', 'Report Flood Event', '🌊']],
  ngo: [['dash', 'Dashboard', '🏠']],
  donor: [['dash', 'Dashboard', '🏠']],
}
const STATS = {
  admin: (n) => [['Pending NGOs', n.filter((x) => x.status === 'Pending').length, '⏳', '#f59e0b'], ['Approved NGOs', n.filter((x) => x.status === 'Approved').length, '✅', '#22a06b'], ['Active users', 48, '👥', '#3b82f6']],
  authority: () => [['Active event risk', 'High (Dadu)', '⚠️', '#e5484d'], ['Affected population', '14,800', '👥', '#3b82f6'], ['Active teams', 12, '🚑', '#0fa3a3'], ['Deliveries today', '310 / 320', '🚚', '#22a06b']],
  ngo: () => [['Approval status', 'Approved', '✅', '#22a06b'], ['Food packs', 450, '📦', '#f59e0b'], ['Active shelters', 3, '🏕️', '#3b82f6'], ['Volunteers', 24, '🙋', '#8b5cf6']],
  donor: () => [['Active campaigns', 2, '📣', '#0fa3a3'], ['Families reached', 310, '🏠', '#22a06b'], ['Food packs', 450, '📦', '#f59e0b'], ['Funds used', '82%', '💰', '#8b5cf6']],
}
const SEED = [
  { id: 1, name: 'Sample NGO 1', district: 'Dadu', contact: 'Ali Raza', status: 'Pending' },
  { id: 2, name: 'Sample NGO 2', district: 'Larkana', contact: 'Sana Khan', status: 'Pending' },
  { id: 3, name: 'Hope Foundation', district: 'Jacobabad', contact: 'Imran Shah', status: 'Approved' },
]
const DISTRICTS = ['Dadu', 'Larkana', 'Jacobabad']

export default function App() {
  const [ur, setUr] = useState(false)
  const [user, setUser] = useState(null)
  const [page, setPage] = useState('login')
  const [ngos, setNgos] = useState(SEED)
  const [events, setEvents] = useState([])
  const [toast, setToast] = useState('')
  const t = (k) => (ur ? UR[k] || k : k)
  const say = (m) => { setToast(m); setTimeout(() => setToast(''), 2600) }
  const go = (p) => setPage(p)
  const logout = () => { setUser(null); setPage('login') }

  const lang = <button className="btn out sm" onClick={() => setUr(!ur)}>EN / اردو</button>
  const common = { t, say, go }
  let body
  const allowed = user && NAV[user.role].some(([k]) => k === page)

  if (!user && page === 'register') body = <Shell lang={lang} dir={ur} t={t}><Register {...common} setNgos={setNgos} ngos={ngos} /></Shell>
  else if (!user) body = <Shell lang={lang} dir={ur} t={t}><Login {...common} setUser={setUser} /></Shell>
  else {
    body = (
      <div className="app" dir={ur ? 'rtl' : 'ltr'}>
        <aside className="side">
          <h2>💧 ReliefBridge AI</h2>
          {NAV[user.role].map(([k, label, icon]) => (
            <button key={k} className={page === k ? 'on' : ''} onClick={() => go(k)}>{icon} {t(label)}</button>
          ))}
          <div style={{ flex: 1 }} />
          <button onClick={logout}>🚪 {t('Logout')}</button>
        </aside>
        <main className="main">
          <div className="top"><h1>{t(NAV[user.role].find(([k]) => k === page)?.[1] || 'Dashboard')}</h1>{lang}</div>
          {!allowed ? <div className="card">{t('Access denied: this page is not available for your role')}</div>
            : page === 'dash' ? <Dash role={user.role} ngos={ngos} t={t} />
            : page === 'approvals' ? <Approvals ngos={ngos} setNgos={setNgos} t={t} say={say} />
            : <EventForm events={events} setEvents={setEvents} t={t} say={say} />}
          <p style={{ color: '#52606d', fontSize: 13 }}>{t('Demo data: nothing is saved to a server.')}</p>
        </main>
      </div>
    )
  }
  return <>{body}{toast && <div className="toast">{toast}</div>}</>
}

function Shell({ children, lang, dir, t }) {
  return (
    <div className="login" dir={dir ? 'rtl' : 'ltr'}>
      <div className="box">
        <div className="hero"><div style={{ fontSize: 40 }}>💧</div><h2>ReliefBridge AI</h2><small>{t('Smart Relief. Fair Distribution.')}</small></div>
        {children}
        <div style={{ textAlign: 'center' }}>{lang}</div>
      </div>
    </div>
  )
}

function Login({ t, say, go, setUser }) {
  const [phone, setPhone] = useState('03001234567')
  const [otp, setOtp] = useState('')
  const [role, setRole] = useState('admin')
  const post = (path, body) => fetch(API + path, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) }).then(async (r) => ({ ok: r.ok, data: await r.json().catch(() => ({})) }))

  const send = async () => {
    if (!API) return say('Demo mode: the OTP is ' + DEMO_OTP)
    try { const r = await post('/api/auth/request-otp/', { mobile: phone }); say(r.ok ? 'OTP created' : 'Could not send OTP') } catch { say('Cannot reach the server') }
  }
  const verify = async () => {
    if (!API) {
      if (otp !== DEMO_OTP) return say('Wrong OTP')
      setUser({ role }); return go('dash')
    }
    try {
      const r = await post('/api/auth/verify-otp/', { mobile: phone, otp })
      const map = { ADMIN: 'admin', AUTHORITY: 'authority', NGO: 'ngo', DONOR: 'donor' }
      const mapped = map[r.data.role]
      if (!r.ok) return say('Wrong or expired OTP')
      if (!mapped) return say('This role uses the mobile app')
      setUser({ role: mapped }); go('dash')
    } catch { say('Cannot reach the server') }
  }
  return (
    <div className="card">
      <h2 style={{ marginTop: 0 }}>{t('Sign In')}</h2>
      <label>{t('Mobile number')}</label><input value={phone} onChange={(e) => setPhone(e.target.value)} />
      <div className="row"><button className="btn out" onClick={send}>{t('Send OTP')}</button></div>
      <label>{t('6-digit OTP')}</label><input value={otp} maxLength={6} onChange={(e) => setOtp(e.target.value)} placeholder={API ? '' : DEMO_OTP} />
      {!API && <><label>{t('Role (demo)')}</label>
        <select value={role} onChange={(e) => setRole(e.target.value)}>{Object.entries(ROLES).map(([k, v]) => <option key={k} value={k}>{t(v)}</option>)}</select></>}
      <div className="row"><button className="btn" onClick={verify}>{t('Verify & Sign In')}</button><button className="btn out" onClick={() => go('register')}>{t('Register NGO')}</button></div>
    </div>
  )
}

function Register({ t, say, go, ngos, setNgos }) {
  const [f, setF] = useState({ name: '', reg: '', contact: '', phone: '', district: 'Dadu' })
  const set = (k) => (e) => setF({ ...f, [k]: e.target.value })
  const submit = () => {
    if (!f.name.trim() || !f.reg.trim() || !f.contact.trim() || !f.phone.trim()) return say('Please fill in all fields')
    setNgos([...ngos, { id: Date.now(), name: f.name, district: f.district, contact: f.contact, status: 'Pending' }])
    say('Submitted, pending approval (demo)'); go('login')
  }
  return (
    <div className="card">
      <h2 style={{ marginTop: 0 }}>{t('NGO Registration')}</h2>
      <label>{t('NGO name')}</label><input value={f.name} onChange={set('name')} />
      <label>{t('Registration number')}</label><input value={f.reg} onChange={set('reg')} />
      <label>{t('Contact person')}</label><input value={f.contact} onChange={set('contact')} />
      <label>{t('Phone number')}</label><input value={f.phone} onChange={set('phone')} />
      <label>{t('District')}</label><select value={f.district} onChange={set('district')}>{DISTRICTS.map((d) => <option key={d}>{d}</option>)}</select>
      <div className="row"><button className="btn" onClick={submit}>{t('Submit for approval')}</button><button className="btn out" onClick={() => go('login')}>{t('Back to Sign In')}</button></div>
    </div>
  )
}

function Dash({ role, ngos, t }) {
  return (
    <>
      <div className="hero"><small>{t('Welcome back')}</small><h2>{t(ROLES[role])} · {t('Dashboard')}</h2></div>
      <div className="grid">
        {STATS[role](ngos).map(([label, value, icon, color]) => (
          <div className="card stat" key={label}>
            <div className="ic" style={{ background: color + '25' }}>{icon}</div>
            <b>{typeof value === 'string' ? t(value) : value}</b><span>{t(label)}</span>
          </div>
        ))}
      </div>
    </>
  )
}

function Approvals({ ngos, setNgos, t, say }) {
  const set = (id, status) => { setNgos(ngos.map((n) => (n.id === id ? { ...n, status } : n))); say('NGO ' + status.toLowerCase() + ' (demo)') }
  return (
    <div className="card">
      <table>
        <thead><tr><th>{t('Name')}</th><th>{t('District')}</th><th>{t('Contact person')}</th><th>{t('Status')}</th><th>{t('Action')}</th></tr></thead>
        <tbody>
          {ngos.map((n) => (
            <tr key={n.id}>
              <td>{n.name}</td><td>{t(n.district)}</td><td>{n.contact}</td>
              <td><span className={'tag ' + n.status}>{t(n.status)}</span></td>
              <td>{n.status === 'Pending' && <><button className="btn sm" onClick={() => set(n.id, 'Approved')}>{t('Approve')}</button> <button className="btn out sm" onClick={() => set(n.id, 'Rejected')}>{t('Reject')}</button></>}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

function EventForm({ events, setEvents, t, say }) {
  const [f, setF] = useState({ district: 'Dadu', uc: 'Johi', severity: 'High', details: '' })
  const set = (k) => (e) => setF({ ...f, [k]: e.target.value })
  const submit = () => {
    if (!f.uc.trim()) return say('Union council is required')
    setEvents([{ ...f, id: Date.now() }, ...events]); say('Event reported (demo)'); setF({ ...f, details: '' })
  }
  return (
    <>
      <div className="card">
        <label>{t('District')}</label><select value={f.district} onChange={set('district')}>{DISTRICTS.map((d) => <option key={d}>{d}</option>)}</select>
        <label>{t('Union council')}</label><input value={f.uc} onChange={set('uc')} />
        <label>{t('Severity')}</label><select value={f.severity} onChange={set('severity')}>{['Low', 'Medium', 'High', 'Critical'].map((s) => <option key={s} value={s}>{t(s)}</option>)}</select>
        <label>{t('Details')}</label><textarea rows={3} value={f.details} onChange={set('details')} />
        <div className="row"><button className="btn" onClick={submit}>{t('Submit report')}</button></div>
      </div>
      <div className="card">
        <h3 style={{ marginTop: 0 }}>{t('Reported events')}</h3>
        {events.length === 0 ? t('No events yet') : (
          <table><tbody>{events.map((e) => <tr key={e.id}><td>{e.district}</td><td>{e.uc}</td><td>{t(e.severity)}</td><td>{e.details}</td></tr>)}</tbody></table>
        )}
      </div>
    </>
  )
}
