import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';
import '../../models/user_model.dart';
import '../auth/welcome_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showFicaUpgradeModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: MoMoColors.cardNavy,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'FICA KYC Upgrade',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: MoMoColors.textSecondary),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Upload your South African Proof of Address (Municipal rates, Telkom, or bank statement < 3 months old) to achieve Full Tier 3 FICA compliance and gain +45 credit points.',
              style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 20),
            // Upload simulation dropzone
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: MoMoColors.surfaceLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: MoMoColors.yellow.withOpacity(0.5), style: BorderStyle.solid),
              ),
              child: const Column(
                children: [
                  Icon(Icons.cloud_upload_rounded, color: MoMoColors.yellow, size: 40),
                  SizedBox(height: 10),
                  Text('Tap to select utility bill / bank letter', style: TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                  SizedBox(height: 4),
                  Text('PDF, JPG or PNG up to 10MB', style: TextStyle(color: MoMoColors.textSecondary, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  AppScope.of(context).upgradeFica(FicaTier.tier3Full);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Proof of Address Verified! Upgraded to Full FICA Tier 3 (+45 pts).'),
                      backgroundColor: MoMoColors.success,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: MoMoColors.yellow,
                  foregroundColor: MoMoColors.textDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Simulate Document Verification (+45 pts)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MoMoColors.cardNavy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out', style: TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w800)),
        content: const Text(
          'Are you sure you want to sign out of MOCREDIT?',
          style: TextStyle(color: MoMoColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: MoMoColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              AppScope.of(context).logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MoMoColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final user = appState.currentUser;

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        title: const Text(
          'Consumer Profile',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: MoMoColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: MoMoColors.yellow,
                    child: Text(
                      user.initials,
                      style: const TextStyle(color: MoMoColors.textDark, fontWeight: FontWeight.w900, fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.phoneNumber,
                          style: const TextStyle(fontSize: 12, color: MoMoColors.textSecondary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'SA ID: ${user.saIdNumber}',
                          style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // FICA KYC Status Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MoMoColors.cardNavy,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: user.ficaTier == FicaTier.tier3Full ? MoMoColors.success : MoMoColors.yellow.withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (user.ficaTier == FicaTier.tier3Full ? MoMoColors.success : MoMoColors.yellow).withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      user.ficaTier == FicaTier.tier3Full ? Icons.verified_rounded : Icons.shield_rounded,
                      color: user.ficaTier == FicaTier.tier3Full ? MoMoColors.success : MoMoColors.yellow,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.ficaTierLabel,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: MoMoColors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.ficaTier == FicaTier.tier3Full
                              ? 'Max loan access and lowest interest unlocked.'
                              : 'Upload proof of address to unlock full R15,000 credit.',
                          style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (user.ficaTier != FicaTier.tier3Full) ...[
                    ElevatedButton(
                      onPressed: () => _showFicaUpgradeModal(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MoMoColors.yellow,
                        foregroundColor: MoMoColors.textDark,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Upgrade', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Settings & Privacy Options
            const Text(
              'Account & Credit Settings',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 10),

            _buildSettingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Change 4-Digit Security PIN',
              subtitle: 'Update your wallet authorization PIN',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN update link sent via SMS.'), backgroundColor: MoMoColors.surfaceLight),
                );
              },
            ),
            _buildSettingsTile(
              icon: Icons.fingerprint_rounded,
              title: 'Biometric Login',
              subtitle: 'Fingerprint / Face ID authentication',
              trailing: Switch(
                value: true,
                onChanged: (val) {},
                activeColor: MoMoColors.yellow,
              ),
            ),
            _buildSettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Credit Bureau & Data Consent',
              subtitle: 'Manage automated scoring permissions (POPIA compliant)',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('POPIA & Credit Bureau consents are active.'), backgroundColor: MoMoColors.surfaceLight),
                );
              },
            ),
            _buildSettingsTile(
              icon: Icons.support_agent_rounded,
              title: 'MTN MoMo Help Center',
              subtitle: 'Toll-free customer support (Dial 135)',
              onTap: () {},
            ),
            const SizedBox(height: 18),

            // Sign Out Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _handleLogout(context),
                icon: const Icon(Icons.logout_rounded, color: MoMoColors.error, size: 18),
                label: const Text('Sign Out of MoMo', style: TextStyle(color: MoMoColors.error, fontWeight: FontWeight.w800, fontSize: 13)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: MoMoColors.borderSubtle),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: MoMoColors.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: MoMoColors.yellow, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MoMoColors.textPrimary)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                trailing ?? const Icon(Icons.arrow_forward_ios_rounded, color: MoMoColors.textSecondary, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
