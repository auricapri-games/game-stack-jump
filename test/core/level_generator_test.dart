import 'package:flutter_test/flutter_test.dart';
import 'package:game_stack_jump/config/level_params.dart';
import 'package:game_stack_jump/core/level_generator.dart';

void main() {
  const generator = StackJumpGenerator();

  test('generate produces a fresh phase-1 state', () {
    final s = generator.generate(StackJumpParams.fromPhase(1));
    expect(s.phase, 1);
    expect(s.score, 0);
    expect(s.movesUsed, 0);
    expect(s.coins, 0);
    expect(s.isOver, isFalse);
    expect(s.isWon, isFalse);
    expect(s.platformWidth, closeTo(0.34, 0.001));
  });

  test('validateSolvable is true for any positive band', () {
    final s = generator.generate(StackJumpParams.fromPhase(20));
    expect(generator.validateSolvable(s), isTrue);
  });

  test('phase-50 still produces a solvable state with floor band', () {
    final s = generator.generate(StackJumpParams.fromPhase(50));
    expect(s.platformWidth, 0.10);
    expect(generator.validateSolvable(s), isTrue);
  });
}
