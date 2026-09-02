import 'package:flutter/material.dart';

class PartnerOffer {
  final String partnerName;
  final String description;
  final String offerTitle;
  final int requiredScore;
  final String iconAssetOrUrl; // Can use Icons for now
  final IconData iconData;
  final Color brandColor;

  PartnerOffer({
    required this.partnerName,
    required this.description,
    required this.offerTitle,
    required this.requiredScore,
    required this.iconAssetOrUrl,
    required this.iconData,
    required this.brandColor,
  });
}

class SandboxPartnerService {
  static List<PartnerOffer> getOffers() {
    return [
      PartnerOffer(
        partnerName: 'JUMO QwikLoan',
        description: 'Instant short-term cash loans directly to your MoMo wallet.',
        offerTitle: 'R500 - R2,000 Instant Cash',
        requiredScore: 550,
        iconAssetOrUrl: 'jumo',
        iconData: Icons.money_rounded,
        brandColor: const Color(0xFFE91E63), // Pinkish JUMO brand vibe
      ),
      PartnerOffer(
        partnerName: 'PayJustNow',
        description: 'Buy now, pay in 3 zero-interest installments at 2,500+ stores.',
        offerTitle: 'R1,500 Virtual MoMo Shopping Card',
        requiredScore: 600,
        iconAssetOrUrl: 'pjn',
        iconData: Icons.shopping_cart_rounded,
        brandColor: const Color(0xFF3B82F6), // Blue
      ),
      PartnerOffer(
        partnerName: 'Lula (SME Finance)',
        description: 'Working capital to buy stock and grow your Spaza shop.',
        offerTitle: 'R5,000 Business Working Capital',
        requiredScore: 650,
        iconAssetOrUrl: 'lula',
        iconData: Icons.storefront_rounded,
        brandColor: const Color(0xFF10B981), // Green
      ),
      PartnerOffer(
        partnerName: 'M-KOPA',
        description: 'Get a new smartphone today and pay it off daily via MoMo.',
        offerTitle: 'Zero-Deposit Samsung Galaxy',
        requiredScore: 700,
        iconAssetOrUrl: 'mkopa',
        iconData: Icons.phone_android_rounded,
        brandColor: const Color(0xFFFF9800), // Orange
      ),
    ];
  }
}
