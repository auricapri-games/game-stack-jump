import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:meta/meta.dart';

/// Immutable snapshot of a Stack Jump run.
///
/// The mechanic: a horizontal cursor oscillates left-right. Player taps to
/// "drop" a platform. If the cursor falls inside the target zone (a
/// shrinking band centered on the previous platform), the jump succeeds
/// and the new top is the overlap. Otherwise the run ends.
@immutable
class StackJumpState extends GameState {
  const StackJumpState({
    required super.phase,
    required super.score,
    required super.movesUsed,
    required super.isOver,
    required super.isWon,
    required this.coins,
    required this.platformWidth,
    required this.lastWasCoin,
  });

  /// Coins collected (bonus points each).
  final int coins;

  /// Current target band width as a fraction of the playfield (0..1).
  /// Shrinks with score.
  final double platformWidth;

  /// True when the most recent successful tap also collected a coin.
  /// Used by the UI to flash the score.
  final bool lastWasCoin;

  StackJumpState copyWith({
    int? phase,
    int? score,
    int? movesUsed,
    bool? isOver,
    bool? isWon,
    int? coins,
    double? platformWidth,
    bool? lastWasCoin,
  }) =>
      StackJumpState(
        phase: phase ?? this.phase,
        score: score ?? this.score,
        movesUsed: movesUsed ?? this.movesUsed,
        isOver: isOver ?? this.isOver,
        isWon: isWon ?? this.isWon,
        coins: coins ?? this.coins,
        platformWidth: platformWidth ?? this.platformWidth,
        lastWasCoin: lastWasCoin ?? this.lastWasCoin,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StackJumpState &&
          other.phase == phase &&
          other.score == score &&
          other.movesUsed == movesUsed &&
          other.isOver == isOver &&
          other.isWon == isWon &&
          other.coins == coins &&
          other.platformWidth == platformWidth &&
          other.lastWasCoin == lastWasCoin;

  @override
  int get hashCode => Object.hash(
        phase,
        score,
        movesUsed,
        isOver,
        isWon,
        coins,
        platformWidth,
        lastWasCoin,
      );
}
