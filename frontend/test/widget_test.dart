import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/main.dart';
import 'package:fundora/widgets/iphone_preview_frame.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('FUNDORA mobile layout renders cleanly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(enableWebPreview: false));

    expect(find.text('FUNDORA'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Clean Water Initiative'), findsOneWidget);
  });

  testWidgets('FUNDORA tablet layout renders NavigationRail', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(820, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(enableWebPreview: false));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Tablet View'), findsOneWidget);
  });

  testWidgets('FUNDORA desktop layout renders extended rail', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FundoraApp(enableWebPreview: false));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Desktop View'), findsOneWidget);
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
