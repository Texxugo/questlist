import 'package:flutter_test/flutter_test.dart';

import 'package:pam/main.dart';

void main() {
  testWidgets('QuestList app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const QuestListApp());
    await tester.pumpAndSettle();

    expect(find.text('QuestList'), findsOneWidget);
  });
}
