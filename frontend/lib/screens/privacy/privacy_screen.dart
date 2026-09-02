import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../services/sandbox_partner_service.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  // Mock data of who has access
  final Map<String, bool> _partnerAccess = {
    'JUMO QwikLoan': true,
    'Shoprite': true,
    'PayJustNow': true,
    'Lula (SME Finance)': false,
    'TymeBank': false,
    'M-KOPA': false,
    'Pineapple Insurance': false,
    'FinChoice': false,
  };

  @override
  Widget build(BuildContext context) {
    final partners = SandboxPartnerService.getOffers();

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
        title: const Text('Data & Privacy', style: TextStyle(color: MoMoColors.textPrimary)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.surfaceLight),
              child: Row(
                children: [
                  const Icon(Icons.security_rounded, color: MoMoColors.success, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'You are in control.',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Manage which external partners can see your MoMo Trust Score and transaction summary. Revoke access at any time.',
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
              'Partner API Access',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 12),

            ...partners.map((partner) {
              final hasAccess = _partnerAccess[partner.partnerName] ?? false;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          'https://img.logo.dev/${partner.domain}?token=pk_KTWVOCImTdGSfmRgexKG7g',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(partner.iconData, color: partner.brandColor, size: 24),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            partner.partnerName,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            hasAccess ? 'Access Active (Score & History)' : 'No Access',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: hasAccess ? MoMoColors.success : MoMoColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: hasAccess,
                      activeColor: MoMoColors.yellow,
                      onChanged: (val) {
                        setState(() {
                          _partnerAccess[partner.partnerName] = val;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(val ? 'Access granted to ${partner.partnerName}' : 'Access revoked for ${partner.partnerName}'),
                            backgroundColor: val ? MoMoColors.success : MoMoColors.error,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),
            const Text(
              'Disputes & Corrections',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notice an error in your score?',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'If you believe your Trust Score was calculated incorrectly due to a system error or missing MoMo payment, you can file a dispute here.',
                    style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MoMoColors.textPrimary,
                      side: const BorderSide(color: MoMoColors.borderSubtle),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('File a Dispute', style: TextStyle(fontWeight: FontWeight.w700)),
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
}
