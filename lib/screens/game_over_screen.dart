import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/cosmic_card.dart';
import 'gameplay_screen.dart';
import 'home_screen.dart';

/// Shown when the player misses a drop. Offers retry or back-home.
class GameOverScreen extends StatelessWidget {
  const GameOverScreen({
    required this.score,
    required this.coins,
    required this.isNewBest,
    super.key,
  });

  final int score;
  final int coins;
  final bool isNewBest;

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
                    SizedBox.square(
                      dimension: 96,
                      child: Image.asset(
                        'assets/sprites/character.png',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isNewBest ? 'NOVO RECORDE!' : 'GAME OVER',
                      style: tt.headlineMedium?.copyWith(
                        color: isNewBest
                            ? AppColors.secondary
                            : AppColors.text,
                        letterSpacing: 3,
                        shadows: [
                          Shadow(
                            color: AppColors.secondary.withOpacity(0.7),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _StatRow(label: 'PONTOS', value: '$score'),
                    const SizedBox(height: 8),
                    _StatRow(label: 'MOEDAS', value: '$coins'),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'TENTAR DE NOVO',
                      icon: Icons.refresh,
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const GameplayScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                          builder: (_) => const HomeScreen(),
                        ),
                        (route) => false,
                      ),
                      icon: const Icon(
                        Icons.home_outlined,
                        color: AppColors.accent,
                      ),
                      label: const Text(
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

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.accent,
            fontSize: 13,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
