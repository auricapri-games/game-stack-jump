import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:meta/meta.dart';

import '../config/level_params.dart';
import 'game_state.dart';

/// A single "drop" — the cursor position at the moment the player tapped.
///
/// `cursorX` is in the unit interval [0, 1], where 0.5 is the playfield
/// center (where the previous platform sits). `coinPresent` is true if
/// the platform that was just dropped had a coin pickup on it.
@immutable
class DropMove {
  const DropMove({required this.cursorX, required this.coinPresent});

  final double cursorX;
  final bool coinPresent;
}

/// Pure rules engine for Stack Jump. Stateless — same input always
/// produces the same output. Tested under test/core/.
class StackJumpRules
    extends GameRules<StackJumpParams, StackJumpState, DropMove> {
  const StackJumpRules();

  static const double _coinBonus = 5;
  static const double _baseScore = 1;

  @override
  StackJumpState applyMove(StackJumpState state, DropMove move) {
    if (state.isOver) return state;

    final halfBand = state.platformWidth / 2;
    final hit = (move.cursorX - 0.5).abs() <= halfBand;

    if (!hit) {
      return state.copyWith(
        movesUsed: state.movesUsed + 1,
        isOver: true,
        isWon: false,
        lastWasCoin: false,
      );
    }

    final gainedCoin = move.coinPresent;
    final addedScore = _baseScore + (gainedCoin ? _coinBonus : 0);
    final newScore = state.score + addedScore.toInt();
    final newPhase = StackJumpParams.phaseFor(newScore);
    final newWidth = StackJumpParams.fromPhase(newPhase).platformWidth;

    return state.copyWith(
      score: newScore,
      coins: state.coins + (gainedCoin ? 1 : 0),
      movesUsed: state.movesUsed + 1,
      phase: newPhase,
      platformWidth: newWidth,
      lastWasCoin: gainedCoin,
    );
  }

  @override
  bool isLegal(StackJumpState state, DropMove move) => !state.isOver;
}
