import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_stack_jump/state/game_controller.dart';

void main() {
  test('drop on center increases score', () {
    final c = GameController(random: Random(0));
    c.drop(0.5);
    expect(c.state.score >= 1, isTrue);
    expect(c.state.movesUsed, 1);
  });

  test('drop far from center ends the run', () {
    final c = GameController(random: Random(0));
    c.drop(0.0);
    expect(c.state.isOver, isTrue);
  });

  test('drop after game over is ignored', () {
    final c = GameController(random: Random(0));
    c.drop(0.0);
    final priorMoves = c.state.movesUsed;
    c.drop(0.5);
    expect(c.state.movesUsed, priorMoves);
  });

  test('reset returns to a fresh phase-1 state', () {
    final c = GameController(random: Random(0));
    c.drop(0.0);
    c.reset();
    expect(c.state.phase, 1);
    expect(c.state.score, 0);
    expect(c.state.isOver, isFalse);
  });
}
