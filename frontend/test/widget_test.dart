import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/main.dart';

void main() {
  testWidgets('FUNDORA home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const FundoraApp());

    expect(find.text('FUNDORA'), findsWidgets);
    expect(
      find.text('Flutter frontend ready with C++20 + SQLite3 backend.'),
      findsOneWidget,
    );
    expect(find.text('Default API: http://127.0.0.1:8080'), findsOneWidget);
  });
}
