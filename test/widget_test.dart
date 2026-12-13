import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:game/main.dart';

void main() {
  testWidgets('welcome screen starts with easy difficulty', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('ORBIT SHIFT'), findsOneWidget);
    expect(find.text('Ready to launch?'), findsOneWidget);
    expect(find.text('Zohal ❤️😍 Ramin'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Very Hard'), findsOneWidget);
    expect(find.textContaining('LiveKit'), findsNothing);
  });

  testWidgets('difficulty starts a board with the selected card count', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.ensureVisible(find.byKey(const ValueKey('start-game')));
    await tester.tap(find.byKey(const ValueKey('start-game')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card-11')), findsOneWidget);
    expect(find.byKey(const ValueKey('card-12')), findsNothing);

    await tester.ensureVisible(find.byKey(const ValueKey('change-difficulty')));
    await tester.tap(find.byKey(const ValueKey('change-difficulty')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('difficulty-medium')));
    await tester.tap(find.byKey(const ValueKey('difficulty-medium')));
    await tester.ensureVisible(find.byKey(const ValueKey('start-game')));
    await tester.tap(find.byKey(const ValueKey('start-game')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card-23')), findsOneWidget);
    expect(find.byKey(const ValueKey('card-24')), findsNothing);

    await tester.ensureVisible(find.byKey(const ValueKey('change-difficulty')));
    await tester.tap(find.byKey(const ValueKey('change-difficulty')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('difficulty-hard')));
    await tester.tap(find.byKey(const ValueKey('difficulty-hard')));
    await tester.ensureVisible(find.byKey(const ValueKey('start-game')));
    await tester.tap(find.byKey(const ValueKey('start-game')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card-35')), findsOneWidget);
    expect(find.byKey(const ValueKey('card-36')), findsNothing);

    await tester.ensureVisible(find.byKey(const ValueKey('change-difficulty')));
    await tester.tap(find.byKey(const ValueKey('change-difficulty')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('difficulty-veryHard')),
    );
    await tester.tap(find.byKey(const ValueKey('difficulty-veryHard')));
    await tester.ensureVisible(find.byKey(const ValueKey('start-game')));
    await tester.tap(find.byKey(const ValueKey('start-game')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card-47')), findsOneWidget);
    expect(find.byKey(const ValueKey('card-48')), findsNothing);
  });
}
