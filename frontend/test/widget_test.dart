import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/main.dart';
import 'package:fundora/services/api_service.dart';
import 'package:fundora/widgets/fundora_sidebar.dart';
import 'package:fundora/widgets/iphone_preview_frame.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Login screen renders email, +91 phone, password toggle, forgot password, and signs in', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final mockClient = MockClient((request) async {
      if (request.url.path == '/api/auth/login') {
        return http.Response(
          jsonEncode({
            'status': 'authenticated',
            'token': 'test-token',
            'user': {
              'id': 1,
              'full_name': 'Akshaya',
              'email': 'akshaya@fundora.local',
              'phone': '+919876543210',
            },
          }),
          200,
        );
      }
      if (request.url.path == '/api/auth/forgot-password') {
        return http.Response(
          jsonEncode({
            'status': 'reset_sent',
            'message': 'Password reset instructions sent.',
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    final api = ApiService(client: mockClient);
    await tester.pumpWidget(
      FundoraApp(enableWebPreview: false, apiService: api),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    // Toggle show/hide password
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Open Forgot Password dialog
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Send Reset Link'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Fill demo account & sign in
    await tester.tap(find.text('Use demo account'));
    await tester.pump();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(FundoraSidebar), findsOneWidget);
    expect(find.text('Clean Water Initiative'), findsOneWidget);
  });

  testWidgets('FUNDORA mobile layout renders bottom bar and drawer', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const FundoraApp(enableWebPreview: false, startAuthenticated: true),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Clean Water Initiative'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.byType(FundoraSidebar), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
  });

  testWidgets('FUNDORA tablet layout renders collapsible sidebar', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(820, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const FundoraApp(enableWebPreview: false, startAuthenticated: true),
    );

    expect(find.byType(FundoraSidebar), findsOneWidget);
    expect(find.text('Tablet View'), findsOneWidget);
  });

  testWidgets('FUNDORA desktop sidebar lists all 11 items and navigates', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const FundoraApp(enableWebPreview: false, startAuthenticated: true),
    );

    for (final label in [
      'Dashboard',
      'Community',
      'Funds',
      'Contributions',
      'Expenses',
      'Analytics',
      'Reports',
      'Notifications',
      'Settings',
      'Profile',
      'Logout',
    ]) {
      expect(find.text(label), findsWidgets);
    }

    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(find.text('Filtration Units Batch #1'), findsOneWidget);

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Log out of FUNDORA?'), findsOneWidget);
  });

  testWidgets('Web preview mode renders realistic iPhone frame and toggles', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const FundoraApp(enableWebPreview: true, startAuthenticated: true),
    );

    expect(find.byType(IphonePreviewFrame), findsOneWidget);
    expect(find.text('9:41'), findsOneWidget);

    await tester.tap(find.text('Responsive'));
    await tester.pumpAndSettle();

    expect(find.byType(IphonePreviewFrame), findsNothing);
    expect(find.text('Desktop View'), findsOneWidget);
  });
}
