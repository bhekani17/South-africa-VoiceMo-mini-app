import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';
import '../../models/credit_score_model.dart';
import '../../widgets/score_gauge_widget.dart';
import '../../widgets/tier_badge.dart';
import '../../widgets/factor_card.dart';
import '../../widgets/score_trend_chart.dart';
import '../../widgets/score_simulator_sheet.dart';
import '../../widgets/three_d_glass_card.dart';
import '../../widgets/mocredit_logo.dart';
import 'factor_detail_sheet.dart';

class CreditHubScreen extends StatefulWidget {
  const CreditHubScreen({super.key});

  @override
  State<CreditHubScreen> createState() => _CreditHubScreenState();
}

class _CreditHubScreenState extends State<CreditHubScreen> {
  String _selectedFilter = 'all'; // all, helping, hurting

  void _openSimulator(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const ScoreSimulatorSheet(),
    );
  }

  void _openFactorDetail(BuildContext context, ScoreFactor factor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FactorDetailSheet(factor: factor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final score = appState.calculatedScore;
    final tier = appState.currentTier;
    final factors = appState.factors;
    final history = appState.history;

    final filteredFactors = factors.where((f) {
      if (_selectedFilter == 'helping') return f.impact == FactorImpact.positive;
      if (_selectedFilter == 'hurting') return f.impact == FactorImpact.negative;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        title: const MoCreditLogo(size: 24, isDark: true, showTagline: false),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: MoMoColors.yellow),
            tooltip: 'Score Booster Simulator',
            onPressed: () => _openSimulator(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 3D Glassmorphic Gauge Section
            ThreeDGlassCard(
              isDark: false,
              glowColor: tier.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                children: [
                  ScoreGaugeWidget(score: score, tier: tier),
                  const SizedBox(height: 14),
                  TierBadge(tier: tier, showDescription: true),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Score Booster CTA Bar
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [MoMoColors.yellow.withOpacity(0.2), const Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: MoMoColors.yellow.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: MoMoColors.yellow.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.trending_up_rounded, color: MoMoColors.yellow, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Score Booster Simulator',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appState.scoreBoostTotal > 0
                              ? '+${appState.scoreBoostTotal} pts active in simulation'
                              : 'See how simple everyday actions boost your score',
                          style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _openSimulator(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MoMoColors.yellow,
                      foregroundColor: MoMoColors.textDark,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Simulate', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. 6 Weighted Factors Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Scoring Factors (0–100%)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${factors.length} signals',
                  style: const TextStyle(fontSize: 12, color: MoMoColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All Factors', 'all', icon: Icons.tune_rounded),
                  const SizedBox(width: 8),
                  _buildFilterChip('Helping', 'helping', icon: Icons.trending_up_rounded),
                  const SizedBox(width: 8),
                  _buildFilterChip('Needs Work', 'hurting', icon: Icons.warning_amber_rounded),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Factors List
            ...filteredFactors.map((factor) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: FactorCard(
                  factor: factor,
                  onTap: () => _openFactorDetail(context, factor),
                ),
              );
            }),
            const SizedBox(height: 16),

            // 4. Score History Timeline
            Container(
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
              padding: const EdgeInsets.all(16),
              child: ScoreTrendChart(history: history, currentScore: score),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, {IconData? icon}) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? MoMoColors.yellow : MoMoColors.cardNavy,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? MoMoColors.yellow : MoMoColors.borderSubtle),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: isSelected ? MoMoColors.textDark : MoMoColors.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isSelected ? MoMoColors.textDark : MoMoColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
