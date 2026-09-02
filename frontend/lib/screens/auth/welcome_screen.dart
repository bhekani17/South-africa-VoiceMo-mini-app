import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            children: [
              const Spacer(),
              // MOCREDIT Brand Emblem
              SizedBox(
                width: 100,
                height: 100,
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 48,
                      color: MoMoColors.yellow,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // App Title & Tagline
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: MoMoColors.yellow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'MOCREDIT',
                      style: TextStyle(
                        color: MoMoColors.textDark,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'South Africa',
                    style: TextStyle(
                      color: MoMoColors.textSecondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Financial Power in Your Pocket',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: MoMoColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Unlock zero-collateral consumer micro-advances, transparent credit scoring, and instant wallet disbursement based on how you use MoMo.',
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
              const Spacer(),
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
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MoMoColors.textPrimary,
                    side: const BorderSide(color: MoMoColors.borderSubtle, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Create New Account',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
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
