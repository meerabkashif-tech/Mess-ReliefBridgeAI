import 'package:flutter/material.dart';
import 'services.dart';

void main() => runApp(const MyApp());

const navy = Color(0xFF0B2E4F);
const teal = Color(0xFF0FA3A3);
const red = Color(0xFFE5484D);
const bg = Color(0xFFF1F6FB),
    mint = Color(0xFFDDF4F2),
    line = Color(0xFFD9E4EE);

const pages = <String, List<String>>{
  'welcome': [
    'Welcome to ReliefBridge AI',
    'c|Smart relief. Fair distribution.|Connecting flood-affected families with reliable support.;b|Get started|signin'
  ],
  'signin': [
    'Sign in',
    'f|Phone number|+92 300 4128901;f|6-digit OTP (demo)|482916;c|Choose your role to continue|;b|Field officer|fdash;b|Volunteer|vdash;b|Flood victim|homeb|Create account|register'
  ],
  'register': [
    'Create account',
    'f|Full name|;f|Phone number|;b|Send OTP|!Demo only, no SMS is sent;f|6-digit OTP|;b|Register|!Account created (demo)'
  ],
  'lang': [
    'Language and notifications',
    'o|App language|English,اردو;o|Alerts|App push,SMS fallback;c|Preview|Your food pack dispatch is scheduled for 29 Nov, 10:00 AM.;b|Save settings|!Settings saved (demo);b|Logout|signin'
  ],
  'fdash': [
    'Field officer dashboard',
    's|Tasks today|2|Households enrolled|14|Deliveries|8 / 12|Pending sync|3;c|Next: damage assessment|HH-2026-0418, UC Johi. Due 2:00 PM;b|Register household|reg;b|Assess damage|damage;b|Verify and issue aid card|verify;b|Record delivery|delivery'
  ],
  'reg': [
    'Household registration',
    'f|Household head|Muhammad Yousuf;f|CNIC (masked)|41201-*******-3;f|Contact number|+92 301 8842109;f|Family size|6;o|Vulnerability|Elderly 60+,Disability,Widow,Pregnant,Children;c|رضامندی|$why;o|Consent to store data|Not given,Given;b|Register household|!save:household'
  ],
  'offline': [
    'Offline household capture',
    'c|Offline mode|Last sync: today 09:15 AM;f|Household head|Kareem Bux;f|Family size|5;f|Zone|UC Johi;c|رضامندی|$why;o|Consent to store data|Not given,Given;b|Save offline record|!save:household;b|Sync now|!sync;c|Saliha, 4 members|Pending sync'
  ],
  'damage': [
    'Damage assessment',
    'c|HH-2026-0418|M. Yousuf, UC Johi;o|Category|Housing,Crops,Livestock;o|Severity|Partial,Severe,Destroyed;f|Brief notes|Wall collapsed;b|Add GPS location|!gps;b|Take photo|!photo;b|Save assessment|!save:damage'
  ],
  'verify': [
    'Verification and QR aid card',
    'f|Verifier name|Haji Abdul Karim;o|Method|Village elder vouch,CNIC check;c|Aid card HH-2026-0418|CNIC and family details hidden.;b|Generate aid card|!Aid card generated (demo)'
  ],
  'delivery': [
    'Delivery evidence and sync',
    'c|Offline mode|Pending sync, not uploaded yet;f|Recipient|HH-2026-0418;f|Food and water packs|1;c|Photo and signature|GPS 26.6921 N, 67.6134 E;b|Confirm delivery|!save:delivery;b|Take photo|!photo;b|Add GPS location|!gps'
  ],
  'vdash': [
    'Volunteer dashboard',
    's|Assigned|2|In progress|1|Completed|5|Deliveries|20 units;c|Next: deliver water packs|Gov High School Shelter, today 5:00 PM;b|My tasks|tasks;b|SOS response|status;b|My profile|profile'
  ],
  'profile': [
    'Volunteer profile',
    'f|Full name|Tariq Mahmood;f|Contact|+92 321 5540192;f|Skills|First aid, boat navigation;o|Availability|Today,Weekends,On call;f|Preferred area|UC Johi;b|Save profile|!Profile saved (demo)'
  ],
  'tasks': [
    'Volunteer tasks',
    'o|Show|Assigned,In progress,Completed;c|Damage assessment, HH-0418|UC Johi East, due 2:00 PM;c|Deliver water packs (20 units)|Gov High School Shelter, 5:00 PM;b|Start task|!Task started (demo)'
  ],
  'home': [
    'My dashboard',
    's|Application|Verified|Priority score|92 / 100|Next aid|29 Nov|SOS|Assigned;c|Food pack dispatch|29 Nov at 10:00 AM, UC Johi;b|Send SOS|sos;b|Track my SOS|status;b|Safe places and routes|routes;b|Complaint or appeal|appeal'
  ],
  'sos': [
    'Create SOS request',
    'o|Request type|Rescue,Food,Water,Medicine,Shelter;f|Number of people|4;f|Short note|Water rising around home;b|Send SOS|!save:sos;b|Send SOS by SMS|!sms;b|Add GPS location|!gps'
  ],
  'status': [
    'SOS status (demo)',
    'c|SOS-9042, boat rescue|Critical. 4 people, submitted 10:18 AM;s|Assigned team|Boat Unit 02|Next update|12 mins;c|Received|10:18 AM;c|Assigned|10:22 AM;c|On the way|Active now'
  ],
  'routes': [
    'Safe places and routes',
    'c|Gov High School Johi|1.8 km, open, 120 beds;c|Route|Head east on Johi-Dadu Link Road. Avoid the flooded southern canal road.'
  ],
  'appeal': [
    'Complaint and appeal',
    'c|Appeal #CMP-204|Under review;o|Issue type|Priority score,Missing member,Delivery;f|Household reference|HH-2026-0418;f|Description|Elderly mother was missed;b|Submit appeal|!save:appeal'
  ],
  'chat': [
    'Relief assistant',
    'c|Life-threatening emergency?|Use SOS.;c|You|Where is the nearest safe shelter?;c|Assistant (sample)|Gov High School Johi, 1.8 km east.;f|Your question|;b|Ask|!ask;b|Use voice|voice'
  ],
  'voice': [
    'Voice assistant',
    'o|Language|English,اردو;c|Voice input|Not connected yet.;b|Back to chat|chat'
  ],
  'faq': [
    'FAQs and human support',
    'c|How do I register without a CNIC?|A village elder or field officer can vouch for your household.;c|How are priorities calculated?|Vulnerability, damage, family size and zone risk.;b|Talk to a person|!Support request sent (demo)'
  ],
  'adash': [
    'Authority dashboard',
    's|Active event risk|High (Dadu)|Affected population|14,800|Active teams|12|Deliveries today|310 / 320;b|Report flood event|event'
  ],
  'ndash': [
    'NGO dashboard',
    's|Approval|Approved|Food packs|450|Active shelters|3|Volunteers|24;b|NGO registration form|ngoform'
  ],
  'ddash': [
    'Donor dashboard',
    's|Active campaigns|2|Families reached|310;c|Latest update|Food packs delivered in UC Johi (sample)'
  ],
  'admin': [
    'Admin dashboard',
    's|Pending NGOs|2|Active users|48;b|Review NGO requests|approval'
  ],
  'ngoform': [
    'NGO registration',
    'f|NGO name|;f|Registration number|;f|Contact person|;f|Phone number|;f|District|Dadu;b|Submit for approval|!Submitted, pending approval (demo)'
  ],
  'approval': [
    'Pending NGO approvals',
    'c|Sample NGO 1, Dadu|Pending;b|Approve|!NGO approved (demo);b|Reject|!NGO rejected (demo);c|Sample NGO 2, Larkana|Pending'
  ],
  'event': [
    'Report flood event',
    'o|District|Dadu,Larkana,Jacobabad;f|Union council|Johi;o|Severity|Low,Medium,High,Critical;f|Details|;b|Submit report|!Event reported (demo)'
  ],
};

const grad = [teal, navy];
Color accent(String s) => const [
      teal,
      Color(0xFFF59E0B),
      Color(0xFF3B82F6),
      Color(0xFF22A06B),
      Color(0xFF8B5CF6)
    ][s.length % 5];

IconData iconFor(String t, [IconData fallback = Icons.arrow_forward_rounded]) {
  final s = t.toLowerCase();
  const m = {
    'sos': Icons.sos,
    'deliver': Icons.local_shipping_outlined,
    'household': Icons.home_work_outlined,
    'register': Icons.how_to_reg_outlined,
    'damage': Icons.report_problem_outlined,
    'assess': Icons.fact_check_outlined,
    'event': Icons.water_outlined,
    'flood': Icons.water_outlined,
    'ngo': Icons.volunteer_activism_outlined,
    'task': Icons.checklist,
    'pack': Icons.inventory_2_outlined,
    'food': Icons.inventory_2_outlined,
    'team': Icons.groups_outlined,
    'volunteer': Icons.groups_outlined,
    'route': Icons.alt_route,
    'safe': Icons.shield_outlined,
    'shelter': Icons.holiday_village_outlined,
    'sync': Icons.cloud_sync_outlined,
    'offline': Icons.cloud_off,
    'photo': Icons.camera_alt_outlined,
    'gps': Icons.my_location,
    'appeal': Icons.flag_outlined,
    'complaint': Icons.flag_outlined,
    'otp': Icons.sms_outlined,
    'verif': Icons.verified_user_outlined,
    'aid card': Icons.badge_outlined,
    'score': Icons.stars_outlined,
    'population': Icons.people_outline,
    'risk': Icons.warning_amber_rounded,
    'pending': Icons.pending_actions,
    'approv': Icons.check_circle_outline,
    'reject': Icons.cancel_outlined,
    'save': Icons.save_outlined,
    'submit': Icons.send_outlined,
    'ask': Icons.send_outlined,
    'start': Icons.play_arrow_rounded,
    'track': Icons.location_searching,
    'profile': Icons.badge_outlined,
    'logout': Icons.logout,
    'voice': Icons.mic_none,
    'talk': Icons.support_agent,
    'language': Icons.translate,
    'alert': Icons.notifications_none,
    'user': Icons.people_outline,
    'famil': Icons.family_restroom,
    'review': Icons.rule,
    'report': Icons.campaign_outlined,
    'delivery': Icons.local_shipping_outlined,
    'campaign': Icons.campaign_outlined,
  };
  for (final e in m.entries) {
    if (s.contains(e.key)) return e.value;
  }
  return fallback;
}

Widget iconBox(IconData i, Color c) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
        color: c.withAlpha(32), borderRadius: BorderRadius.circular(12)),
    child: Icon(i, color: c, size: 22));

BoxDecoration box([bool on = false]) => BoxDecoration(
        color: on ? mint : Colors.white,
        border: Border.all(color: on ? teal : line),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4))
        ]);

const navs = <String, String>{
  'fdash': 'fdash:Home,reg:Register,offline:Offline,delivery:Deliver,chat:Help',
  'vdash': 'vdash:Home,tasks:Tasks,status:SOS,profile:Profile,chat:Help',
  'adash': 'adash:Home,event:Event',
  'ndash': 'ndash:Home,ngoform:Register',
  'ddash': 'ddash:Home,faq:Help',
  'admin': 'admin:Home,approval:Approvals',
  'home': 'home:Home,sos:SOS,routes:Routes,appeal:Appeal,faq:Help',
};
String role = 'fdash';
bool loggedIn = false;
const shared = {'lang', 'chat', 'voice', 'faq'};
const access = <String, Set<String>>{
  'fdash': {'fdash', 'reg', 'offline', 'damage', 'verify', 'delivery'},
  'vdash': {'vdash', 'profile', 'tasks', 'status'},
  'home': {'home', 'sos', 'status', 'routes', 'appeal'},
  'adash': {'adash', 'event'},
  'ndash': {'ndash', 'ngoform'},
  'ddash': {'ddash'},
  'admin': {'admin', 'approval'},
};
const publicPages = {'welcome', 'signin', 'register', 'ngoform'};
bool allowed(String id) =>
    publicPages.contains(id) ||
    (loggedIn && (access[role]!.contains(id) || shared.contains(id)));
const denied = 'Access denied: this page is not available for your role';
const why =
    'آپ کی معلومات صرف امداد کی رجسٹریشن اور تقسیم کے لیے استعمال ہوں گی۔';
bool urdu = false;
final lang = ValueNotifier(false);
const outlined = {
  'Register NGO',
  'Create account',
  'Take photo',
  'Add GPS location',
  'Use voice',
  'Reject',
  'Send SOS by SMS',
  'Sync now'
};
const icons = {
  'Home': Icons.dashboard_outlined,
  'Register': Icons.person_add_alt,
  'Offline': Icons.cloud_off,
  'Deliver': Icons.local_shipping_outlined,
  'Help': Icons.help_outline,
  'Tasks': Icons.checklist,
  'SOS': Icons.sos,
  'Profile': Icons.person_outline,
  'Routes': Icons.map_outlined,
  'Appeal': Icons.flag_outlined,
  'Event': Icons.campaign_outlined,
  'Approvals': Icons.verified_outlined
};

const ur = <String, String>{
  'Welcome back': 'خوش آمدید',
  'Together for a safer tomorrow': 'ایک محفوظ کل کے لیے ساتھ',
  'Transparent': 'شفاف',
  'Fair': 'منصفانہ',
  'Fast': 'تیز',
  'Access denied': 'رسائی ممنوع',
  'Access denied: this page is not available for your role':
      'رسائی ممنوع: یہ صفحہ آپ کے کردار کے لیے دستیاب نہیں',
  'A village elder or field officer can vouch for your household.':
      'گاؤں کا بزرگ یا فیلڈ آفیسر آپ کے گھرانے کی تصدیق کر سکتا ہے۔',
  'Active campaigns': 'فعال مہمات',
  'Active event risk': 'فعال سانحے کا خطرہ',
  'Active now': 'ابھی جاری',
  'Active shelters': 'فعال پناہ گاہیں',
  'Active teams': 'فعال ٹیمیں',
  'Active users': 'فعال صارفین',
  'Add GPS location': 'مقام شامل کریں',
  'Admin': 'ایڈمن',
  'Admin dashboard': 'ایڈمن ڈیش بورڈ',
  'Affected population': 'متاثرہ آبادی',
  'Alerts': 'الرٹس',
  'App language': 'ایپ کی زبان',
  'App push': 'ایپ نوٹیفکیشن',
  'Application': 'درخواست',
  'Approval': 'منظوری',
  'Approve': 'منظور کریں',
  'Approved': 'منظور شدہ',
  'Ask': 'پوچھیں',
  'Assess damage': 'نقصان کا جائزہ',
  'Assigned': 'تفویض شدہ',
  'Assigned team': 'مقرر ٹیم',
  'Assistant (sample)': 'معاون (نمونہ)',
  'Authority': 'اتھارٹی',
  'Authority dashboard': 'اتھارٹی ڈیش بورڈ',
  'Availability': 'دستیابی',
  'Back to chat': 'چیٹ پر واپس',
  'Brief notes': 'مختصر نوٹس',
  'CNIC (masked)': 'شناختی کارڈ (چھپا ہوا)',
  'CNIC and family details hidden.': 'شناختی کارڈ اور خاندان کی تفصیل چھپی ہے۔',
  'CNIC check': 'شناختی کارڈ کی جانچ',
  'Category': 'قسم',
  'Children': 'بچے',
  'Choose your role to continue': 'جاری رکھنے کے لیے اپنا کردار چنیں',
  'Complaint and appeal': 'شکایت اور اپیل',
  'Complaint or appeal': 'شکایت یا اپیل',
  'Completed': 'مکمل',
  'Confirm delivery': 'ترسیل کی تصدیق',
  'Connecting flood-affected families with reliable support.':
      'سیلاب متاثرہ خاندانوں کو قابل اعتماد مدد سے جوڑنا۔',
  'Consent to store data': 'ڈیٹا محفوظ کرنے کی رضامندی',
  'Contact': 'رابطہ',
  'Contact number': 'رابطہ نمبر',
  'Contact person': 'رابطہ شخص',
  'Create SOS request': 'ہنگامی مدد کی درخواست',
  'Create account': 'اکاؤنٹ بنائیں',
  'Critical': 'نازک',
  'Crops': 'فصلیں',
  'Dadu': 'دادو',
  'Damage assessment': 'نقصان کا جائزہ',
  'Deliveries': 'ترسیلات',
  'Deliveries today': 'آج کی ترسیلات',
  'Delivery': 'ترسیل',
  'Delivery evidence and sync': 'ترسیل کا ثبوت اور سنک',
  'Description': 'تفصیل',
  'Destroyed': 'تباہ',
  'Details': 'تفصیلات',
  'Disability': 'معذوری',
  'District': 'ضلع',
  'Donor': 'عطیہ دہندہ',
  'Donor dashboard': 'عطیہ دہندہ ڈیش بورڈ',
  'English': 'English',
  'FAQs and human support': 'عمومی سوالات اور انسانی مدد',
  'Families reached': 'مستفید خاندان',
  'Family size': 'خاندان کے افراد',
  'Field officer': 'فیلڈ آفیسر',
  'Field officer dashboard': 'فیلڈ آفیسر ڈیش بورڈ',
  'Flood victim': 'سیلاب متاثرہ',
  'Food': 'خوراک',
  'Food and water packs': 'خوراک اور پانی کے پیک',
  'Food pack dispatch': 'فوڈ پیک کی روانگی',
  'Food packs': 'فوڈ پیک',
  'Food packs delivered in UC Johi (sample)':
      'یو سی جوہی میں فوڈ پیک پہنچائے گئے (نمونہ)',
  'Full name': 'پورا نام',
  'Generate aid card': 'امدادی کارڈ بنائیں',
  'Get started': 'شروع کریں',
  'Given': 'دی گئی',
  'Gov High School Johi': 'گورنمنٹ ہائی اسکول جوہی',
  'Head east on Johi-Dadu Link Road. Avoid the flooded southern canal road.':
      'جوہی دادو لنک روڈ پر مشرق کی طرف جائیں۔ سیلاب زدہ جنوبی نہر والی سڑک سے بچیں۔',
  'High': 'زیادہ',
  'High (Dadu)': 'زیادہ (دادو)',
  'Household head': 'گھرانے کا سربراہ',
  'Household reference': 'گھرانے کا حوالہ',
  'Household registration': 'گھرانے کی رجسٹریشن',
  'Households enrolled': 'رجسٹر شدہ گھرانے',
  'Housing': 'رہائش',
  'How are priorities calculated?': 'ترجیحات کیسے طے ہوتی ہیں؟',
  'How do I register without a CNIC?': 'شناختی کارڈ کے بغیر رجسٹر کیسے ہوں؟',
  'In progress': 'جاری',
  'Issue type': 'مسئلے کی قسم',
  'Jacobabad': 'جیکب آباد',
  'Language': 'زبان',
  'Language and notifications': 'زبان اور اطلاعات',
  'Larkana': 'لاڑکانہ',
  'Latest update': 'تازہ ترین اطلاع',
  'Life-threatening emergency?': 'جان کو خطرہ؟',
  'Livestock': 'مویشی',
  'Logout': 'لاگ آؤٹ',
  'Low': 'کم',
  'M. Yousuf, UC Johi': 'ایم۔ یوسف، یو سی جوہی',
  'Medicine': 'دوا',
  'Medium': 'درمیانہ',
  'Method': 'طریقہ',
  'Missing member': 'لاپتہ فرد',
  'My dashboard': 'میرا ڈیش بورڈ',
  'My profile': 'میری پروفائل',
  'My tasks': 'میرے کام',
  'NGO': 'این جی او',
  'NGO dashboard': 'این جی او ڈیش بورڈ',
  'NGO name': 'این جی او کا نام',
  'NGO registration': 'این جی او رجسٹریشن',
  'NGO registration form': 'این جی او رجسٹریشن فارم',
  'Next aid': 'اگلی امداد',
  'Next update': 'اگلی اطلاع',
  'Next: damage assessment': 'اگلا: نقصان کا جائزہ',
  'Next: deliver water packs': 'اگلا: پانی کے پیک پہنچائیں',
  'Not connected yet.': 'ابھی منسلک نہیں۔',
  'Not given': 'نہیں دی',
  'Number of people': 'افراد کی تعداد',
  'Offline household capture': 'آف لائن گھرانے کا اندراج',
  'Offline mode': 'آف لائن موڈ',
  'On call': 'کال پر',
  'On the way': 'راستے میں',
  'Partial': 'جزوی',
  'Pending': 'زیر التوا',
  'Pending NGO approvals': 'زیر التوا این جی او منظوریاں',
  'Pending NGOs': 'زیر التوا این جی اوز',
  'Pending sync': 'سنک باقی',
  'Pending sync, not uploaded yet': 'سنک باقی، ابھی اپ لوڈ نہیں ہوا',
  'Phone number': 'فون نمبر',
  'Photo and signature': 'تصویر اور دستخط',
  'Preferred area': 'پسندیدہ علاقہ',
  'Pregnant': 'حاملہ',
  'Preview': 'پیش نظارہ',
  'Priority score': 'ترجیحی اسکور',
  'Received': 'موصول',
  'Recipient': 'وصول کنندہ',
  'Record delivery': 'ترسیل درج کریں',
  'Register': 'رجسٹر کریں',
  'Register NGO': 'این جی او رجسٹر کریں',
  'Register household': 'گھرانہ رجسٹر کریں',
  'Registration number': 'رجسٹریشن نمبر',
  'Reject': 'مسترد کریں',
  'Relief assistant': 'امدادی معاون',
  'Report flood event': 'سیلاب کی اطلاع دیں',
  'Request type': 'درخواست کی قسم',
  'Rescue': 'ریسکیو',
  'Review NGO requests': 'این جی او درخواستیں دیکھیں',
  'Route': 'راستہ',
  'SMS fallback': 'ایس ایم ایس متبادل',
  'SOS': 'ایس او ایس',
  'SOS response': 'ایس او ایس جواب',
  'SOS status (demo)': 'ایس او ایس کی صورتحال (ڈیمو)',
  'Safe places and routes': 'محفوظ مقامات اور راستے',
  'Save assessment': 'جائزہ محفوظ کریں',
  'Save offline record': 'آف لائن محفوظ کریں',
  'Save profile': 'پروفائل محفوظ کریں',
  'Save settings': 'ترتیبات محفوظ کریں',
  'Send OTP': 'او ٹی پی بھیجیں',
  'Send SOS': 'مدد بھیجیں',
  'Send SOS by SMS': 'ایس ایم ایس سے مدد بھیجیں',
  'Severe': 'شدید',
  'Severity': 'شدت',
  'Shelter': 'پناہ گاہ',
  'Short note': 'مختصر نوٹ',
  'Show': 'دکھائیں',
  'Sign in': 'سائن ان',
  'Skills': 'مہارتیں',
  'Smart relief. Fair distribution.': 'ذہین امداد۔ منصفانہ تقسیم۔',
  'Start task': 'کام شروع کریں',
  'Submit appeal': 'اپیل جمع کریں',
  'Submit for approval': 'منظوری کے لیے جمع کریں',
  'Submit report': 'رپورٹ جمع کریں',
  'Sync now': 'ابھی سنک کریں',
  'Take photo': 'تصویر لیں',
  'Talk to a person': 'کسی انسان سے بات کریں',
  'Tasks today': 'آج کے کام',
  'Today': 'آج',
  'Track my SOS': 'میری مدد کی صورتحال',
  'Under review': 'زیر جائزہ',
  'Union council': 'یونین کونسل',
  'Use SOS.': 'ایس او ایس استعمال کریں۔',
  'Use voice': 'آواز استعمال کریں',
  'Verification and QR aid card': 'تصدیق اور کیو آر امدادی کارڈ',
  'Verified': 'تصدیق شدہ',
  'Verifier name': 'تصدیق کنندہ کا نام',
  'Verify and issue aid card': 'تصدیق کریں اور کارڈ جاری کریں',
  'Village elder vouch': 'گاؤں کے بزرگ کی ضمانت',
  'Voice assistant': 'صوتی معاون',
  'Voice input': 'صوتی ان پٹ',
  'Volunteer': 'رضاکار',
  'Volunteer dashboard': 'رضاکار ڈیش بورڈ',
  'Volunteer profile': 'رضاکار پروفائل',
  'Volunteer tasks': 'رضاکار کے کام',
  'Volunteers': 'رضاکار',
  'Vulnerability': 'کمزوری',
  'Vulnerability, damage, family size and zone risk.':
      'کمزوری، نقصان، خاندان کا حجم اور علاقے کا خطرہ۔',
  'Water': 'پانی',
  'Weekends': 'ہفتہ وار تعطیل',
  'Welcome to ReliefBridge AI': 'ریلیف برج اے آئی میں خوش آمدید',
  'Where is the nearest safe shelter?': 'قریب ترین محفوظ پناہ گاہ کہاں ہے؟',
  'Widow': 'بیوہ',
  'You': 'آپ',
  'Your question': 'آپ کا سوال',
  'Zone': 'علاقہ',
  'Elderly 60+': 'بزرگ 60+',
  'Elder': 'بزرگ',
  'Sign In & OTP Verification': 'سائن ان اور او ٹی پی تصدیق',
  'Mobile Sign In': 'موبائل سائن ان',
  'Phone Number': 'فون نمبر',
  'Enter 6-Digit OTP': '6 ہندسوں کا او ٹی پی درج کریں',
  'Demo code, no SMS is sent': 'ڈیمو کوڈ، کوئی ایس ایم ایس نہیں بھیجا جاتا',
  'OTP is used to secure your ReliefBridge AI access.':
      'او ٹی پی آپ کی رسائی محفوظ بنانے کے لیے ہے۔',
  'Role (demo)': 'کردار (ڈیمو)',
  'Verify & Sign In': 'تصدیق کریں اور سائن ان',
  'Resend OTP': 'او ٹی پی دوبارہ بھیجیں',
  'Get Started': 'شروع کریں',
  'Sign In': 'سائن ان',
  'Home': 'ہوم',
  'Offline': 'آف لائن',
  'Deliver': 'ترسیل',
  'Help': 'مدد',
  'Tasks': 'کام',
  'Profile': 'پروفائل',
  'Routes': 'راستے',
  'Appeal': 'اپیل',
  'Event': 'واقعہ',
  'Approvals': 'منظوریاں',
  'Demo': 'ڈیمو',
  'Smart Relief. Fair Distribution.\nStronger Communities.':
      'ذہین امداد۔ منصفانہ تقسیم۔\nمضبوط برادریاں۔',
  'Connecting flood-affected families with timely, transparent and reliable relief support.':
      'سیلاب متاثرہ خاندانوں کو بروقت، شفاف اور قابل اعتماد امداد سے جوڑنا۔',
  'Your food pack dispatch is scheduled for 29 Nov, 10:00 AM.':
      'آپ کے فوڈ پیک کی روانگی 29 نومبر، صبح 10:00 بجے ہے۔',
  '29 Nov at 10:00 AM, UC Johi': '29 نومبر صبح 10:00 بجے، یو سی جوہی',
  'Water rising around home': 'گھر کے ارد گرد پانی بڑھ رہا ہے',
  'Smart relief': 'ذہین امداد',
};
String tr(String t) => urdu ? ur[t] ?? t : t;

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
      valueListenable: lang,
      builder: (_, isUrdu, __) => MaterialApp(
            title: 'ReliefBridge AI',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorSchemeSeed: teal,
              scaffoldBackgroundColor: bg,
              appBarTheme:
                  const AppBarTheme(backgroundColor: bg, surfaceTintColor: bg),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: line)),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            builder: (_, child) => Directionality(
                textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                child: ColoredBox(
                    color: line,
                    child: Center(
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: child!)))),
            home: const Screen('welcome'),
          ));
}

class Screen extends StatefulWidget {
  const Screen(this.id, {super.key});
  final String id;
  @override
  State<Screen> createState() => _ScreenState();
}

class _ScreenState extends State<Screen> {
  final picked = <int, int>{};
  final typed = <int, String>{};
  String? gps, photo;
  String chosen = 'fdash';

  Map<String, String> data() {
    final out = <String, String>{
      if (gps != null) 'gps': gps!,
      if (photo != null) 'photo': photo!
    };
    final parts = pages[widget.id]![1].split(';');
    for (var i = 0; i < parts.length; i++) {
      final p = parts[i].split('|');
      if (p[0] == 'f') out[p[1]] = typed[i] ?? p[2];
      if (p[0] == 'o') out[p[1]] = p[2].split(',')[picked[i] ?? 0];
    }
    return out;
  }

  void say(String text) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> act(String a) async {
    if (a.startsWith('save:')) {
      if (data()['Consent to store data'] == 'Not given')
        return say('Consent is needed before saving');
      final result = await save(a.substring(5), data());
      say(a == 'save:sos'
          ? 'TEST ONLY, no rescue team is alerted. $result'
          : result);
    } else if (a == 'sync') {
      say('${await sync()} records waiting');
    } else if (a == 'gps') {
      gps = await location();
      say(gps == null ? 'Location not available' : 'Location added: $gps');
    } else if (a == 'photo') {
      photo = await takePhoto();
      say(photo == null ? 'No photo taken' : 'Photo added');
    } else if (a == 'sms') {
      final ok = await sms('SOS ${data().values.join(', ')}');
      say(ok ? 'Now press send in your SMS app' : 'Could not open SMS');
    } else if (a == 'ask') {
      say(await ask(data()['Your question'] ?? ''));
    } else {
      say(a);
    }
  }

  void go(String to) {
    if (to.startsWith('!')) {
      act(to.substring(1));
      return;
    }
    final logout = to == 'signin' && loggedIn;
    if (to == 'signin') {
      role = 'fdash';
      loggedIn = false;
    }
    final isHome = navs.containsKey(to);
    if (isHome && loggedIn && to != role) return say(denied);
    if (!isHome && !allowed(to)) return say(denied);
    if (isHome) {
      role = to;
      loggedIn = true;
    }
    final route = MaterialPageRoute(builder: (_) => Screen(to));
    if (isHome || logout) {
      Navigator.pushAndRemoveUntil(context, route, (_) => false);
    } else {
      Navigator.push(context, route);
    }
  }

  Widget card(String title, String sub) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: box(),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          iconBox(iconFor(title, Icons.info_outline),
              title.contains('SOS') ? red : accent(title)),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(title),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: navy)),
              if (sub.isNotEmpty)
                Text(tr(sub), style: const TextStyle(color: Color(0xFF52606D))),
            ]),
          ),
        ]),
      );

  Widget stat(String label, String value) {
    final bad = value.startsWith('High');
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.all(12),
        decoration: box(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          iconBox(iconFor(label, Icons.insights_outlined),
              bad ? red : accent(label)),
          const SizedBox(height: 10),
          Text(tr(value),
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: bad ? red : navy)),
          Text(tr(label),
              style: const TextStyle(fontSize: 12, color: Color(0xFF52606D))),
        ]),
      ),
    );
  }

  Widget hero(String title) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: grad,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
                color: Color(0x330B2E4F), blurRadius: 16, offset: Offset(0, 6))
          ],
        ),
        child: Stack(children: [
          const Positioned(
              right: -30,
              top: -34,
              child:
                  CircleAvatar(radius: 74, backgroundColor: Color(0x14FFFFFF))),
          const Positioned(
              right: 50,
              bottom: -40,
              child:
                  CircleAvatar(radius: 40, backgroundColor: Color(0x10FFFFFF))),
          Row(children: [
            CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white24,
                child: Icon(iconFor(title, Icons.dashboard_outlined),
                    color: Colors.white, size: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('Welcome back'),
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13)),
                    Text(tr(title),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                  ]),
            ),
          ]),
        ]),
      );

  Widget gradButton(String label, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: label == 'Send SOS'
                      ? const [red, Color(0xFFFF8A4C)]
                      : grad),
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 4))
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(iconFor(label), color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(tr(label),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ),
      );

  Widget button(String label, String to) {
    final light = outlined.contains(label) ||
        (widget.id == 'welcome' && label == 'Sign In');
    if (!light) return gradButton(label, () => go(to));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            foregroundColor: navy,
            backgroundColor: Colors.white,
            side: const BorderSide(color: teal, width: 1.4)),
        onPressed: () => go(to),
        icon: Icon(iconFor(label), size: 20),
        label: Text(tr(label),
            style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget part(int i, String spec) {
    final p = spec.split('|');
    switch (p[0]) {
      case 'f':
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr(p[1]),
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            TextFormField(
                initialValue: p[2],
                onChanged: (v) => typed[i] = v,
                decoration: const InputDecoration(isDense: true)),
          ]),
        );
      case 'o':
        final options = p[2].split(',');
        final current = picked[i] ?? (p[1] == 'App language' && urdu ? 1 : 0);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(p[1]),
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var n = 0; n < options.length; n++)
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  setState(() => picked[i] = n);
                  if (p[1] == 'App language') {
                    urdu = n == 1;
                    lang.value = urdu;
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: current == n
                      ? BoxDecoration(
                          gradient: const LinearGradient(colors: grad),
                          borderRadius: BorderRadius.circular(14))
                      : box(),
                  child: Text(tr(options[n]),
                      style: TextStyle(
                          color: current == n ? Colors.white : null,
                          fontWeight: FontWeight.w600)),
                ),
              ),
          ]),
          const SizedBox(height: 12),
        ]);
      case 'b':
        return button(p[1], p[2]);
      case 's':
        return Column(children: [
          for (var n = 1; n < p.length; n += 4)
            Row(children: [
              stat(p[n], p[n + 1]),
              if (n + 3 < p.length)
                stat(p[n + 2], p[n + 3])
              else
                const Spacer(),
            ]),
          const SizedBox(height: 8),
        ]);
      default:
        return card(p[1], p[2]);
    }
  }

  List<Widget> welcome() => [
        const RippleLogo(),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOut,
          builder: (_, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(
                  offset: Offset(0, (1 - v) * 24), child: child)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(tr('Welcome to ReliefBridge AI'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 10),
            Text(tr('Smart Relief. Fair Distribution.\nStronger Communities.'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: teal, height: 1.4)),
            const SizedBox(height: 10),
            Text(
                tr('Connecting flood-affected families with timely, transparent and reliable relief support.'),
                textAlign: TextAlign.center),
            const SizedBox(height: 28),
            button('Get Started', 'signin'),
            button('Sign In', 'signin'),
          ]),
        ),
      ];

  Widget panel(List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: box(),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      );

  List<Widget> signIn() {
    const bold =
        TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: navy);
    const small = TextStyle(fontSize: 12, color: Colors.blueGrey);
    const code = '482916';
    return [
      Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            gradient: const LinearGradient(colors: grad),
            borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          const CircleAvatar(
              radius: 24,
              backgroundColor: Colors.white24,
              child: Icon(Icons.lock_outline, color: Colors.white)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(tr('Sign In & OTP Verification'),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white))),
        ]),
      ),
      panel([
        Text(tr('Mobile Sign In'), style: bold),
        const SizedBox(height: 12),
        Text(tr('Phone Number'),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        Row(textDirection: TextDirection.ltr, children: [
          Container(
              padding: const EdgeInsets.all(13),
              decoration: box(true),
              child: const Text('+92')),
          const SizedBox(width: 8),
          Expanded(
              child: TextFormField(
                  initialValue: '300 4128901',
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(Icons.phone_outlined, color: teal)))),
        ]),
        const SizedBox(height: 12),
        button('Send OTP', '!Demo only, no SMS is sent'),
        Text(tr('OTP is used to secure your ReliefBridge AI access.'),
            style: small),
      ]),
      panel([
        Text(tr('Enter 6-Digit OTP'), style: bold),
        Text(tr('Demo code, no SMS is sent'), style: small),
        const SizedBox(height: 12),
        Row(
            textDirection: TextDirection.ltr,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var n = 0; n < code.length; n++)
                Container(
                  width: 42,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: mint,
                      border: Border.all(color: teal),
                      borderRadius: BorderRadius.circular(12)),
                  child: Text(code[n], style: bold),
                ),
            ]),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: chosen,
          decoration:
              InputDecoration(labelText: tr('Role (demo)'), isDense: true),
          items: [
            DropdownMenuItem(value: 'fdash', child: Text(tr('Field officer'))),
            DropdownMenuItem(value: 'vdash', child: Text(tr('Volunteer'))),
            DropdownMenuItem(value: 'home', child: Text(tr('Flood victim'))),
            DropdownMenuItem(value: 'adash', child: Text(tr('Authority'))),
            DropdownMenuItem(value: 'ndash', child: Text(tr('NGO'))),
            DropdownMenuItem(value: 'ddash', child: Text(tr('Donor'))),
            DropdownMenuItem(value: 'admin', child: Text(tr('Admin'))),
          ],
          onChanged: (v) => chosen = v!,
        ),
        const SizedBox(height: 12),
        gradButton('Verify & Sign In', () => go(chosen)),
        TextButton(
            onPressed: () => go('!Demo only, no SMS is sent'),
            child: Text(tr('Resend OTP'))),
      ]),
      button('Create account', 'register'),
      button('Register NGO', 'ngoform'),
    ];
  }

  Widget navItem(String item) {
    final to = item.split(':')[0], label = item.split(':')[1];
    final on = to == widget.id;
    return Expanded(
      child: InkWell(
        onTap: () {
          if (!on) go(to);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
              color: on ? mint : null, borderRadius: BorderRadius.circular(12)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icons[label] ?? Icons.circle_outlined,
                color: on ? teal : Colors.blueGrey),
            Text(tr(label),
                maxLines: 1,
                style: TextStyle(
                    fontSize: 11, color: on ? teal : Colors.blueGrey)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Directionality.of(context); // rebuild when the language changes
    if (!allowed(widget.id)) {
      return Scaffold(
        appBar: AppBar(title: Text(tr('Access denied'))),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_outline, size: 56, color: red),
                const SizedBox(height: 12),
                Text(tr(denied), textAlign: TextAlign.center),
                const SizedBox(height: 20),
                FilledButton(
                    onPressed: () => go('signin'), child: Text(tr('Sign In'))),
              ]),
        ),
      );
    }
    final page = pages[widget.id]!;
    final parts = page[1].split(';');
    final isWelcome = widget.id == 'welcome';
    final dash = navs.containsKey(widget.id);
    final signedIn = !isWelcome &&
        widget.id != 'signin' &&
        widget.id != 'register' &&
        !(widget.id == 'ngoform' && role != 'ndash');
    return Scaffold(
      appBar: AppBar(
        title: Navigator.canPop(context)
            ? null
            : const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.water_drop, color: teal),
                SizedBox(width: 6),
                Text('ReliefBridge AI',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: navy)),
              ]),
        actions: [
          OutlinedButton(
            onPressed: () {
              urdu = !urdu;
              lang.value = urdu;
            },
            child: const Text('EN / اردو'),
          ),
          if (signedIn)
            IconButton(
                icon: const Icon(Icons.person_outline),
                onPressed: () => go('lang')),
          if (signedIn)
            IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Logout',
                onPressed: () => go('signin')),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (isWelcome)
          ...welcome()
        else if (widget.id == 'signin')
          ...signIn()
        else ...[
          if (dash)
            hero(page[0])
          else
            Row(children: [
              Expanded(
                  child: Text(tr(page[0]),
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: navy))),
              DecoratedBox(
                  decoration: BoxDecoration(
                      color: mint, borderRadius: BorderRadius.circular(8)),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      child: Text(tr('Demo'),
                          style: const TextStyle(fontSize: 11)))),
            ]),
          const SizedBox(height: 14),
          for (var i = 0; i < parts.length; i++) part(i, parts[i]),
        ],
      ]),
      bottomNavigationBar: !signedIn
          ? null
          : Container(
              decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                  boxShadow: [
                    BoxShadow(color: Color(0x22000000), blurRadius: 14)
                  ]),
              padding: const EdgeInsets.all(6),
              child: SafeArea(
                  child: Row(children: [
                for (final item in navs[role]!.split(',')) navItem(item)
              ])),
            ),
    );
  }
}

class RippleLogo extends StatefulWidget {
  const RippleLogo({super.key});
  @override
  State<RippleLogo> createState() => _RippleLogoState();
}

class _RippleLogoState extends State<RippleLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))
        ..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 280,
        child: AnimatedBuilder(
          animation: c,
          builder: (_, __) => CustomPaint(
            painter: _RipplePainter(c.value),
            child: Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: grad,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Color(0x550FA3A3),
                        blurRadius: 24,
                        spreadRadius: 2)
                  ],
                ),
                child:
                    const Icon(Icons.water_drop, color: Colors.white, size: 48),
              ),
            ),
          ),
        ),
      );
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final center = Offset(s.width / 2, s.height / 2);
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      final radius = 48 + p * 105;
      canvas.drawCircle(center, radius,
          Paint()..color = teal.withAlpha(((1 - p) * 26).round()));
      canvas.drawCircle(
          center,
          radius,
          Paint()
            ..color = teal.withAlpha(((1 - p) * 115).round())
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.t != t;
}
