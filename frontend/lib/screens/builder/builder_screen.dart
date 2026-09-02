import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';

class BuilderScreen extends StatelessWidget {
  const BuilderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final score = appState.calculatedScore;

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: MoMoColors.textPrimary),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Exiting MoCredit Mini-App...')),
            );
          },
        ),
        title: const Text('Credit Builder', style: TextStyle(color: MoMoColors.textPrimary)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.yellow.withOpacity(0.1)),
              child: Row(
                children: [
                  const Icon(Icons.rocket_launch_rounded, color: MoMoColors.yellow, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Score: $score',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Complete missions to build your trust score and unlock better partner offers.',
                          style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Active Missions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 12),
            _buildMissionCard(
              context,
              icon: Icons.account_balance_wallet_rounded,
              color: const Color(0xFF3B82F6),
              title: 'Maintain R100 Balance',
              description: 'Keep at least R100 in your MoMo wallet for 7 consecutive days.',
              points: '+15 pts',
              progress: 0.4,
              progressText: '3 of 7 days',
            ),
            _buildMissionCard(
              context,
              icon: Icons.lightbulb_rounded,
              color: const Color(0xFF10B981),
              title: 'Pay a Utility Bill',
              description: 'Use MoMo to pay for electricity or water this month.',
              points: '+20 pts',
              progress: 0.0,
              progressText: 'Not started',
            ),
            
            const SizedBox(height: 24),
            const Text(
              'Financial Academy',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 12),
            _buildQuizCard(
              context,
              icon: Icons.school_rounded,
              color: const Color(0xFF8B5CF6),
              title: 'Understanding Interest Rates',
              points: '+10 pts',
              isCompleted: false,
            ),
            _buildQuizCard(
              context,
              icon: Icons.shield_rounded,
              color: const Color(0xFFF59E0B),
              title: 'Protecting Your MoMo PIN',
              points: '+5 pts',
              isCompleted: true,
            ),

            const SizedBox(height: 24),
            // Savings secured builder
            Container(
              padding: const EdgeInsets.all(16),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MoMoColors.yellow.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.lock_clock_rounded, color: MoMoColors.yellow),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Credit Vault (Fast Track)',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Lock away R50 for 30 days. We treat this like a successfully repaid loan to boost your score massively without you taking on debt.',
                    style: TextStyle(fontSize: 13, color: MoMoColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MoMoColors.yellow,
                        foregroundColor: MoMoColors.textDark,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('R50 Locked! +50 Points pending in 30 days.'), backgroundColor: MoMoColors.success),
                        );
                      },
                      child: const Text('Lock R50 & Build Credit', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionCard(BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String description,
    required String points,
    required double progress,
    required String progressText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: MoMoColors.success.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        points,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: MoMoColors.success),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: MoMoColors.textSecondary),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey.withOpacity(0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                          minHeight: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      progressText,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: MoMoColors.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizCard(BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String points,
    required bool isCompleted,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isCompleted ? MoMoColors.success.withOpacity(0.15) : color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(isCompleted ? Icons.check_circle_rounded : icon, color: isCompleted ? MoMoColors.success : color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13, 
                fontWeight: FontWeight.w700, 
                color: isCompleted ? MoMoColors.textSecondary : MoMoColors.textPrimary,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          if (!isCompleted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: MoMoColors.success.withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                points,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: MoMoColors.success),
              ),
            ),
        ],
      ),
    );
  }
}
