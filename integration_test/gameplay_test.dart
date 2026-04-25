import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_stack_jump/screens/gameplay_screen.dart';
import 'package:game_stack_jump/screens/home_screen.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Real gameplay validation. Boots the home screen directly (skipping the
/// timer-driven splash), drives the cursor + tap loop, and verifies that
/// random taps eventually end the run — proving the rule engine actually
/// rejects badly-timed drops (catches the "fake mechanic" regression).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'auricapri_consent_status': ConsentStatus.granted.name,
    });
    await ConsentService.load();
  });

  Widget bootHome() => const MaterialApp(home: HomeScreen());

  testWidgets(
    'home renders title + JOGAR button',
    (tester) async {
      await tester.pumpWidget(bootHome());
      // Let the gentle hover tween settle.
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('STACK JUMP'), findsOneWidget);
      expect(find.text('JOGAR'), findsOneWidget);
      expect(find.text('MELHOR'), findsOneWidget);
    },
  );

  testWidgets(
    'tutorial vanishes after first tap',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: GameplayScreen()));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text('Toque para soltar a plataforma no centro'),
        findsOneWidget,
      );
      await tester.tap(
        find.byType(GestureDetector).first,
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        find.text('Toque para soltar a plataforma no centro'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'random taps eventually end the run (mechanic is real)',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: GameplayScreen()));
      await tester.pump(const Duration(milliseconds: 100));

      // Score badge present pre-game.
      expect(find.text('PONTOS'), findsOneWidget);

      var ended = false;
      for (var i = 0; i < 60 && !ended; i++) {
        await tester.tap(
          find.byType(GestureDetector).first,
          warnIfMissed: false,
        );
        // Vary the inter-tap interval so we don't accidentally tap at the
        // same cursor phase every time.
        await tester.pump(Duration(milliseconds: 73 + (i * 17) % 230));
        ended = find.text('GAME OVER').evaluate().isNotEmpty ||
            find.text('NOVO RECORDE!').evaluate().isNotEmpty;
      }

      expect(
        ended,
        isTrue,
        reason: 'random taps must eventually miss — proves the band check '
            'is real, not a always-pass placeholder',
      );
      expect(find.text('TENTAR DE NOVO'), findsOneWidget);
    },
  );
}
