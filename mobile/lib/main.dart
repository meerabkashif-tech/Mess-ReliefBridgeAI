import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Android release builds connect to the AWS backend.
final String baseUrl = kIsWeb ? 'http://127.0.0.1:8000' : 'http://3.25.74.255';

class Api {
  static String? token;

  static Future<Map<String, dynamic>> post(
      String path, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return {
      'status': response.statusCode,
      'data': jsonDecode(utf8.decode(response.bodyBytes)),
    };
  }

  static Future<Map<String, dynamic>> get(String path) async {
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return {
      'status': response.statusCode,
      'data': jsonDecode(utf8.decode(response.bodyBytes)),
    };
  }
}

String errorText(dynamic data, String fallback) {
  if (data is Map) {
    final value = data['error'] ?? data['detail'];
    if (value != null) return value.toString();
  }
  return fallback;
}

void main() => runApp(const ReliefBridgeApp());

class ReliefBridgeApp extends StatelessWidget {
  const ReliefBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReliefBridge AI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const LoginScreen(),
    );
  }
}

// ---------------------------------------------------------------- Login

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobile = TextEditingController();
  final _otp = TextEditingController();
  bool _otpSent = false;
  bool _busy = false;
  String? _message;

  Future<void> _sendOtp() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final r = await Api.post(
          '/api/auth/request-otp/', {'mobile': _mobile.text.trim()});
      if (!mounted) return;
      if (r['status'] == 200) {
        setState(() {
          _otpSent = true;
          _message = 'OTP sent. For now it is printed in the server window.';
        });
      } else {
        setState(() => _message = errorText(r['data'], 'Could not send OTP'));
      }
    } catch (e) {
      if (mounted) setState(() => _message = 'Cannot reach the server.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _login() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final r = await Api.post('/api/auth/verify-otp/',
          {'mobile': _mobile.text.trim(), 'otp': _otp.text.trim()});
      if (!mounted) return;
      if (r['status'] == 200) {
        final data = r['data'];
        Api.token = data['access'] as String;
        final role = data['role']?.toString() ?? '';

        const supportedRoles = {
          'FIELD', 'VOLUNTEER', 'VICTIM', 'AUTHORITY',
          'NGO', 'DONOR', 'ADMIN',
        };

        if (!supportedRoles.contains(role)) {
          Api.token = null;
          setState(() => _message = 'Unsupported account role.');
          return;
        }

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => RoleDashboardScreen(role: role),
          ),
        );
        return;
      } else {
        setState(() => _message = errorText(r['data'], 'Login failed'));
      }
    } catch (e) {
      if (mounted) setState(() => _message = 'Cannot reach the server.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ReliefBridge AI - Login')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: ListView(
            padding: const EdgeInsets.all(16),
            shrinkWrap: true,
            children: [
              TextField(
                controller: _mobile,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile number (11 digits)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _sendOtp,
                child: const Text('Send OTP'),
              ),
              if (_otpSent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _otp,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'OTP',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : _login,
                  child: const Text('Login'),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NGORegistrationScreen(),
                          ),
                        );
                      },
                child: const Text('Register as NGO'),
              ),              if (_message != null) ...[
                const SizedBox(height: 12),
                Text(_message!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}


// ---------------------------------------------------------------- Admin NGO Approvals

class AdminNGOApprovalsScreen extends StatefulWidget {
  const AdminNGOApprovalsScreen({super.key});

  @override
  State<AdminNGOApprovalsScreen> createState() => _AdminNGOApprovalsScreenState();
}

class _AdminNGOApprovalsScreenState extends State<AdminNGOApprovalsScreen> {
  List<dynamic> _ngos = [];
  bool _loading = true;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadNGOs();
  }

  Future<void> _loadNGOs() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final r = await Api.get('/api/auth/ngo/pending/');
      if (!mounted) return;
      if (r['status'] == 200 && r['data'] is List) {
        setState(() => _ngos = r['data'] as List<dynamic>);
      } else {
        setState(() => _message = errorText(r['data'], 'Could not load pending NGOs.'));
      }
    } catch (_) {
      if (mounted) setState(() => _message = 'Cannot reach the server.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _approve(dynamic ngo) async {
    try {
      final r = await Api.post('/api/auth/ngo/${ngo['id']}/approve/', {});
      if (!mounted) return;
      if (r['status'] == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${ngo['name']} approved successfully.')),
        );
        await _loadNGOs();
      } else {
        setState(() => _message = errorText(r['data'], 'Approval failed.'));
      }
    } catch (_) {
      if (mounted) setState(() => _message = 'Cannot reach the server.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NGO Approvals'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadNGOs,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _message != null
              ? Center(child: Text(_message!))
              : _ngos.isEmpty
                  ? const Center(child: Text('No pending NGO registrations.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _ngos.length,
                      itemBuilder: (context, index) {
                        final ngo = _ngos[index] as Map<String, dynamic>;
                        return Card(
                          child: ListTile(
                            title: Text(ngo['name']?.toString() ?? 'Unnamed NGO'),
                            subtitle: Text(
                              'Mobile: ${ngo['manager__mobile'] ?? 'Not available'}\nStatus: PENDING',
                            ),
                            isThreeLine: true,
                            trailing: FilledButton(
                              onPressed: () => _approve(ngo),
                              child: const Text('Approve'),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
// ---------------------------------------------------------------- NGO Registration

class NGORegistrationScreen extends StatefulWidget {
  const NGORegistrationScreen({super.key});

  @override
  State<NGORegistrationScreen> createState() => _NGORegistrationScreenState();
}

class _NGORegistrationScreenState extends State<NGORegistrationScreen> {
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  bool _busy = false;
  String? _message;

  Future<void> _register() async {
    final name = _name.text.trim();
    final mobile = _mobile.text.trim();

    if (name.isEmpty || !RegExp(r'^\d{11}$').hasMatch(mobile)) {
      setState(() => _message = 'Name aur 11-digit mobile number enter karein.');
      return;
    }

    setState(() {
      _busy = true;
      _message = null;
    });

    try {
      final r = await Api.post('/api/auth/ngo/register/', {
        'name': name,
        'mobile': mobile,
      });

      if (!mounted) return;

      if (r['status'] == 201) {
        setState(() {
          _message = 'Registration submitted successfully. Status: PENDING. Please login after admin approval.';
        });
      } else {
        setState(() => _message =
            errorText(r['data'], 'NGO registration failed.'));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'Cannot reach the server.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NGO Registration')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'NGO Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _mobile,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            decoration: const InputDecoration(
              labelText: 'Manager Mobile Number',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _busy ? null : _register,
            child: Text(_busy ? 'Submitting...' : 'Register NGO'),
          ),
          if (_message != null) ...[
            const SizedBox(height: 16),
            Text(_message!),
          ],
        ],
      ),
    );
  }
}
// ---------------------------------------------------------------- Household form

class RoleDashboardScreen extends StatelessWidget {
  final String role;

  const RoleDashboardScreen({super.key, required this.role});

  static const navy = Color(0xFF0B2E4F);
  static const teal = Color(0xFF0FA3A3);
  static const bg = Color(0xFFF1F6FB);

  String get roleName {
    const names = {
      'FIELD': 'Field Officer',
      'VOLUNTEER': 'Volunteer',
      'VICTIM': 'Flood-Affected Family',
      'AUTHORITY': 'Authority',
      'NGO': 'NGO',
      'DONOR': 'Donor',
      'ADMIN': 'Administrator',
    };
    return names[role] ?? 'User';
  }

  List<Map<String, String>> get modules {
    const all = {
      'FIELD': [
        {'title': 'Household Registration', 'status': 'Available'},
        {'title': 'Damage Assessment', 'status': 'Coming Soon'},
        {'title': 'Aid Verification', 'status': 'Coming Soon'},
        {'title': 'Delivery Recording', 'status': 'Coming Soon'},
      ],
      'VOLUNTEER': [
        {'title': 'My Tasks', 'status': 'Coming Soon'},
        {'title': 'SOS Requests', 'status': 'Coming Soon'},
        {'title': 'Volunteer Profile', 'status': 'Coming Soon'},
      ],
      'VICTIM': [
        {'title': 'Send SOS Request', 'status': 'Coming Soon'},
        {'title': 'Track Request', 'status': 'Coming Soon'},
        {'title': 'Relief Information', 'status': 'Coming Soon'},
      ],
      'AUTHORITY': [
        {'title': 'Flood Event Management', 'status': 'Coming Soon'},
        {'title': 'Area Monitoring', 'status': 'Coming Soon'},
      ],
      'NGO': [
        {'title': 'NGO Dashboard', 'status': 'Coming Soon'},
        {'title': 'Relief Activities', 'status': 'Coming Soon'},
      ],
      'DONOR': [
        {'title': 'Make a Donation', 'status': 'Coming Soon'},
        {'title': 'My Donations', 'status': 'Coming Soon'},
      ],
      'ADMIN': [
        {'title': 'NGO Approvals', 'status': 'Available'},
        {'title': 'User Management', 'status': 'Coming Soon'},
      ],
    };
    return all[role] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'ReliefBridge AI',
          style: TextStyle(color: navy, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: navy),
            onPressed: () {
              Api.token = null;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [teal, navy],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.water_drop, color: Colors.white, size: 34),
                const SizedBox(height: 18),
                const Text(
                  'Welcome to ReliefBridge AI',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 5),
                Text(
                  roleName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Smart relief. Fair distribution.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Your Modules',
            style: TextStyle(
              color: navy,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          for (final module in modules)
            Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFDDF4F2),
                  child: Icon(Icons.dashboard_outlined, color: teal),
                ),
                title: Text(
                  module['title']!,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(module['status']!),
                trailing: module['status'] == 'Available'
                    ? const Icon(Icons.arrow_forward_ios, color: teal)
                    : const Icon(Icons.lock_outline, color: Colors.grey),
                onTap: () {
                  if (role == 'FIELD' && module['title'] == 'Household Registration') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const HouseholdFormScreen()));
                  } else if (role == 'ADMIN' && module['title'] == 'NGO Approvals') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminNGOApprovalsScreen()));
                  }
                },
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'Only modules marked Available are connected to the backend. '
            'Other features will be enabled after API integration.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
class MemberInput {
  final name = TextEditingController();
  final age = TextEditingController();
  bool elderly = false;
  bool disabled = false;
  bool pregnant = false;
}

class HouseholdFormScreen extends StatefulWidget {
  const HouseholdFormScreen({super.key});

  @override
  State<HouseholdFormScreen> createState() => _HouseholdFormScreenState();
}

class _HouseholdFormScreenState extends State<HouseholdFormScreen> {
  final _union = TextEditingController(text: '1');
  final _head = TextEditingController();
  final _cnic = TextEditingController();
  final _contact = TextEditingController();
  final _income = TextEditingController(text: '0');
  final List<MemberInput> _members = [];
  String _consentText = '';
  bool _consent = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadConsentText();
  }

  Future<void> _loadConsentText() async {
    try {
      final r = await Api.get('/api/households/consent-text/');
      if (mounted && r['status'] == 200) {
        setState(() => _consentText = r['data']['text'] as String);
      }
    } catch (e) {
      // The consent switch stays disabled until the text is loaded.
    }
  }

  void _show(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _reset() {
    setState(() {
      _head.clear();
      _cnic.clear();
      _contact.clear();
      _income.text = '0';
      _members.clear();
      _consent = false;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final Map<String, dynamic> body = {
        'union_council': int.tryParse(_union.text.trim()) ?? 0,
        'head_name': _head.text.trim(),
        'cnic': _cnic.text.trim(),
        'contact': _contact.text.trim(),
        'monthly_income': int.tryParse(_income.text.trim()) ?? 0,
        'consent_given': _consent,
        'members': [
          for (final m in _members)
            {
              'name': m.name.text.trim(),
              'age': int.tryParse(m.age.text.trim()) ?? 0,
              'is_elderly': m.elderly,
              'is_disabled': m.disabled,
              'is_pregnant': m.pregnant,
            }
        ],
      };
      final r = await Api.post('/api/households/register/', body);
      if (!mounted) return;
            if (r['status'] == 201) {
        _show('Household registered (ID ${r['data']['household_id']})');
        _reset();
      } else if (r['status'] == 401) {
        Api.token = null;
        _show('Session expired. Please log in again.');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        _show(errorText(r['data'], 'Could not save the household'));
      }
    } catch (e) {
      if (mounted) _show('Cannot reach the server.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(String label, TextEditingController controller,
      {TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _memberCard(int index, MemberInput m) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Text('Member ${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => setState(() => _members.removeAt(index)),
                ),
              ],
            ),
            _field('Name', m.name),
            _field('Age', m.age, type: TextInputType.number),
            CheckboxListTile(
              title: const Text('Elderly'),
              value: m.elderly,
              onChanged: (v) => setState(() => m.elderly = v ?? false),
            ),
            CheckboxListTile(
              title: const Text('Disabled'),
              value: m.disabled,
              onChanged: (v) => setState(() => m.disabled = v ?? false),
            ),
            CheckboxListTile(
              title: const Text('Pregnant'),
              value: m.pregnant,
              onChanged: (v) => setState(() => m.pregnant = v ?? false),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Household')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Consent (read this to the household in Urdu)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      _consentText.isEmpty ? 'Loading...' : _consentText,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('The household gives consent'),
                    value: _consent,
                    onChanged: _consentText.isEmpty
                        ? null
                        : (v) => setState(() => _consent = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _field('Union council ID', _union, type: TextInputType.number),
          _field('Head of household name', _head),
          _field('CNIC (13 digits)', _cnic, type: TextInputType.number),
          _field('Contact number', _contact, type: TextInputType.phone),
          _field('Monthly income', _income, type: TextInputType.number),
          const Text('Household members',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          for (var i = 0; i < _members.length; i++) _memberCard(i, _members[i]),
          OutlinedButton.icon(
            onPressed: () => setState(() => _members.add(MemberInput())),
            icon: const Icon(Icons.person_add),
            label: const Text('Add member'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: (_consent && !_saving) ? _save : null,
            child: Text(_saving ? 'Saving...' : 'Save household'),
          ),
        ],
      ),
    );
  }
}
