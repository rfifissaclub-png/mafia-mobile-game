import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mafia_secret_society/shared/widgets/glow_card.dart';

void main() {
  testWidgets('GlowCard displays child and responds to tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GlowCard(
            onTap: () => tapped = true,
            child: const Text('Test'),
          ),
        ),
      ),
    );
    expect(find.text('Test'), findsOneWidget);
    await tester.tap(find.text('Test'));
    await tester.pump();
    expect(tapped, true);
  });
}
