import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';
import '../../services/sandbox_partner_service.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  void _showPreApprovalModal(BuildContext context, PartnerOffer offer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 40),
        decoration: const BoxDecoration(
          color: MoMoColors.navyBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: offer.brandColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: Image.network(
                  'https://img.logo.dev/${offer.domain}?token=pk_KTWVOCImTdGSfmRgexKG7g',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(offer.iconData, color: offer.brandColor, size: 40),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Pre-Approved for ${offer.partnerName}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Because your MoMo Trust Score is excellent, you qualify for this partner offer instantly.',
              style: const TextStyle(fontSize: 14, color: MoMoColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.surfaceLight),
              child: Column(
                children: [
                  Text(
                    offer.offerTitle,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: offer.brandColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap below to share your MoMo profile with ${offer.partnerName} and claim this offer.',
                    style: const TextStyle(fontSize: 12, color: MoMoColors.textPrimary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: offer.brandColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Offer claimed! Added to your MoMo wallet.'),
                      backgroundColor: MoMoColors.success,
                    ),
                  );
                },
                child: const Text('Accept Offer & Share Data', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: MoMoColors.textSecondary, fontWeight: FontWeight.w600)),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final userScore = appState.calculatedScore;
    final offers = SandboxPartnerService.getOffers();

    final unlockedOffers = offers.where((o) => userScore >= o.requiredScore).toList();
    final lockedOffers = offers.where((o) => userScore < o.requiredScore).toList();

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        title: const Text('Partner Marketplace', style: TextStyle(color: MoMoColors.textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.yellow.withOpacity(0.1)),
              child: Row(
                children: [
                  const Icon(Icons.stars_rounded, color: MoMoColors.yellow, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Score: $userScore',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Unlock exclusive offers from verified partners by building your MoMo Trust Score.',
                          style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (unlockedOffers.isNotEmpty) ...[
              const Text(
                '🎉 Pre-Approved For You',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
              ),
              const SizedBox(height: 12),
              ...unlockedOffers.map((offer) => _buildOfferCard(context, offer, isLocked: false)),
              const SizedBox(height: 24),
            ],

            if (lockedOffers.isNotEmpty) ...[
              const Text(
                '🔒 Locked Offers (Keep Building)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
              ),
              const SizedBox(height: 12),
              ...lockedOffers.map((offer) => _buildOfferCard(context, offer, isLocked: true, userScore: userScore)),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard(BuildContext context, PartnerOffer offer, {required bool isLocked, int? userScore}) {
    return GestureDetector(
      onTap: isLocked ? null : () => _showPreApprovalModal(context, offer),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isLocked ? MoMoColors.surfaceLight : MoMoColors.cardNavy,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isLocked ? MoMoColors.borderSubtle : offer.brandColor.withOpacity(0.3),
            width: isLocked ? 1 : 1.5,
          ),
          boxShadow: isLocked ? [] : [
            BoxShadow(
              color: offer.brandColor.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isLocked ? Colors.grey.withOpacity(0.2) : offer.brandColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ColorFiltered(
                  colorFilter: isLocked 
                      ? const ColorFilter.matrix(<double>[
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0,      0,      0,      0.6, 0,
                        ])
                      : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
                  child: Image.network(
                    'https://img.logo.dev/${offer.domain}?token=pk_KTWVOCImTdGSfmRgexKG7g',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(offer.iconData, color: isLocked ? Colors.grey : offer.brandColor, size: 24),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        offer.partnerName,
                        style: TextStyle(
                          fontSize: 12, 
                          fontWeight: FontWeight.w700, 
                          color: isLocked ? MoMoColors.textMuted : offer.brandColor,
                        ),
                      ),
                      if (isLocked)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Needs ${offer.requiredScore} pts',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.textSecondary),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    offer.offerTitle,
                    style: TextStyle(
                      fontSize: 15, 
                      fontWeight: FontWeight.w900, 
                      color: isLocked ? MoMoColors.textSecondary : MoMoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    offer.description,
                    style: TextStyle(
                      fontSize: 12, 
                      color: isLocked ? MoMoColors.textMuted : MoMoColors.textSecondary,
                    ),
                  ),
                  
                  if (isLocked && userScore != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: userScore / offer.requiredScore,
                              backgroundColor: Colors.grey.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(MoMoColors.yellow),
                              minHeight: 6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${offer.requiredScore - userScore} pts away',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: MoMoColors.textMuted),
                        ),
                      ],
                    ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
