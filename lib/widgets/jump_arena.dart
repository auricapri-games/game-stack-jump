import 'package:flutter/material.dart';

import '../core/game_state.dart';
import '../ds/app_colors.dart';

/// The visible playfield. Renders the static stack of past platforms,
/// the cursor sliding above, the active platform with its target band,
/// the character mascot, and an optional coin pickup.
///
/// All values flow in via props — the widget itself is stateless from a
/// game-rules perspective; an external [AnimationController] drives
/// [cursorPosition] each frame.
class JumpArena extends StatelessWidget {
  const JumpArena({
    required this.state,
    required this.cursorPosition,
    required this.coinPresent,
    super.key,
  });

  final StackJumpState state;

  /// Cursor position normalized to [0, 1] (left → right).
  final double cursorPosition;

  final bool coinPresent;

  static const double _platformHeight = 22;
  static const int _stackVisibleCount = 6;
  static const double _characterSize = 60;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        // Active platform vertical center sits at ~28% from top.
        final activeY = h * 0.32;
        final cursorY = activeY - 80;
        final bandWidth = state.platformWidth * w;
        return Stack(
          children: [
            // Past stack — short visual cue showing tower below
            _PastStack(
              width: w,
              top: activeY + _platformHeight + 6,
              count: _stackVisibleCount,
            ),
            // Active platform centered
            Positioned(
              left: (w - bandWidth) / 2,
              top: activeY,
              width: bandWidth,
              height: _platformHeight,
              child: _ActivePlatform(coinPresent: coinPresent),
            ),
            // Coin pickup floats above the active platform
            if (coinPresent)
              Positioned(
                left: w / 2 - 12,
                top: activeY - 38,
                child: const _CoinPickup(),
              ),
            // Cursor sweeping above
            Positioned(
              left: cursorPosition * w - 14,
              top: cursorY,
              child: const _Cursor(),
            ),
            // Character mascot perched on the active platform
            Positioned(
              left: w / 2 - _characterSize / 2,
              top: activeY - _characterSize + 4,
              child: SizedBox.square(
                dimension: _characterSize,
                child: Image.asset(
                  'assets/sprites/character.png',
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
            // Game-over veil
            if (state.isOver)
              Container(
                color: AppColors.background.withOpacity(0.55),
              ),
          ],
        );
      },
    );
  }
}

class _PastStack extends StatelessWidget {
  const _PastStack({
    required this.width,
    required this.top,
    required this.count,
  });

  final double width;
  final double top;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      top: top,
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (i) {
          final shrink = 1 - i * 0.06;
          final pw = width * 0.7 * shrink;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Center(
              child: Opacity(
                opacity: (1 - i * 0.13).clamp(0.15, 1.0),
                child: SizedBox(
                  width: pw,
                  height: 14,
                  child: Image.asset(
                    'assets/sprites/block.png',
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ActivePlatform extends StatelessWidget {
  const _ActivePlatform({required this.coinPresent});

  final bool coinPresent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.secondary,
            AppColors.primary,
          ],
        ),
        borderRadius: BorderRadius.circular(11),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(coinPresent ? 0.8 : 0.55),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(0.4),
            borderRadius: BorderRadius.circular(6),
          ),
          height: 4,
        ),
      ),
    );
  }
}

class _CoinPickup extends StatelessWidget {
  const _CoinPickup();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -2, end: 2),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
      builder: (context, dy, child) =>
          Transform.translate(offset: Offset(0, dy), child: child),
      child: SizedBox.square(
        dimension: 24,
        child: Image.asset('assets/sprites/coin.png'),
      ),
    );
  }
}

class _Cursor extends StatelessWidget {
  const _Cursor();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          colors: [AppColors.accent, AppColors.secondary],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.7),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.text,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
