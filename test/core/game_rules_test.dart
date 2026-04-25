import 'package:flutter_test/flutter_test.dart';
import 'package:game_stack_jump/config/level_params.dart';
import 'package:game_stack_jump/core/game_rules.dart';
import 'package:game_stack_jump/core/game_state.dart';
import 'package:game_stack_jump/core/level_generator.dart';

void main() {
  const rules = StackJumpRules();
  const generator = StackJumpGenerator();

  StackJumpState fresh({int phase = 1}) =>
      generator.generate(StackJumpParams.fromPhase(phase));

  group('StackJumpRules.applyMove', () {
    test('center hit increments score and movesUsed', () {
      final s0 = fresh();
      final s1 = rules.applyMove(
        s0,
        const DropMove(cursorX: 0.5, coinPresent: false),
      );
      expect(s1.score, 1);
      expect(s1.movesUsed, 1);
      expect(s1.isOver, isFalse);
    });

    test('coin pickup adds 5 bonus points and increments coin count', () {
      final s1 = rules.applyMove(
        fresh(),
        const DropMove(cursorX: 0.5, coinPresent: true),
      );
      expect(s1.score, 6);
      expect(s1.coins, 1);
      expect(s1.lastWasCoin, isTrue);
    });

    test('miss outside band ends the run', () {
      final s1 = rules.applyMove(
        fresh(),
        const DropMove(cursorX: 0.0, coinPresent: false),
      );
      expect(s1.isOver, isTrue);
      expect(s1.isLost, isTrue);
      expect(s1.score, 0);
    });

    test('applyMove on a finished state is a no-op', () {
      final dead = fresh().copyWith(isOver: true);
      final s1 = rules.applyMove(
        dead,
        const DropMove(cursorX: 0.5, coinPresent: false),
      );
      expect(s1, dead);
    });

    test('5 consecutive hits advance to phase 2 and shrink the band', () {
      var s = fresh();
      for (var i = 0; i < 5; i++) {
        s = rules.applyMove(
          s,
          const DropMove(cursorX: 0.5, coinPresent: false),
        );
      }
      expect(s.score, 5);
      expect(s.phase, 2);
      expect(s.platformWidth < 0.34, isTrue);
    });

    test('isLegal returns false only when game is over', () {
      final live = fresh();
      final dead = live.copyWith(isOver: true);
      expect(
        rules.isLegal(
          live,
          const DropMove(cursorX: 0.5, coinPresent: false),
        ),
        isTrue,
      );
      expect(
        rules.isLegal(
          dead,
          const DropMove(cursorX: 0.5, coinPresent: false),
        ),
        isFalse,
      );
    });
  });

  group('boundary cases', () {
    test('just inside the band counts as a hit', () {
      final s0 = fresh();
      final inside = 0.5 + s0.platformWidth / 2 - 0.005;
      final s1 = rules.applyMove(
        s0,
        DropMove(cursorX: inside, coinPresent: false),
      );
      expect(s1.isOver, isFalse);
      expect(s1.score, 1);
    });

    test('just past band edge is a miss', () {
      final s0 = fresh();
      final past = 0.5 + s0.platformWidth / 2 + 0.005;
      final s1 = rules.applyMove(
        s0,
        DropMove(cursorX: past, coinPresent: false),
      );
      expect(s1.isOver, isTrue);
    });
  });
}
