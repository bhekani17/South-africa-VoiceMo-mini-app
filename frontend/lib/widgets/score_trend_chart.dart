import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/credit_score_model.dart';
import '../theme/momo_theme.dart';

class ScoreTrendChart extends StatelessWidget {
  final List<ScoreHistoryPoint> history;
  final int currentScore;

  const ScoreTrendChart({
    super.key,
    required this.history,
    required this.currentScore,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: MoMoTheme.cardDecoration(
        color: MoMoColors.cardNavy,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(Icons.timeline_rounded, color: MoMoColors.yellow, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Score Milestones',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: MoMoColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: MoMoColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '6 Months',
                  style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Custom Mini Trend Line / Bar Visualizer
          SizedBox(
            height: 110,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: history.map((point) {
                final double scoreRatio = (point.score / 1000.0).clamp(0.1, 1.0);
                final pointTier = CreditTier.fromScore(point.score);

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Score Label on top of bar
                        Text(
                          '${point.score}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: pointTier.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Bar Column
                        Container(
                          height: 70 * scoreRatio,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                pointTier.primaryColor.withOpacity(0.8),
                                pointTier.primaryColor.withOpacity(0.2),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: pointTier.primaryColor.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Date label
                        Text(
                          dateFormat.format(point.date),
                          style: const TextStyle(
                            fontSize: 10,
                            color: MoMoColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 18),
          const Divider(color: MoMoColors.borderSubtle, height: 1),
          const SizedBox(height: 12),

          // Event Timeline Items
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: history.reversed.take(3).length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final point = history.reversed.toList()[index];
              final bool isGain = point.delta > 0;

              return Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isGain
                          ? MoMoColors.success.withOpacity(0.15)
                          : MoMoColors.surfaceLight,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isGain ? Icons.add_rounded : Icons.fiber_manual_record,
                      size: 12,
                      color: isGain ? MoMoColors.success : MoMoColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          point.triggerEvent,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: MoMoColors.textPrimary,
                          ),
                        ),
                        Text(
                          point.note,
                          style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (point.delta > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: MoMoColors.success.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '+${point.delta}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: MoMoColors.success,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
