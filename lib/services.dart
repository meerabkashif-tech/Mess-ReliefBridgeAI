import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// Android emulator uses 10.0.2.2. For a real phone pass --dart-define=API=http://YOUR-PC-IP:5000
const _env = String.fromEnvironment('API');
final api = _env.isNotEmpty ? _env : (kIsWeb ? 'http://localhost:5000' : 'http://10.0.2.2:5000');
const sosNumber = ''; // put your SMS gateway number here

Future<http.Response> _post(String path, Object body) => http
    .post(Uri.parse('$api/$path'), headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
    .timeout(const Duration(seconds: 8));

Future<String> save(String type, Map<String, String> data) async {
  final prefs = await SharedPreferences.getInstance();
  final queue = prefs.getStringList('queue') ?? [];
  final id = '$type-${DateTime.now().microsecondsSinceEpoch}';
  queue.add(jsonEncode({'id': id, 'type': type, 'data': data}));
  await prefs.setStringList('queue', queue);
  final left = await sync();
  return left == 0 ? 'Saved and sent to server' : 'Saved on phone, NOT sent yet ($left waiting)';
}

Future<int>? _running;
Future<int> sync() => _running ??= _sync().whenComplete(() => _running = null);

Future<int> _sync() async {
  final prefs = await SharedPreferences.getInstance();
  for (final item in prefs.getStringList('queue') ?? <String>[]) {
    try {
      final res = await _post('records', jsonDecode(item));
      if (res.statusCode != 200) break;
    } catch (_) {
      break;
    }
    final now = prefs.getStringList('queue') ?? [];
    now.remove(item);
    await prefs.setStringList('queue', now);
  }
  return (prefs.getStringList('queue') ?? []).length;
}

Future<String> ask(String question) async {
  try {
    final res = await _post('chat', {'q': question});
    return jsonDecode(res.body)['answer'];
  } catch (_) {
    return 'Cannot reach the server. In an emergency use SOS.';
  }
}

Future<String?> location() async {
  try {
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    final pos = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 10));
    return '${pos.latitude}, ${pos.longitude}';
  } catch (_) {
    return null;
  }
}

Future<String?> takePhoto() async =>
    (await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 60))?.path;

Future<bool> sms(String text) =>
    launchUrl(Uri.parse('sms:$sosNumber?body=${Uri.encodeComponent(text)}'));
