import 'package:auricapri_engine/auricapri_engine.dart';

/// Phase-driven difficulty parameters for Stack Jump.
///
/// Endless mode: the phase number rises with the player's score. Each
/// phase sets the cursor speed and the target band width — the band
/// shrinks (harder hits) and the cursor sweeps faster as the player
/// climbs.
class StackJumpParams extends LevelParams {
  const StackJumpParams({
    required super.phase,
    required super.seed,
    required this.platformWidth,
    required this.cursorPeriodMs,
    required this.coinChance,
  });

  /// Width of the hit band as a fraction of the playfield (0..1).
  /// Phase 1 = 0.34, decays toward a floor of 0.10.
  final double platformWidth;

  /// Full sweep time of the cursor (left → right → left), in ms.
  /// Phase 1 = 1800ms, accelerates toward a floor of 600ms.
  final int cursorPeriodMs;

  /// Probability that the next platform spawns with a coin (0..1).
  final double coinChance;

  factory StackJumpParams.fromPhase(int phase) {
    final p = phase < 1 ? 1 : phase;
    final width = (0.34 - (p - 1) * 0.018).clamp(0.10, 0.34);
    final period = (1800 - (p - 1) * 90).clamp(600, 1800);
    final coin = (0.18 + (p - 1) * 0.01).clamp(0.10, 0.45);
    return StackJumpParams(
      phase: p,
      seed: p,
      platformWidth: width.toDouble(),
      cursorPeriodMs: period.toInt(),
      coinChance: coin.toDouble(),
    );
  }

  /// Map a running score to its phase. Every 5 successful jumps = +1 phase.
  static int phaseFor(int score) => 1 + (score ~/ 5);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StackJumpParams &&
          other.phase == phase &&
          other.seed == seed &&
          other.platformWidth == platformWidth &&
          other.cursorPeriodMs == cursorPeriodMs &&
          other.coinChance == coinChance;

  @override
  int get hashCode => Object.hash(
        phase,
        seed,
        platformWidth,
        cursorPeriodMs,
        coinChance,
      );
}
