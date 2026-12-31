import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluent_steps/app.dart';

void main() {
  testWidgets('FluentSteps app shell renders navigation', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FluentStepsApp()));
    await tester.pumpAndSettle();
    expect(find.text('FluentSteps'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });

  testWidgets('Tapping Practice tab opens lesson screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FluentStepsApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('KEY PHRASE'), findsOneWidget);
    expect(find.text('Quick Check'), findsOneWidget);
  });
}
