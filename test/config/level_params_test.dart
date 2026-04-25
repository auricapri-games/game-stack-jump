import 'package:flutter_test/flutter_test.dart';
import 'package:game_stack_jump/config/level_params.dart';

void main() {
  test('phase 1 starts at the widest band and slowest sweep', () {
    final p = StackJumpParams.fromPhase(1);
    expect(p.platformWidth, closeTo(0.34, 0.001));
    expect(p.cursorPeriodMs, 1800);
  });

  test('platformWidth bottoms out at 0.10', () {
    final p = StackJumpParams.fromPhase(100);
    expect(p.platformWidth, 0.10);
  });

  test('cursorPeriodMs bottoms out at 600', () {
    final p = StackJumpParams.fromPhase(100);
    expect(p.cursorPeriodMs, 600);
  });

  test('phaseFor maps score to phase tiers', () {
    expect(StackJumpParams.phaseFor(0), 1);
    expect(StackJumpParams.phaseFor(4), 1);
    expect(StackJumpParams.phaseFor(5), 2);
    expect(StackJumpParams.phaseFor(50), 11);
  });

  test('equality and hashCode work', () {
    final a = StackJumpParams.fromPhase(3);
    final b = StackJumpParams.fromPhase(3);
    expect(a, equals(b));
    expect(a.hashCode, equals(b.hashCode));
    expect(a == StackJumpParams.fromPhase(4), isFalse);
  });

  test('phase < 1 clamps to 1', () {
    final p = StackJumpParams.fromPhase(0);
    expect(p.phase, 1);
  });
}
