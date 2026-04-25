import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/cosmic_card.dart';
import 'gameplay_screen.dart';
import 'home_screen.dart';

/// Milestone celebration shown when the player reaches a new phase
/// threshold (e.g. phase 5, 10, 20). Stack Jump itself is endless, so
/// this is a soft pause + share screen rather than a hard win-state.
class LevelCompleteScreen extends StatelessWidget {
  const LevelCompleteScreen({
    required this.phase,
    required this.score,
    super.key,
  });

  final int phase;
  final int score;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CosmicBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: CosmicCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      color: AppColors.secondary,
                      size: 80,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'FASE $phase',
                      style: tt.headlineMedium?.copyWith(
                        color: AppColors.text,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pontos: $score',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'CONTINUAR',
                      icon: Icons.rocket_launch,
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const GameplayScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                          builder: (_) => const HomeScreen(),
                        ),
                        (route) => false,
                      ),
                      child: const Text(
                        'Voltar',
                        style: TextStyle(color: AppColors.accent),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
