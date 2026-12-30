import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/main.dart';
import 'package:fundora/widgets/fundora_sidebar.dart';
import 'package:fundora/widgets/iphone_preview_frame.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('FUNDORA mobile layout renders bottom bar and drawer', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(enableWebPreview: false));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Clean Water Initiative'), findsOneWidget);

    // Open mobile drawer and verify sidebar items are present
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

    await tester.pumpWidget(const FundoraApp(enableWebPreview: false));

    expect(find.byType(FundoraSidebar), findsOneWidget);
    expect(find.text('Tablet View'), findsOneWidget);
  });

  testWidgets('FUNDORA desktop sidebar lists all 11 items and navigates', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(enableWebPreview: false));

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

    // Navigate to Expenses
    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(find.text('Filtration Units Batch #1'), findsOneWidget);

    // Open Logout confirmation dialog
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Log out of FUNDORA?'), findsOneWidget);
  });

  testWidgets('Web preview mode renders realistic iPhone frame and toggles', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(enableWebPreview: true));

    expect(find.byType(IphonePreviewFrame), findsOneWidget);
    expect(find.text('9:41'), findsOneWidget);

    await tester.tap(find.text('Responsive'));
    await tester.pumpAndSettle();

    expect(find.byType(IphonePreviewFrame), findsNothing);
    expect(find.text('Desktop View'), findsOneWidget);
  });
}
