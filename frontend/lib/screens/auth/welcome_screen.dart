import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../widgets/mocredit_logo.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 24),
              // MOCREDIT Brand Emblem & Logo
              const Center(
                child: MoCreditLogo(
                  size: 56,
                  showWordmark: true,
                  showTagline: true,
                  isDark: true,
                  customTagline: 'BUILD HEALTH. UNLOCK MORE.',
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'Credit That Grows With You',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: MoMoColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Understand your credit health, take actions that boost your score, and unlock cumulative advances from Airtime to MoMo Move and Merchant Finance.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: MoMoColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 32),
              // Feature highlights carousel pills
              _buildFeatureHighlight(
                icon: Icons.speed_rounded,
                title: 'Dynamic Credit Scoring (0–1000)',
                subtitle: 'Transparent score recalculated from your everyday MoMo activity.',
              ),
              const SizedBox(height: 12),
              _buildFeatureHighlight(
                icon: Icons.account_balance_wallet_rounded,
                title: 'Instant Micro-Advances up to R15,000',
                subtitle: 'No paperwork or bank visits — 1-tap disbursal directly to wallet.',
              ),
              const SizedBox(height: 12),
              _buildFeatureHighlight(
                icon: Icons.shield_rounded,
                title: 'FICA Verified & Secure',
                subtitle: 'Bank-grade South African compliance and consumer data protection.',
              ),
              const SizedBox(height: 28),
              // CTA Buttons
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MoMoColors.yellow,
                    foregroundColor: MoMoColors.textDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Sign In to MoMo',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Licensed by MTN Financial Services (Pty) Ltd. FSP Regulated.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: MoMoColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureHighlight({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MoMoColors.cardNavy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MoMoColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: MoMoColors.yellow.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: MoMoColors.yellow, size: 20),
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
                    fontWeight: FontWeight.w700,
                    color: MoMoColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: MoMoColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
