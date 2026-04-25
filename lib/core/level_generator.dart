import 'package:auricapri_engine/auricapri_engine.dart';

import '../config/level_params.dart';
import 'game_state.dart';

/// Generates the starting state for a phase.
///
/// Stack Jump is endless: every run starts at phase=1, score=0, and
/// progresses via [StackJumpRules.applyMove]. Solvability is trivial —
/// at the widest band (phase 1) the target zone is always non-zero, and
/// the cursor sweep guarantees the player can hit center given any
/// reaction time.
class StackJumpGenerator
    extends LevelGenerator<StackJumpParams, StackJumpState> {
  const StackJumpGenerator();

  @override
  StackJumpState generate(StackJumpParams params) => StackJumpState(
        phase: params.phase,
        score: 0,
        movesUsed: 0,
        isOver: false,
        isWon: false,
        coins: 0,
        platformWidth: params.platformWidth,
        lastWasCoin: false,
      );

  @override
  bool validateSolvable(StackJumpState state) => state.platformWidth > 0;
}
