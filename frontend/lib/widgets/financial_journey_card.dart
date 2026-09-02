import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';

class FinancialJourneyCard extends StatelessWidget {
  const FinancialJourneyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MoMoColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.route_rounded, color: MoMoColors.teal, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Your Financial Journey',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: MoMoColors.yellowLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'MOCREDIT',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: MoMoColors.darkNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _buildJourneyStep(
            icon: Icons.favorite_border_rounded,
            iconBg: MoMoColors.tealLight,
            iconColor: MoMoColors.teal,
            title: 'Understand',
            subtitle: 'Know your real credit health and scoring factors',
            isComplete: true,
          ),
          _buildConnectingLine(),

          _buildJourneyStep(
            icon: Icons.trending_up_rounded,
            iconBg: const Color(0xFFE0F2FE),
            iconColor: const Color(0xFF0284C7),
            title: 'Improve',
            subtitle: 'Take on-time actions that boost your score',
            isComplete: true,
          ),
          _buildConnectingLine(),

          _buildJourneyStep(
            icon: Icons.lock_open_rounded,
            iconBg: MoMoColors.yellowLight,
            iconColor: MoMoColors.yellowDark,
            title: 'Unlock',
            subtitle: 'Access advances, MoMo Move & merchant capital',
            isComplete: false,
          ),
          _buildConnectingLine(),

          _buildJourneyStep(
            icon: Icons.star_border_rounded,
            iconBg: const Color(0xFFF3E8FF),
            iconColor: MoMoColors.purple,
            title: 'Grow',
            subtitle: 'Build long-term financial freedom and wealth',
            isComplete: false,
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyStep({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isComplete,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
            border: Border.all(color: iconColor.withOpacity(0.4), width: 1.5),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: MoMoColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
              ),
            ],
          ),
        ),
        if (isComplete)
          const Icon(Icons.check_circle_rounded, color: MoMoColors.teal, size: 18)
        else
          Icon(Icons.arrow_forward_ios_rounded, color: MoMoColors.textMuted, size: 12),
      ],
    );
  }

  Widget _buildConnectingLine() {
    return Container(
      margin: const EdgeInsets.only(left: 17, top: 2, bottom: 2),
      width: 2,
      height: 12,
      color: MoMoColors.borderSubtle,
    );
  }
}
