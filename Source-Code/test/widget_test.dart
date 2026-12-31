import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluent_steps/app.dart';

void main() {
  testWidgets('Splash shows brand tagline and routes to onboarding',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FluentStepsApp()));
    expect(find.text('FluentSteps'), findsOneWidget);
    expect(find.text('Speak at your Own Pace'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Bite-Sized Daily Steps'), findsOneWidget);
  });

  testWidgets('Skip onboarding opens main shell and Practice tab',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FluentStepsApp()));
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('KEY PHRASE'), findsOneWidget);
    expect(find.text('Quick Check'), findsOneWidget);
  });
}
