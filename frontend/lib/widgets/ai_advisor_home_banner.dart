import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';
import '../state/app_state.dart';
import '../screens/advisor/ai_advisor_screen.dart';

class AiAdvisorHomeBanner extends StatelessWidget {
  const AiAdvisorHomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final informalBonus = appState.totalInformalMerchantScoreBonus;
    final totalInvested = appState.totalInvestedPortfolioValue;

    return Container(
      decoration: BoxDecoration(
        color: MoMoColors.cardNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MoMoColors.yellow.withOpacity(0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: MoMoColors.yellow.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AiAdvisorScreen()),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: MoMoColors.yellow,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: MoMoColors.yellow.withOpacity(0.35),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.auto_awesome, color: MoMoColors.textDark, size: 16),
                          ),
                          const SizedBox(width: 8),
                          const Flexible(
                            child: Text(
                              'MOMO AI FINANCIAL ADVISOR',
                              style: TextStyle(
                                color: MoMoColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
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
                        color: MoMoColors.yellow.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: MoMoColors.yellow.withOpacity(0.4)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Ask AI',
                            style: TextStyle(
                              color: MoMoColors.textDark,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_ios_rounded, color: MoMoColors.textDark, size: 10),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your Spaza & Small Biz Shopping is Building Credit',
                  style: TextStyle(
                    color: MoMoColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Local informal merchant payments earned you +$informalBonus credit points. Tap to see your spending breakdown.',
                  style: const TextStyle(
                    color: MoMoColors.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: MoMoColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: MoMoColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.storefront_rounded, color: Color(0xFFF97316), size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Spaza Spend', style: TextStyle(fontSize: 10, color: MoMoColors.textMuted)),
                                  Text(
                                    '+$informalBonus pts',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: MoMoColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: MoMoColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.account_balance_rounded, color: MoMoColors.success, size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Investments', style: TextStyle(fontSize: 10, color: MoMoColors.textMuted)),
                                  Text(
                                    'R${totalInvested.toStringAsFixed(0)} Active',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
