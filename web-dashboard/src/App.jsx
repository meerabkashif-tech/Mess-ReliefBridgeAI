import { useEffect, useState } from 'react'

// Use configured API host, or the current website host.
const API = (import.meta.env.VITE_API || window.location.origin).replace(/\/$/, '')

async function apiRequest(path, { token, method = 'GET', body } = {}) {
  const headers = {}
  if (body !== undefined) headers['Content-Type'] = 'application/json'
  if (token) headers.Authorization = `Bearer ${token}`

  const response = await fetch(`${API}${path}`, {
    method,
    headers,
    ...(body !== undefined ? { body: JSON.stringify(body) } : {}),
  })

  const data = await response.json().catch(() => ({}))
  if (!response.ok) {
    throw new Error(data.error || data.detail || `Request failed (${response.status})`)
  }
  return data
}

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
  'My Donations': 'میرے عطیات',
  'Donation type': 'عطیہ کی قسم',
  'Amount PKR': 'رقم (روپے)',
  'Quantity': 'مقدار',
  'Item details': 'اشیا کی تفصیل',
  'Submit donation': 'عطیہ جمع کریں',
  'My donation history': 'میرے عطیات کی تفصیل',
  'No donations yet': 'ابھی کوئی عطیہ نہیں',
  'Money': 'رقم', 'Food': 'خوراک', 'Water': 'پانی',
  'Medicine': 'ادویات', 'Clothes': 'کپڑے', 'Other': 'دیگر',
}

const ROLES = { admin: 'Admin', authority: 'Authority', ngo: 'NGO', donor: 'Donor' }
const NAV = {
  admin: [['dash', 'Dashboard', '🏠'], ['approvals', 'NGO Approvals', '✅'], ['event', 'Flood Events', '🌊']],
  authority: [['dash', 'Dashboard', '🏠'], ['event', 'Report Flood Event', '🌊']],
  ngo: [['dash', 'Dashboard', '🏠']],
  donor: [['dash', 'Dashboard', '🏠'], ['donations', 'My Donations', '💝']],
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
  const [token, setToken] = useState('')
  const [page, setPage] = useState('login')
  const [ngos, setNgos] = useState([])
  const [events, setEvents] = useState([])
  const [toast, setToast] = useState('')

  const t = (k) => (ur ? UR[k] || k : k)
  const say = (m) => {
    setToast(m)
    setTimeout(() => setToast(''), 3500)
  }
  const go = (p) => setPage(p)

  const logout = () => {
    setUser(null)
    setToken('')
    setNgos([])
    setEvents([])
    setPage('login')
  }

  const lang = <button className="btn out sm" onClick={() => setUr(!ur)}>EN / اردو</button>
  const common = { t, say, go }
  let body
  const allowed = user && NAV[user.role]?.some(([k]) => k === page)

  if (!user && page === 'register') {
    body = <Shell lang={lang} dir={ur} t={t}><Register {...common} /></Shell>
  } else if (!user) {
    body = <Shell lang={lang} dir={ur} t={t}>
      <Login {...common} setUser={setUser} setToken={setToken} />
    </Shell>
  } else {
    body = (
      <div className="app" dir={ur ? 'rtl' : 'ltr'}>
        <aside className="side">
          <h2>💧 ReliefBridge AI</h2>
          {NAV[user.role].map(([k, label, icon]) => (
            <button key={k} className={page === k ? 'on' : ''} onClick={() => go(k)}>
              {icon} {t(label)}
            </button>
          ))}
          <div style={{ flex: 1 }} />
          <button onClick={logout}>🚪 {t('Logout')}</button>
        </aside>
        <main className="main">
          <div className="top">
            <h1>{t(NAV[user.role].find(([k]) => k === page)?.[1] || 'Dashboard')}</h1>
            {lang}
          </div>
          {!allowed
            ? <div className="card">{t('Access denied: this page is not available for your role')}</div>
            : page === 'dash'
              ? <Dash role={user.role} ngos={ngos} t={t} />
              : page === 'approvals'
                ? <Approvals token={token} ngos={ngos} setNgos={setNgos} t={t} say={say} />
                : page === 'donations'
                  ? <DonationPage token={token} t={t} say={say} />
                  : <EventForm token={token} events={events} setEvents={setEvents} t={t} say={say} />}
          <p style={{ color: '#52606d', fontSize: 13 }}>
            Live records are connected to the ReliefBridge server. Some dashboard summary figures are sample figures.
          </p>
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

function Login({ t, say, go, setUser, setToken }) {
  const [phone, setPhone] = useState('03001234567')
  const [otp, setOtp] = useState('')
  const [sending, setSending] = useState(false)
  const [verifying, setVerifying] = useState(false)

  const send = async () => {
    if (!/^03\d{9}$/.test(phone)) return say('Enter a valid 11-digit mobile number')
    setSending(true)
    try {
      const data = await apiRequest('/api/auth/request-otp/', {
        method: 'POST',
        body: { mobile: phone },
      })
      say(data.message || 'OTP request submitted. Check your mobile phone.')
    } catch (error) {
      say(error.message || 'Could not send OTP')
    } finally {
      setSending(false)
    }
  }

  const verify = async () => {
    if (!/^\d{6}$/.test(otp)) return say('Enter the 6-digit OTP')
    setVerifying(true)
    try {
      const data = await apiRequest('/api/auth/verify-otp/', {
        method: 'POST',
        body: { mobile: phone, otp },
      })

      const map = {
        ADMIN: 'admin',
        AUTHORITY: 'authority',
        NGO: 'ngo',
        DONOR: 'donor',
      }
      const mapped = map[data.role]

      if (!data.access) return say('Server did not return an access token')
      if (!mapped) return say('This role currently uses the mobile app')

      setToken(data.access)
      setUser({ role: mapped, mobile: phone })
      go('dash')
      say('Login successful')
    } catch (error) {
      say(error.message || 'Wrong or expired OTP')
    } finally {
      setVerifying(false)
    }
  }

  return (
    <div className="card">
      <h2 style={{ marginTop: 0 }}>{t('Sign In')}</h2>
      <label>{t('Mobile number')}</label>
      <input value={phone} onChange={(e) => setPhone(e.target.value)} maxLength={11} />
      <div className="row">
        <button className="btn out" onClick={send} disabled={sending}>
          {sending ? 'Sending...' : t('Send OTP')}
        </button>
      </div>
      <label>{t('6-digit OTP')}</label>
      <input value={otp} maxLength={6} onChange={(e) => setOtp(e.target.value)} inputMode="numeric" />
      <div className="row">
        <button className="btn" onClick={verify} disabled={verifying}>
          {verifying ? 'Verifying...' : t('Verify & Sign In')}
        </button>
        <button className="btn out" onClick={() => go('register')}>{t('Register NGO')}</button>
      </div>
    </div>
  )
}

function Register({ t, say, go }) {
  const [name, setName] = useState('')
  const [phone, setPhone] = useState('')
  const [saving, setSaving] = useState(false)

  const submit = async () => {
    if (!name.trim()) return say('Enter the NGO name')
    if (!/^03\d{9}$/.test(phone)) return say('Enter a valid 11-digit mobile number')

    setSaving(true)
    try {
      const data = await apiRequest('/api/auth/ngo/register/', {
        method: 'POST',
        body: { name: name.trim(), mobile: phone },
      })
      say(`NGO registration submitted. Status: ${data.status}`)
      go('login')
    } catch (error) {
      say(error.message || 'NGO registration failed')
    } finally {
      setSaving(false)
    }
  }

  return (
    <div className="card">
      <h2 style={{ marginTop: 0 }}>{t('NGO Registration')}</h2>
      <label>{t('NGO name')}</label>
      <input value={name} onChange={(e) => setName(e.target.value)} />
      <label>{t('Phone number')}</label>
      <input value={phone} onChange={(e) => setPhone(e.target.value)} maxLength={11} />
      <p style={{ fontSize: 13, color: '#52606d' }}>
        Registration currently saves the NGO name and manager mobile number.
      </p>
      <div className="row">
        <button className="btn" onClick={submit} disabled={saving}>
          {saving ? 'Submitting...' : t('Submit for approval')}
        </button>
        <button className="btn out" onClick={() => go('login')}>{t('Back to Sign In')}</button>
      </div>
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

function Approvals({ token, ngos, setNgos, t, say }) {
  const [loading, setLoading] = useState(true)
  const [busyId, setBusyId] = useState(null)

  const loadPending = async () => {
    setLoading(true)
    try {
      const data = await apiRequest('/api/auth/ngo/pending/', { token })
      const rows = data.map((n) => ({
        id: n.id,
        name: n.name,
        contact: n.manager__mobile || '',
        district: '—',
        status: 'Pending',
      }))
      setNgos(rows)
    } catch (error) {
      say(error.message || 'Could not load pending NGOs')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    loadPending()
  }, [token])

  const approve = async (id) => {
    setBusyId(id)
    try {
      await apiRequest(`/api/auth/ngo/${id}/approve/`, {
        token,
        method: 'POST',
        body: {},
      })
      setNgos((current) => current.filter((n) => n.id !== id))
      say('NGO approved successfully')
    } catch (error) {
      say(error.message || 'NGO approval failed')
    } finally {
      setBusyId(null)
    }
  }

  return (
    <div className="card">
      {loading ? <p>Loading pending NGOs...</p> : (
        <table>
          <thead>
            <tr>
              <th>{t('Name')}</th>
              <th>{t('Phone number')}</th>
              <th>{t('Status')}</th>
              <th>{t('Action')}</th>
            </tr>
          </thead>
          <tbody>
            {ngos.length === 0
              ? <tr><td colSpan="4">No pending NGOs found.</td></tr>
              : ngos.map((n) => (
                <tr key={n.id}>
                  <td>{n.name}</td>
                  <td>{n.contact}</td>
                  <td><span className="tag Pending">{t('Pending')}</span></td>
                  <td>
                    <button className="btn sm" onClick={() => approve(n.id)} disabled={busyId === n.id}>
                      {busyId === n.id ? 'Approving...' : t('Approve')}
                    </button>
                  </td>
                </tr>
              ))}
          </tbody>
        </table>
      )}
    </div>
  )
}

function EventForm({ token, events, setEvents, t, say }) {
  const [districts, setDistricts] = useState([])
  const [unionCouncils, setUnionCouncils] = useState([])
  const [district, setDistrict] = useState('')
  const [uc, setUc] = useState('')
  const [severity, setSeverity] = useState('HIGH')
  const [details, setDetails] = useState('')
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)

  useEffect(() => {
    let active = true
    const load = async () => {
      try {
        const [districtData, eventData] = await Promise.all([
          apiRequest('/api/districts/', { token }),
          apiRequest('/api/events/', { token }),
        ])
        if (!active) return
        setDistricts(districtData)
        setEvents(eventData)
        if (districtData.length) setDistrict(String(districtData[0].id))
      } catch (error) {
        if (active) say(error.message || 'Could not load event data')
      } finally {
        if (active) setLoading(false)
      }
    }
    load()
    return () => { active = false }
  }, [token])

  useEffect(() => {
    let active = true
    if (!district) {
      setUnionCouncils([])
      setUc('')
      return
    }
    apiRequest(`/api/union-councils/?district=${district}`, { token })
      .then((data) => {
        if (!active) return
        setUnionCouncils(data)
        setUc(data.length ? String(data[0].id) : '')
      })
      .catch((error) => {
        if (active) {
          setUnionCouncils([])
          setUc('')
          say(error.message || 'Could not load Union Councils')
        }
      })
    return () => { active = false }
  }, [district, token])

  const submit = async () => {
    if (!district) return say('Select a district')
    if (!uc) return say('No Union Council is available for this district')
    if (!details.trim()) return say('Enter event details')

    const selectedUc = unionCouncils.find((item) => String(item.id) === String(uc))
    const eventName = details.trim().slice(0, 120)

    setSaving(true)
    try {
      const created = await apiRequest('/api/events/', {
        token,
        method: 'POST',
        body: {
          name: eventName,
          areas: [{ union_council: Number(uc), severity }],
        },
      })
      setEvents((current) => [created, ...current])
      setDetails('')
      say('Flood event saved successfully')
    } catch (error) {
      say(error.message || 'Could not save flood event')
    } finally {
      setSaving(false)
    }
  }

  const ucName = (id) => {
    const found = unionCouncils.find((item) => item.id === id)
    return found ? found.name : `UC #${id}`
  }

  return (
    <>
      <div className="card">
        <label>{t('District')}</label>
        <select value={district} onChange={(e) => setDistrict(e.target.value)}>
          <option value="">Select district</option>
          {districts.map((d) => <option key={d.id} value={d.id}>{d.name}</option>)}
        </select>

        <label>{t('Union council')}</label>
        <select value={uc} onChange={(e) => setUc(e.target.value)} disabled={!unionCouncils.length}>
          {!unionCouncils.length && <option value="">No Union Councils available</option>}
          {unionCouncils.map((item) => (
            <option key={item.id} value={item.id}>{item.name}</option>
          ))}
        </select>

        <label>{t('Severity')}</label>
        <select value={severity} onChange={(e) => setSeverity(e.target.value)}>
          <option value="LOW">{t('Low')}</option>
          <option value="MEDIUM">{t('Medium')}</option>
          <option value="HIGH">{t('High')}</option>
        </select>

        <label>{t('Details')}</label>
        <textarea rows={3} value={details} onChange={(e) => setDetails(e.target.value)} />

        <div className="row">
          <button className="btn" onClick={submit} disabled={saving || loading}>
            {saving ? 'Saving...' : t('Submit report')}
          </button>
        </div>
        {!loading && districts.length === 0 && <p>No districts were returned by the server.</p>}
      </div>

      <div className="card">
        <h3 style={{ marginTop: 0 }}>{t('Reported events')}</h3>
        {loading ? <p>Loading events...</p> : events.length === 0 ? t('No events yet') : (
          <table>
            <thead>
              <tr><th>Event</th><th>{t('Union council')}</th><th>{t('Severity')}</th><th>{t('Status')}</th></tr>
            </thead>
            <tbody>
              {events.map((event) => (
                <tr key={event.id}>
                  <td>{event.name}</td>
                  <td>{(event.areas || []).map((area) => ucName(area.union_council)).join(', ')}</td>
                  <td>{(event.areas || []).map((area) => t(area.severity.charAt(0) + area.severity.slice(1).toLowerCase())).join(', ')}</td>
                  <td>{event.status}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>
    </>
  )
}


function DonationPage({ token, t, say }) {
  const [type, setType] = useState('MONEY')
  const [amount, setAmount] = useState('')
  const [quantity, setQuantity] = useState('')
  const [description, setDescription] = useState('')
  const [donations, setDonations] = useState([])
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)

  const load = async () => {
    setLoading(true)
    try {
      const data = await apiRequest('/api/donations/', { token })
      setDonations(Array.isArray(data) ? data : (data.results || []))
    } catch (error) {
      say(error.message || 'Could not load donations')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    load()
  }, [token])

  const submit = async () => {
    if (type === 'MONEY' && (!amount || Number(amount) <= 0))
      return say('Enter a valid amount greater than zero')

    if (type !== 'MONEY' && (!quantity || Number(quantity) <= 0))
      return say('Enter a valid quantity')

    if (type !== 'MONEY' && !description.trim())
      return say('Describe the items you want to donate')

    const body = {
      donation_type: type,
      ...(type === 'MONEY'
        ? { amount: Number(amount) }
        : { quantity: Number(quantity), description: description.trim() }),
    }

    setSaving(true)
    try {
      await apiRequest('/api/donations/', {
        token,
        method: 'POST',
        body,
      })
      setAmount('')
      setQuantity('')
      setDescription('')
      say('Donation pledge submitted successfully')
      await load()
    } catch (error) {
      say(error.message || 'Could not submit donation')
    } finally {
      setSaving(false)
    }
  }

  const names = {
    MONEY: 'Money',
    FOOD: 'Food',
    WATER: 'Water',
    MEDICINE: 'Medicine',
    CLOTHES: 'Clothes',
    OTHER: 'Other',
  }

  return (
    <>
      <div className="card">
        <h3>{t('Submit donation')}</h3>

        <label>{t('Donation type')}</label>
        <select value={type} onChange={(e) => setType(e.target.value)}>
          {Object.entries(names).map(([value, name]) => (
            <option key={value} value={value}>{t(name)}</option>
          ))}
        </select>

        {type === 'MONEY' ? (
          <>
            <label>{t('Amount PKR')}</label>
            <input
              type="number"
              min="1"
              step="0.01"
              value={amount}
              onChange={(e) => setAmount(e.target.value)}
              placeholder="e.g. 5000"
            />
          </>
        ) : (
          <>
            <label>{t('Quantity')}</label>
            <input
              type="number"
              min="1"
              step="1"
              value={quantity}
              onChange={(e) => setQuantity(e.target.value)}
            />
            <label>{t('Item details')}</label>
            <textarea
              rows={3}
              maxLength={250}
              value={description}
              onChange={(e) => setDescription(e.target.value)}
            />
          </>
        )}

        <p style={{ color: '#52606d', fontSize: 13 }}>
          This records a donation pledge only. It does not transfer money or process payments.
        </p>

        <button className="btn" onClick={submit} disabled={saving}>
          {saving ? 'Submitting...' : t('Submit donation')}
        </button>
      </div>

      <div className="card">
        <h3>{t('My donation history')}</h3>

        {loading ? (
          <p>Loading donations...</p>
        ) : donations.length === 0 ? (
          <p>{t('No donations yet')}</p>
        ) : (
          <table>
            <thead>
              <tr>
                <th>{t('Donation type')}</th>
                <th>{t('Amount PKR')} / {t('Quantity')}</th>
                <th>{t('Item details')}</th>
                <th>{t('Status')}</th>
              </tr>
            </thead>
            <tbody>
              {donations.map((d) => (
                <tr key={d.id}>
                  <td>{t(names[d.donation_type] || d.donation_type)}</td>
                  <td>{d.donation_type === 'MONEY' ? `Rs. ${d.amount}` : d.quantity}</td>
                  <td>{d.description || '—'}</td>
                  <td>{t(d.status || 'Pending')}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>
    </>
  )
}
