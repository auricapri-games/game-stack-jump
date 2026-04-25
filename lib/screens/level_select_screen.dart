import 'package:flutter/material.dart';

import '../config/level_params.dart';
import '../ds/app_colors.dart';
import '../state/score_store.dart';
import '../widgets/cosmic_background.dart';
import 'gameplay_screen.dart';

/// Stack Jump is endless — there's no "level menu" in the classic sense.
/// This screen previews each phase tier (band width / cursor speed) so
/// the player can see what's coming.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  int _bestScore = 0;

  @override
  void initState() {
    super.initState();
    ScoreStore.bestScore().then((v) {
      if (mounted) setState(() => _bestScore = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final maxPhase = StackJumpParams.phaseFor(_bestScore);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Fases',
          style: TextStyle(color: AppColors.text, letterSpacing: 2),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: CosmicBackground(
        child: SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            itemCount: 12,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final phase = i + 1;
              final params = StackJumpParams.fromPhase(phase);
              final unlocked = phase <= maxPhase + 1;
              return _PhaseRow(
                phase: phase,
                width: params.platformWidth,
                periodMs: params.cursorPeriodMs,
                unlocked: unlocked,
                isCurrent: phase == maxPhase,
                onTap: unlocked
                    ? () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => const GameplayScreen(),
                          ),
                        )
                    : null,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PhaseRow extends StatelessWidget {
  const _PhaseRow({
    required this.phase,
    required this.width,
    required this.periodMs,
    required this.unlocked,
    required this.isCurrent,
    required this.onTap,
  });

  final int phase;
  final double width;
  final int periodMs;
  final bool unlocked;
  final bool isCurrent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.backgroundAlt
              .withOpacity(unlocked ? 0.85 : 0.45),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent
                ? AppColors.secondary
                : AppColors.primary.withOpacity(0.6),
            width: isCurrent ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: unlocked
                      ? const [AppColors.secondary, AppColors.primary]
                      : [
                          AppColors.primary.withOpacity(0.3),
                          AppColors.backgroundAlt,
                        ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$phase',
                style: const TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fase $phase',
                    style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'banda ${(width * 100).toInt()}%  ·  '
                    'sweep ${(periodMs / 1000).toStringAsFixed(1)}s',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              unlocked ? Icons.play_arrow_rounded : Icons.lock_outline,
              color: AppColors.accent,
            ),
          ],
        ),
      ),
    );
  }
}
