import 'package:flutter_test/flutter_test.dart';

import 'package:keukie_app/main.dart';
import 'package:keukie_app/screens/login_screen.dart';

void main() {
  testWidgets('aplikasi dibuka pada layar login', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
