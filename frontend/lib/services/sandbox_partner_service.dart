import 'package:flutter/material.dart';

class PartnerOffer {
  final String partnerName;
  final String description;
  final String offerTitle;
  final int requiredScore;
  final String domain; 
  final IconData iconData; 
  final Color brandColor;
  final bool requiresThreeMonthStreak;

  PartnerOffer({
    required this.partnerName,
    required this.description,
    required this.offerTitle,
    required this.requiredScore,
    required this.domain,
    required this.iconData,
    required this.brandColor,
    this.requiresThreeMonthStreak = false,
  });
}

class SandboxPartnerService {
  static List<PartnerOffer> getOffers() {
    return [
      PartnerOffer(
        partnerName: 'Spaza Shop Credit',
        description: 'Instant credit at local participating Spaza shops to buy daily essentials.',
        offerTitle: 'R200 Local Spaza Credit',
        requiredScore: 0, 
        domain: 'spaza.co.za', 
        iconData: Icons.store_mall_directory_rounded,
        brandColor: const Color(0xFF06B6D4), 
      ),
      PartnerOffer(
        partnerName: 'Airtime Advance',
        description: 'Get emergency airtime across any network now and pay later.',
        offerTitle: 'R50 Airtime Advance',
        requiredScore: 0, 
        domain: 'mtn.co.za',
        iconData: Icons.phone_in_talk_rounded,
        brandColor: const Color(0xFFFFCC00), 
        requiresThreeMonthStreak: true,
      ),
      PartnerOffer(
        partnerName: 'Data Advance',
        description: 'Get emergency data bundles to stay connected and pay later.',
        offerTitle: '1GB Data Advance',
        requiredScore: 0, 
        domain: 'vodacom.co.za',
        iconData: Icons.wifi_rounded,
        brandColor: const Color(0xFFE31837), 
        requiresThreeMonthStreak: true,
      ),
      PartnerOffer(
        partnerName: 'JUMO QwikLoan',
        description: 'Instant short-term cash loans directly to your MoMo wallet.',
        offerTitle: 'R500 - R2,000 Instant Cash',
        requiredScore: 400, 
        domain: 'jumo.world',
        iconData: Icons.money_rounded,
        brandColor: const Color(0xFFE91E63), 
      ),
      PartnerOffer(
        partnerName: 'Shoprite',
        description: 'Get an instant grocery voucher to feed your family before payday.',
        offerTitle: 'R500 Zero-Interest Grocery Advance',
        requiredScore: 400, 
        domain: 'shoprite.co.za',
        iconData: Icons.local_grocery_store_rounded,
        brandColor: const Color(0xFFE31837), 
      ),
      PartnerOffer(
        partnerName: 'PayJustNow',
        description: 'Buy now, pay in 3 zero-interest installments at 2,500+ stores.',
        offerTitle: 'R1,500 Virtual MoMo Shopping Card',
        requiredScore: 600, 
        domain: 'payjustnow.com',
        iconData: Icons.shopping_cart_rounded,
        brandColor: const Color(0xFF3B82F6), 
      ),
      PartnerOffer(
        partnerName: 'Lula (SME Finance)',
        description: 'Working capital to buy stock and grow your Spaza shop.',
        offerTitle: 'R5,000 Business Working Capital',
        requiredScore: 600, 
        domain: 'lula.co.za',
        iconData: Icons.storefront_rounded,
        brandColor: const Color(0xFF10B981), 
      ),
      PartnerOffer(
        partnerName: 'TymeBank',
        description: 'Access MoreTyme BNPL directly from your MoMo wallet.',
        offerTitle: 'R2,000 MoreTyme Checkout Limit',
        requiredScore: 600, 
        domain: 'tymebank.co.za',
        iconData: Icons.account_balance_rounded,
        brandColor: const Color(0xFFFACC15), 
      ),
      PartnerOffer(
        partnerName: 'M-KOPA',
        description: 'Get a new smartphone today and pay it off daily via MoMo.',
        offerTitle: 'Zero-Deposit Samsung Galaxy',
        requiredScore: 800, 
        domain: 'm-kopa.com',
        iconData: Icons.phone_android_rounded,
        brandColor: const Color(0xFFFF9800), 
      ),
      PartnerOffer(
        partnerName: 'Pineapple Insurance',
        description: 'Protect your assets with premium tech-first insurance.',
        offerTitle: '50% Off Smartphone Cover',
        requiredScore: 800, 
        domain: 'pineapple.co.za',
        iconData: Icons.shield_rounded,
        brandColor: const Color(0xFFFF007F), 
      ),
      PartnerOffer(
        partnerName: 'FinChoice',
        description: 'Long-term personal loans for major life events and emergencies.',
        offerTitle: 'R10,000 Personal Loan (Low Interest)',
        requiredScore: 800, 
        domain: 'finchoice.co.za',
        iconData: Icons.account_balance_wallet_rounded,
        brandColor: const Color(0xFF1E3A8A), 
      ),
    ];
  }
}
