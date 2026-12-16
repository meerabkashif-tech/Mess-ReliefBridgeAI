import 'package:flutter/material.dart';
import 'services.dart';

void main() => runApp(const MyApp());

const navy = Color(0xFF132F4C);
const teal = Color(0xFF14646B);
const red = Color(0xFFD92D20);

/// key: [title, parts]. Parts are split by ';', fields by '|'.
/// c = card, f = input, o = options, b = button, s = stat grid.
const pages = <String, List<String>>{
  'welcome': ['Welcome to ReliefBridge AI', 'c|Smart relief. Fair distribution.|Connecting flood-affected families with reliable support.;b|Get started|signin'],
  'signin': ['Sign in', 'f|Phone number|+92 300 4128901;f|6-digit OTP (demo)|482916;c|Choose your role to continue|;b|Field officer|fdash;b|Volunteer|vdash;b|Flood victim|home;b|Authority|adash;b|NGO|ndash;b|Donor|ddash;b|Admin|admin;b|Create account|register;b|Register NGO|ngoform'],
  'register': ['Create account', 'f|Full name|;f|Phone number|;b|Send OTP|!Demo only, no SMS is sent;f|6-digit OTP|;b|Register|!Account created (demo)'],
  'adash': ['Authority dashboard', 's|Active event risk|High (Dadu)|Affected population|14,800|Active teams|12|Deliveries today|310 / 320;b|Report flood event|event'],
  'ndash': ['NGO dashboard', 's|Approval|Approved|Food packs|450|Active shelters|3|Volunteers|24;b|NGO registration form|ngoform'],
  'ddash': ['Donor dashboard', 's|Active campaigns|2|Families reached|310;c|Latest update|Food packs delivered in UC Johi (sample)'],
  'admin': ['Admin dashboard', 's|Pending NGOs|2|Active users|48;b|Review NGO requests|approval'],
  'ngoform': ['NGO registration', 'f|NGO name|;f|Registration number|;f|Contact person|;f|Phone number|;f|District|Dadu;b|Submit for approval|!Submitted, pending approval (demo)'],
  'approval': ['Pending NGO approvals', 'c|Sample NGO 1, Dadu|Pending;b|Approve|!NGO approved (demo);b|Reject|!NGO rejected (demo);c|Sample NGO 2, Larkana|Pending'],
  'event': ['Report flood event', 'o|District|Dadu,Larkana,Jacobabad;f|Union council|Johi;o|Severity|Low,Medium,High,Critical;f|Details|;b|Submit report|!Event reported (demo)'],
  'lang': ['Language and notifications', 'o|App language|English,اردو;o|Alerts|App push,SMS fallback;c|Preview|Your food pack dispatch is scheduled for 29 Nov, 10:00 AM.;b|Save settings|!Settings saved (demo)'],
  'fdash': ['Field officer dashboard', 's|Tasks today|2|Households enrolled|14|Deliveries|8 / 12|Pending sync|3;c|Next: damage assessment|HH-2026-0418, UC Johi. Due 2:00 PM;b|Register household|reg;b|Assess damage|damage;b|Verify and issue aid card|verify;b|Record delivery|delivery'],
  'reg': ['Household registration', 'f|Household head|Muhammad Yousuf;f|CNIC (masked)|41201-*******-3;f|Contact number|+92 301 8842109;f|Family size|6;o|Vulnerability|Elderly 60+,Disability,Widow,Pregnant,Children;c|رضامندی|$why;o|Consent to store data|Not given,Given;b|Register household|!save:household'],
  'offline': ['Offline household capture', 'c|Offline mode|Last sync: today 09:15 AM;f|Household head|Kareem Bux;f|Family size|5;f|Zone|UC Johi;c|رضامندی|$why;o|Consent to store data|Not given,Given;b|Save offline record|!save:household;b|Sync now|!sync;c|Saliha, 4 members|Pending sync'],
  'damage': ['Damage assessment', 'c|HH-2026-0418|M. Yousuf, UC Johi;o|Category|Housing,Crops,Livestock;o|Severity|Partial,Severe,Destroyed;f|Brief notes|Wall collapsed;b|Add GPS location|!gps;b|Take photo|!photo;b|Save assessment|!save:damage'],
  'verify': ['Verification and QR aid card', 'f|Verifier name|Haji Abdul Karim;o|Method|Village elder vouch,CNIC check;c|Aid card HH-2026-0418|CNIC and family details hidden.;b|Generate aid card|!Aid card generated (demo)'],
  'delivery': ['Delivery evidence and sync', 'c|Offline mode|Pending sync, not uploaded yet;f|Recipient|HH-2026-0418;f|Food and water packs|1;c|Photo and signature|GPS 26.6921 N, 67.6134 E;b|Confirm delivery|!save:delivery;b|Take photo|!photo;b|Add GPS location|!gps'],
  'vdash': ['Volunteer dashboard', 's|Assigned|2|In progress|1|Completed|5|Deliveries|20 units;c|Next: deliver water packs|Gov High School Shelter, today 5:00 PM;b|My tasks|tasks;b|SOS response|status;b|My profile|profile'],
  'profile': ['Volunteer profile', 'f|Full name|Tariq Mahmood;f|Contact|+92 321 5540192;f|Skills|First aid, boat navigation;o|Availability|Today,Weekends,On call;f|Preferred area|UC Johi;b|Save profile|!Profile saved (demo)'],
  'tasks': ['Volunteer tasks', 'o|Show|Assigned,In progress,Completed;c|Damage assessment, HH-0418|UC Johi East, due 2:00 PM;c|Deliver water packs (20 units)|Gov High School Shelter, 5:00 PM;b|Start task|!Task started (demo)'],
  'home': ['My dashboard', 's|Application|Verified|Priority score|92 / 100|Next aid|29 Nov|SOS|Assigned;c|Food pack dispatch|29 Nov at 10:00 AM, UC Johi;b|Send SOS|sos;b|Track my SOS|status;b|Safe places and routes|routes;b|Complaint or appeal|appeal'],
  'sos': ['Create SOS request', 'o|Request type|Rescue,Food,Water,Medicine,Shelter;f|Number of people|4;f|Short note|Water rising around home;b|Send SOS|!save:sos;b|Send SOS by SMS|!sms;b|Add GPS location|!gps'],
  'status': ['SOS status (demo)', 'c|SOS-9042, boat rescue|Critical. 4 people, submitted 10:18 AM;s|Assigned team|Boat Unit 02|Next update|12 mins;c|Received|10:18 AM;c|Assigned|10:22 AM;c|On the way|Active now'],
  'routes': ['Safe places and routes', 'c|Gov High School Johi|1.8 km, open, 120 beds;c|Route|Head east on Johi-Dadu Link Road. Avoid the flooded southern canal road.'],
  'appeal': ['Complaint and appeal', 'c|Appeal #CMP-204|Under review;o|Issue type|Priority score,Missing member,Delivery;f|Household reference|HH-2026-0418;f|Description|Elderly mother was missed;b|Submit appeal|!save:appeal'],
  'chat': ['Relief assistant', 'c|Life-threatening emergency?|Use SOS.;c|You|Where is the nearest safe shelter?;c|Assistant (sample)|Gov High School Johi, 1.8 km east.;f|Your question|;b|Ask|!ask;b|Use voice|voice'],
  'voice': ['Voice assistant', 'o|Language|English,اردو;c|Voice input|Not connected yet.;b|Back to chat|chat'],
  'faq': ['FAQs and human support', 'c|How do I register without a CNIC?|A village elder or field officer can vouch for your household.;c|How are priorities calculated?|Vulnerability, damage, family size and zone risk.;b|Talk to a person|!Support request sent (demo)'],
};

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
const why = 'آپ کی معلومات صرف امداد کی رجسٹریشن اور تقسیم کے لیے استعمال ہوں گی۔';
bool urdu = false;
final lang = ValueNotifier(false);
const bg = Color(0xFFF4F8F8), mint = Color(0xFFE3F2F1), line = Color(0xFFD8E2E4);
const outlined = {'Register NGO', 'Create account', 'Take photo', 'Add GPS location', 'Use voice', 'Reject', 'Send SOS by SMS', 'Sync now'};
const icons = {'Home': Icons.dashboard_outlined, 'Register': Icons.person_add_alt, 'Offline': Icons.cloud_off, 'Deliver': Icons.local_shipping_outlined,
  'Help': Icons.help_outline, 'Tasks': Icons.checklist, 'SOS': Icons.sos, 'Profile': Icons.person_outline, 'Routes': Icons.map_outlined,
  'Appeal': Icons.flag_outlined, 'Event': Icons.campaign_outlined, 'Approvals': Icons.verified_outlined};

BoxDecoration box([bool on = false]) => BoxDecoration(
    color: on ? mint : Colors.white,
    border: Border.all(color: on ? teal : line),
    borderRadius: BorderRadius.circular(10));
const ur = {
  'Sign in': 'سائن ان', 'Get started': 'شروع کریں', 'Field officer': 'فیلڈ افسر', 'Volunteer': 'رضاکار',
  'Flood victim': 'سیلاب متاثرہ', 'My dashboard': 'میرا ڈیش بورڈ', 'Create SOS request': 'ہنگامی مدد کی درخواست',
  'Send SOS': 'مدد بھیجیں', 'Send SOS by SMS': 'ایس ایم ایس سے مدد بھیجیں', 'Add GPS location': 'مقام شامل کریں',
  'Register household': 'گھرانہ رجسٹر کریں', 'Assess damage': 'نقصان کا جائزہ', 'Damage assessment': 'نقصان کا جائزہ',
  'Household registration': 'گھرانے کی رجسٹریشن', 'Take photo': 'تصویر لیں', 'Sync now': 'ابھی بھیجیں',
  'Save assessment': 'جائزہ محفوظ کریں', 'Save offline record': 'آف لائن محفوظ کریں',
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
              appBarTheme: const AppBarTheme(backgroundColor: bg, surfaceTintColor: bg),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: line)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            builder: (_, child) => Directionality(
                textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr, child: child!),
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

  Map<String, String> data() {
    final out = <String, String>{if (gps != null) 'gps': gps!, if (photo != null) 'photo': photo!};
    final parts = pages[widget.id]![1].split(';');
    for (var i = 0; i < parts.length; i++) {
      final p = parts[i].split('|');
      if (p[0] == 'f') out[p[1]] = typed[i] ?? p[2];
      if (p[0] == 'o') out[p[1]] = p[2].split(',')[picked[i] ?? 0];
    }
    return out;
  }

  void say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> act(String a) async {
    if (a.startsWith('save:')) {
      if (data()['Consent to store data'] == 'Not given') return say('Consent is needed before saving');
      final result = await save(a.substring(5), data());
      say(a == 'save:sos' ? 'TEST ONLY, no rescue team is alerted. $result' : result);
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
    if (to == 'signin') role = 'fdash';
    if (navs.containsKey(to)) role = to;
    final route = MaterialPageRoute(builder: (_) => Screen(to));
    if (navs.containsKey(to)) {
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (sub.isNotEmpty) Text(sub),
        ]),
      );

  Widget stat(String label, String value) => Expanded(
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.all(12),
          decoration: box(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            Text(value,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: value.startsWith('High') ? red : navy)),
          ]),
        ),
      );

  Widget button(String label, String to) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(9));
    const size = Size.fromHeight(48);
    final child = Text(tr(label), style: const TextStyle(fontWeight: FontWeight.w600));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: outlined.contains(label) || (widget.id == 'welcome' && label == 'Sign In')
          ? OutlinedButton(
              style: OutlinedButton.styleFrom(
                  minimumSize: size, shape: shape, foregroundColor: navy, backgroundColor: Colors.white, side: const BorderSide(color: navy)),
              onPressed: () => go(to),
              child: child)
          : FilledButton(
              style: FilledButton.styleFrom(
                  minimumSize: size, shape: shape, foregroundColor: Colors.white, backgroundColor: label == 'Send SOS' ? red : navy),
              onPressed: () => go(to),
              child: child),
    );
  }

  Widget part(int i, String spec) {
    final p = spec.split('|');
    switch (p[0]) {
      case 'f':
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p[1], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: p[2],
              onChanged: (v) => typed[i] = v,
              decoration: const InputDecoration(isDense: true),
            ),
          ]),
        );
      case 'o':
        final options = p[2].split(',');
        final current = picked[i] ?? (p[1] == 'App language' && urdu ? 1 : 0);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p[1], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var n = 0; n < options.length; n++)
              InkWell(
                onTap: () {
                  setState(() => picked[i] = n);
                  if (p[1] == 'App language') {
                    urdu = n == 1;
                    lang.value = urdu;
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: box(current == n),
                  child: Text(options[n]),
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
              if (n + 3 < p.length) stat(p[n + 2], p[n + 3]) else const Spacer(),
            ]),
          const SizedBox(height: 8),
        ]);
      default:
        return card(p[1], p[2]);
    }
  }

  List<Widget> welcome() => [
        const SizedBox(height: 24),
        const CircleAvatar(radius: 70, backgroundColor: mint, child: Icon(Icons.houseboat_outlined, size: 70, color: teal)),
        const SizedBox(height: 24),
        const Text('Welcome to ReliefBridge AI',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: navy)),
        const SizedBox(height: 8),
        const Text('Smart Relief. Fair Distribution.\nStronger Communities.',
            textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, color: teal)),
        const SizedBox(height: 8),
        const Text('Connecting flood-affected families with timely, transparent and reliable relief support.',
            textAlign: TextAlign.center),
        const SizedBox(height: 20),
        button('Get Started', 'signin'),
        button('Sign In', 'signin'),
      ];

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
          decoration: BoxDecoration(color: on ? mint : null, borderRadius: BorderRadius.circular(10)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icons[label] ?? Icons.circle_outlined, color: on ? teal : Colors.blueGrey),
            Text(label, maxLines: 1, style: TextStyle(fontSize: 11, color: on ? teal : Colors.blueGrey)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Directionality.of(context); // rebuild when the language changes
    final page = pages[widget.id]!;
    final parts = page[1].split(';');
    final isWelcome = widget.id == 'welcome';
    final signedIn = !isWelcome && widget.id != 'signin' && widget.id != 'register' &&
        !(widget.id == 'ngoform' && role != 'ndash');
    return Scaffold(
      appBar: AppBar(
        title: Navigator.canPop(context)
            ? null
            : const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.water_drop_outlined, color: teal),
                SizedBox(width: 6),
                Text('ReliefBridge AI', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ]),
        actions: [
          OutlinedButton(
            onPressed: () {
              urdu = !urdu;
              lang.value = urdu;
            },
            child: const Text('EN / اردو'),
          ),
          if (signedIn) IconButton(icon: const Icon(Icons.person_outline), onPressed: () => go('lang')),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (isWelcome)
          ...welcome()
        else ...[
          Row(children: [
            Expanded(child: Text(tr(page[0]), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: navy))),
            const DecoratedBox(
                decoration: BoxDecoration(color: mint),
                child: Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3), child: Text('Demo', style: TextStyle(fontSize: 11)))),
          ]),
          const SizedBox(height: 14),
          for (var i = 0; i < parts.length; i++) part(i, parts[i]),
        ],
      ]),
      bottomNavigationBar: !signedIn
          ? null
          : Container(
              color: Colors.white,
              padding: const EdgeInsets.all(6),
              child: SafeArea(child: Row(children: [for (final item in navs[role]!.split(',')) navItem(item)])),
            ),
    );
  }
}

