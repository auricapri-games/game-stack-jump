import 'dart:math';

import 'package:flutter/foundation.dart';

import '../config/level_params.dart';
import '../core/game_rules.dart';
import '../core/game_state.dart';
import '../core/level_generator.dart';

/// Holds the live [StackJumpState] and exposes mutation methods.
///
/// All gameplay screens listen to [state] via [ValueListenableBuilder].
/// This is the only place rules are invoked from the UI layer — keeping
/// `core/` pure and `screens/` setState-free.
class GameController extends ChangeNotifier {
  GameController({Random? random})
      : _random = random ?? Random(),
        _state = const StackJumpGenerator().generate(
          StackJumpParams.fromPhase(1),
        ) {
    _scheduleCoin();
  }

  static const StackJumpRules _rules = StackJumpRules();
  static const StackJumpGenerator _generator = StackJumpGenerator();

  final Random _random;
  StackJumpState _state;
  bool _coinPresent = false;

  StackJumpState get state => _state;

  /// Whether a coin pickup is currently floating above the next platform.
  bool get coinPresent => _coinPresent;

  /// Tap from the player. [cursorX] is the cursor's normalized [0,1]
  /// position at the moment of the tap.
  void drop(double cursorX) {
    if (_state.isOver) return;
    final move = DropMove(cursorX: cursorX, coinPresent: _coinPresent);
    _state = _rules.applyMove(_state, move);
    _scheduleCoin();
    notifyListeners();
  }

  /// Reset to a fresh phase-1 run.
  void reset() {
    _state = _generator.generate(StackJumpParams.fromPhase(1));
    _scheduleCoin();
    notifyListeners();
  }

  /// Re-roll the coin spawn for the next platform based on current
  /// [StackJumpParams.coinChance].
  void _scheduleCoin() {
    final params = StackJumpParams.fromPhase(_state.phase);
    _coinPresent = _random.nextDouble() < params.coinChance;
  }
}
