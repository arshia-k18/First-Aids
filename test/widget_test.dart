import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/features/auth/login_screen.dart';

void main() {
  testWidgets('LoginScreen renders email, password and login button',
      (WidgetTester tester) async {
    final api = ApiService(
      client: MockClient((req) async => http.Response('{}', 200)),
    );

    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(api: api)),
    );

    expect(find.text('ورود به سیستم / Login'), findsWidgets);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('ورود / Login'), findsOneWidget);
  });
}