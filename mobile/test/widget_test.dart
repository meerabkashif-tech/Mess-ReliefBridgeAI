import 'package:flutter_test/flutter_test.dart';
import 'package:reliefbridge_mobile/main.dart';

void main() {
  testWidgets('Login screen shows the Send OTP button', (tester) async {
    await tester.pumpWidget(const ReliefBridgeApp());
    expect(find.text('Send OTP'), findsOneWidget);
  });
}