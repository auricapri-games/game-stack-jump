import 'package:flutter/material.dart';

import '../config/level_params.dart';
import '../core/game_state.dart';
import '../ds/app_colors.dart';
import '../state/game_controller.dart';
import '../state/score_store.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/jump_arena.dart';
import '../widgets/score_badge.dart';
import 'game_over_screen.dart';

/// The interactive game. A horizontal cursor sweeps left↔right above the
/// active platform; a tap drops it. The hit/miss decision lives in
/// [StackJumpRules.applyMove] — here we only own the cursor animation
/// and route to Game Over when the state ends.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key});

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with SingleTickerProviderStateMixin {
  late final GameController _controller;
  late AnimationController _cursorAnim;
  bool _hasInteracted = false;
  bool _routedToGameOver = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController()..addListener(_onStateChange);
    _cursorAnim = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: StackJumpParams.fromPhase(1).cursorPeriodMs,
      ),
    )..repeat(reverse: true);
  }

  void _onStateChange() {
    final s = _controller.state;
    // Re-tune cursor speed each phase change.
    final desired = Duration(
      milliseconds: StackJumpParams.fromPhase(s.phase).cursorPeriodMs,
    );
    if (_cursorAnim.duration != desired) {
      _cursorAnim
        ..stop()
        ..duration = desired
        ..repeat(reverse: true);
    }
    if (s.isOver && !_routedToGameOver) {
      _routedToGameOver = true;
      _cursorAnim.stop();
      _persistAndExit(s);
    } else if (mounted) {
      setState(() {});
    }
  }

  Future<void> _persistAndExit(StackJumpState s) async {
    final newBest = await ScoreStore.recordRun(
      score: s.score,
      coins: s.coins,
    );
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameOverScreen(
          score: s.score,
          coins: s.coins,
          isNewBest: newBest,
        ),
      ),
    );
  }

  void _onTap() {
    if (_controller.state.isOver) return;
    if (!_hasInteracted) {
      setState(() => _hasInteracted = true);
    }
    _controller.drop(_cursorAnim.value);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChange);
    _controller.dispose();
    _cursorAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: CosmicBackground(
          child: SafeArea(
            child: Column(
              children: [
                _TopBar(state: _controller.state),
                Expanded(
                  child: Stack(
                    children: [
                      AnimatedBuilder(
                        animation: _cursorAnim,
                        builder: (_, __) => JumpArena(
                          state: _controller.state,
                          cursorPosition: _cursorAnim.value,
                          coinPresent: _controller.coinPresent,
                        ),
                      ),
                      if (!_hasInteracted)
                        _Tutorial(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.state});

  final StackJumpState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.text,
            ),
          ),
          ScoreBadge(
            label: 'PONTOS',
            value: '${state.score}',
            icon: Icons.local_fire_department,
            highlight: state.lastWasCoin,
          ),
          ScoreBadge(
            label: 'FASE',
            value: '${state.phase}',
            icon: Icons.layers,
          ),
        ],
      ),
    );
  }
}

class _Tutorial extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedOpacity(
        opacity: 1,
        duration: const Duration(milliseconds: 250),
        child: Container(
          margin: const EdgeInsets.all(32),
          padding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.backgroundAlt.withOpacity(0.85),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.secondary.withOpacity(0.6)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app, color: AppColors.accent),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Toque para soltar a plataforma no centro',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
