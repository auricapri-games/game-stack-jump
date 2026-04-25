import 'package:flutter_test/flutter_test.dart';
import 'package:game_stack_jump/core/game_state.dart';

void main() {
  const a = StackJumpState(
    phase: 1,
    score: 0,
    movesUsed: 0,
    isOver: false,
    isWon: false,
    coins: 0,
    platformWidth: 0.34,
    lastWasCoin: false,
  );

  test('copyWith returns a new instance with overrides', () {
    final b = a.copyWith(score: 5, lastWasCoin: true);
    expect(b.score, 5);
    expect(b.lastWasCoin, isTrue);
    expect(b.phase, a.phase);
  });

  test('equality and hash work field-by-field', () {
    expect(a, equals(a.copyWith()));
    expect(a.hashCode, equals(a.copyWith().hashCode));
    expect(a == a.copyWith(score: 1), isFalse);
  });

  test('isLost is true only when over and not won', () {
    expect(a.copyWith(isOver: true).isLost, isTrue);
    expect(a.copyWith(isOver: true, isWon: true).isLost, isFalse);
    expect(a.isLost, isFalse);
  });
}
