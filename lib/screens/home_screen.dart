import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../widgets/cosmic_background.dart';
import '../state/score_store.dart';
import 'gameplay_screen.dart';
import 'legal_screen.dart';
import 'level_select_screen.dart';
import 'remove_ads_screen.dart';
import 'settings_screen.dart';

/// Hub screen — hero mascot, best-score badge, JOGAR CTA, secondary buttons.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _bestScore = 0;
  int _coins = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await ConsentService.ensureConsent(context);
    });
  }

  Future<void> _loadStats() async {
    final best = await ScoreStore.bestScore();
    final coins = await ScoreStore.totalCoins();
    if (!mounted) return;
    setState(() {
      _bestScore = best;
      _coins = coins;
    });
  }

  Future<void> _play() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GameplayScreen()),
    );
    if (!mounted) return;
    await _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CosmicBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (ctx, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        // Hero mascot
                        Center(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: -8, end: 8),
                            duration: const Duration(seconds: 2),
                            curve: Curves.easeInOut,
                            builder: (_, dy, child) =>
                                Transform.translate(
                              offset: Offset(0, dy),
                              child: child,
                            ),
                            child: SizedBox.square(
                              dimension: 180,
                              child: Image.asset(
                                'assets/cover/animated.webp',
                                gaplessPlayback: true,
                                errorBuilder: (_, __, ___) => Image.asset(
                                  'assets/cover/static.png',
                                  errorBuilder: (_, __, ___) => Image.asset(
                                    'assets/sprites/character.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Title
                        Center(
                          child: Text(
                            'STACK JUMP',
                            textAlign: TextAlign.center,
                            style: tt.headlineMedium?.copyWith(
                              color: AppColors.text,
                              fontSize: 38,
                              letterSpacing: 3,
                              shadows: [
                                Shadow(
                                  color: AppColors.secondary.withOpacity(0.8),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Best-score card
                        _StatsRow(best: _bestScore, coins: _coins),
                        // CTA
                        PrimaryButton(
                          label: 'JOGAR',
                          icon: Icons.rocket_launch,
                          onPressed: _play,
                        ),
                        // Secondary actions in a single row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _SecondaryAction(
                              icon: Icons.layers,
                              label: 'Fases',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const LevelSelectScreen(),
                                ),
                              ),
                            ),
                            _SecondaryAction(
                              icon: Icons.tune,
                              label: 'Ajustes',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SettingsScreen(),
                                ),
                              ),
                            ),
                            _SecondaryAction(
                              icon: Icons.shield_outlined,
                              label: 'Sem Ads',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const RemoveAdsScreen(),
                                ),
                              ),
                            ),
                            _SecondaryAction(
                              icon: Icons.gavel_outlined,
                              label: 'Legal',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const StackJumpLegalScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.best, required this.coins});

  final int best;
  final int coins;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StatChip(
          icon: Icons.star,
          label: 'MELHOR',
          value: '$best',
        ),
        const SizedBox(width: 12),
        _StatChip(
          icon: Icons.monetization_on_outlined,
          label: 'MOEDAS',
          value: '$coins',
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.backgroundAlt.withOpacity(0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.accent, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  const _SecondaryAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        constraints: const BoxConstraints(minWidth: 72),
        decoration: BoxDecoration(
          color: AppColors.backgroundAlt.withOpacity(0.7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withOpacity(0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.accent, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
