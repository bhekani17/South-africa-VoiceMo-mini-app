import 'package:flutter/material.dart';
import '../models/credit_score_model.dart';
import '../state/app_state.dart';
import '../theme/momo_theme.dart';

class ScoreSimulatorSheet extends StatelessWidget {
  const ScoreSimulatorSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final actions = appState.simulatorActions;
    final int originalScore = appState.currentUser.baseCreditScore;
    final int simulatedScore = appState.calculatedScore;
    final int pointsGained = appState.scoreBoostTotal;
    final originalTier = CreditTier.fromScore(originalScore);
    final simulatedTier = appState.currentTier;
    final bool tierUpgraded = simulatedTier.type.index > originalTier.type.index;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: MoMoColors.cardNavy,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: MoMoColors.textMuted.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: MoMoColors.yellow.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.auto_awesome, color: MoMoColors.yellow, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MoMo Score Booster',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: MoMoColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Simulate actions to see how your score grows',
                        style: TextStyle(
                          fontSize: 12,
                          color: MoMoColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (pointsGained > 0)
                  TextButton(
                    onPressed: () => appState.resetBoosters(),
                    child: const Text(
                      'Reset',
                      style: TextStyle(color: MoMoColors.yellow, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),

          const Divider(color: MoMoColors.borderSubtle, height: 1),

          // Live Simulation Impact Banner
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: MoMoTheme.cardDecoration(
              color: MoMoColors.surfaceLight,
              glow: pointsGained > 0,
              glowColor: MoMoColors.yellow,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SIMULATED SCORE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: MoMoColors.textMuted,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '$simulatedScore',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: pointsGained > 0 ? MoMoColors.yellow : MoMoColors.textPrimary,
                          ),
                        ),
                        if (pointsGained > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: MoMoColors.success.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '+$pointsGained pts',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: MoMoColors.success,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),

                // Tier badge & potential tier upgrade notice
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: simulatedTier.primaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: simulatedTier.primaryColor, width: 1.5),
                      ),
                      child: Text(
                        '${simulatedTier.name} Tier',
                        style: TextStyle(
                          color: simulatedTier.primaryColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (tierUpgraded) ...[
                      const SizedBox(height: 4),
                      const Row(
                        children: [
                          Icon(Icons.arrow_upward_rounded, size: 12, color: MoMoColors.success),
                          SizedBox(width: 2),
                          Text(
                            'Tier Upgraded Successfully',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: MoMoColors.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Actions List Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              children: [
                const Text(
                  'SELECT ACTIONS TO TEST',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: MoMoColors.textMuted,
                    letterSpacing: 0.6,
                  ),
                ),
                const Spacer(),
                Text(
                  '${actions.where((a) => appState.activeBoosterIds.contains(a.id)).length}/${actions.length} Active',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: MoMoColors.yellow,
                  ),
                ),
              ],
            ),
          ),

          // Action Checklist
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              itemCount: actions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final action = actions[index];
                final bool isApplied = appState.activeBoosterIds.contains(action.id);

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => appState.toggleBooster(action.id),
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isApplied
                            ? MoMoColors.yellow.withOpacity(0.08)
                            : MoMoColors.surfaceLight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isApplied
                              ? MoMoColors.yellow
                              : MoMoColors.borderSubtle,
                          width: isApplied ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isApplied
                                  ? MoMoColors.yellow.withOpacity(0.2)
                                  : MoMoColors.cardNavy,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              action.icon,
                              color: isApplied ? MoMoColors.yellow : MoMoColors.textSecondary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  action.title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isApplied
                                        ? MoMoColors.textPrimary
                                        : MoMoColors.textPrimary.withOpacity(0.9),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  action.subtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: MoMoColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Score boost pill & toggle checkbox
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: MoMoColors.success.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '+${action.pointsBoost} pts',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: MoMoColors.success,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Icon(
                                isApplied
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                color: isApplied ? MoMoColors.yellow : MoMoColors.textMuted,
                                size: 22,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom Close / Apply Button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: const BoxDecoration(
              color: MoMoColors.cardNavy,
              border: Border(top: BorderSide(color: MoMoColors.borderSubtle)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MoMoColors.yellow,
                  foregroundColor: MoMoColors.textDark,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text(
                  'Apply Simulation to View',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
