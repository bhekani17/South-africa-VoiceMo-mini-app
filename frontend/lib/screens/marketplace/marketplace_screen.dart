import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../services/sandbox_partner_service.dart';
import '../../state/app_state.dart';
import 'dart:ui'; // for ImageFilter

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {

    void _handleOfferTap(BuildContext context, PartnerOffer offer) {
    if (offer.partnerName == 'Spaza Shop Credit') {
      _showSpazaShopLedgerModal(context, offer);
    } else if (offer.partnerName == 'Airtime Advance' || offer.partnerName == 'Data Advance') {
      _showAirtimeDataSelectionModal(context, offer, isData: offer.partnerName == 'Data Advance');
    } else {
      _showPreApprovalModal(context, offer);
    }
  }

    void _showSpazaShopLedgerModal(BuildContext context, PartnerOffer offer) {
    List<Map<String, dynamic>> items = [
      {'name': 'White Star Maize Meal (10kg)', 'qty': 1, 'price': 120.00, 'isPaid': false, 'isSelected': true},
      {'name': 'Albany Superior Bread', 'qty': 2, 'price': 36.00, 'isPaid': false, 'isSelected': true},
      {'name': 'Sunfoil Cooking Oil (2L)', 'qty': 1, 'price': 85.00, 'isPaid': true, 'isSelected': false},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          double totalToSettle = items
            .where((item) => !item['isPaid'] && item['isSelected'])
            .fold(0.0, (sum, item) => sum + item['price']);
          
          int totalSelected = items.where((item) => !item['isPaid'] && item['isSelected']).length;

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.75,
            padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
            decoration: const BoxDecoration(
              color: MoMoColors.navyBackground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        'https://img.logo.dev/${offer.domain}?token=pk_KTWVOCImTdGSfmRgexKG7g',
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(offer.iconData, color: offer.brandColor, size: 24),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Spaza Ledger',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                    ),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.close, color: MoMoColors.textSecondary), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('Credit Limit', style: TextStyle(color: MoMoColors.textSecondary)),
                          Text('R 200.00', style: TextStyle(fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('Available Balance', style: TextStyle(color: MoMoColors.textSecondary)),
                          Text('R 39.00', style: TextStyle(fontWeight: FontWeight.w800, color: MoMoColors.success)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Itemized Transactions',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _buildSpazaItem(
                        name: item['name'],
                        qty: item['qty'],
                        price: item['price'],
                        isPaid: item['isPaid'],
                        isSelected: item['isSelected'],
                        onTap: () {
                          if (!item['isPaid']) {
                            setModalState(() {
                              item['isSelected'] = !item['isSelected'];
                            });
                          }
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 24, top: 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MoMoColors.yellow,
                        foregroundColor: MoMoColors.textDark,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        disabledBackgroundColor: MoMoColors.surfaceLight,
                        disabledForegroundColor: MoMoColors.textMuted,
                      ),
                      onPressed: totalSelected > 0 ? () {
                        Navigator.pop(ctx);
                        AppScope.of(context).addPoints(15);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Unpaid items (${totalSelected}) settled! +15 Points'), backgroundColor: MoMoColors.success),
                        );
                      } : null,
                      child: Text('Settle Selected (R ${totalToSettle.toStringAsFixed(2)})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildSpazaItem({
    required String name, 
    required int qty, 
    required double price, 
    required bool isPaid, 
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: MoMoColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isPaid 
                ? MoMoColors.success.withOpacity(0.3) 
                : (isSelected ? MoMoColors.yellow : MoMoColors.borderSubtle),
            width: isSelected && !isPaid ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            if (!isPaid) ...[
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                color: isSelected ? MoMoColors.yellow : MoMoColors.textMuted,
                size: 20,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: MoMoColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('Qty: $qty • R ${price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isPaid ? MoMoColors.success.withOpacity(0.1) : MoMoColors.textMuted.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                isPaid ? 'Paid' : 'Unpaid',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isPaid ? MoMoColors.success : MoMoColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAirtimeDataSelectionModal(BuildContext context, PartnerOffer offer, {required bool isData}) {
    String selectedNetwork = 'MTN';
    int selectedAmount = isData ? 49 : 50;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: MoMoColors.navyBackground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        'https://img.logo.dev/${offer.domain}?token=pk_KTWVOCImTdGSfmRgexKG7g',
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(offer.iconData, color: offer.brandColor, size: 24),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isData ? 'Data Advance' : 'Airtime Advance',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                    ),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.close, color: MoMoColors.textSecondary), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Select Network Provider', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MoMoColors.textPrimary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['MTN', 'Vodacom', 'Cell C', 'Telkom'].map((network) {
                    final isSelected = selectedNetwork == network;
                    return ChoiceChip(
                      label: Text(network),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setModalState(() => selectedNetwork = network);
                      },
                      selectedColor: MoMoColors.yellow.withOpacity(0.2),
                      backgroundColor: MoMoColors.surfaceLight,
                      labelStyle: TextStyle(
                        color: isSelected ? MoMoColors.yellow : MoMoColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text(isData ? 'Select Data Bundle' : 'Select Airtime Amount', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MoMoColors.textPrimary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: (isData ? [15, 49, 85] : [10, 20, 50, 100]).map((amount) {
                    final isSelected = selectedAmount == amount;
                    final label = isData 
                        ? (amount == 15 ? '100MB' : amount == 49 ? '500MB' : '1GB')
                        : 'R $amount';
                    return ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setModalState(() => selectedAmount = amount);
                      },
                      selectedColor: MoMoColors.yellow.withOpacity(0.2),
                      backgroundColor: MoMoColors.surfaceLight,
                      labelStyle: TextStyle(
                        color: isSelected ? MoMoColors.yellow : MoMoColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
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
                      Navigator.pop(ctx);
                    AppScope.of(context).addPoints(15);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$selectedNetwork advance successful!'),
                          backgroundColor: MoMoColors.success,
                        ),
                      );
                    },
                    child: Text('Advance R $selectedAmount Now', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showPreApprovalModal(BuildContext context, PartnerOffer offer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: MoMoColors.navyBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    'https://img.logo.dev/${offer.domain}?token=pk_KTWVOCImTdGSfmRgexKG7g',
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(offer.iconData, color: offer.brandColor, size: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  offer.partnerName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                ),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close, color: MoMoColors.textSecondary), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: MoMoColors.success, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Pre-Approved via MoCredit', style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(offer.offerTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'By continuing, you agree to securely share your MoMo Trust Score and minimal KYC data with this partner.',
              style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
            ),
            const SizedBox(height: 20),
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
                  Navigator.pop(ctx);
                    AppScope.of(context).addPoints(15);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Redirecting to ${offer.partnerName}...'),
                      backgroundColor: MoMoColors.success,
                    ),
                  );
                },
                child: const Text('Accept & Continue', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final userScore = appState.calculatedScore;
    final consecutivePurchaseMonths = appState.currentUser.consecutivePurchaseMonths;

    final allOffers = SandboxPartnerService.getOffers();
    final unlockedOffers = allOffers.where((o) => userScore >= o.requiredScore && (!o.requiresThreeMonthStreak || consecutivePurchaseMonths >= 3)).toList();
    final lockedOffers = allOffers.where((o) => userScore < o.requiredScore || (o.requiresThreeMonthStreak && consecutivePurchaseMonths < 3)).toList();

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: MoMoColors.textPrimary),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Exiting MoCredit Mini-App...')),
            );
          },
        ),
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
                '🎉 Active & Pre-Approved For You',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
              ),
              const SizedBox(height: 12),
              ...unlockedOffers.map((offer) => _buildOfferCard(context, offer, isLocked: false, consecutiveMonths: consecutivePurchaseMonths)),
              const SizedBox(height: 24),
            ],

            if (lockedOffers.isNotEmpty) ...[
              const Text(
                '🔒 Locked Offers (Keep Building)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
              ),
              const SizedBox(height: 12),
              ...lockedOffers.map((offer) => _buildOfferCard(context, offer, isLocked: true, userScore: userScore, consecutiveMonths: consecutivePurchaseMonths)),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard(BuildContext context, PartnerOffer offer, {required bool isLocked, int? userScore, required int consecutiveMonths}) {
    final bool isStreakLock = offer.requiresThreeMonthStreak && consecutiveMonths < 3;

    return GestureDetector(
      onTap: isLocked ? null : () => _handleOfferTap(context, offer),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isLocked ? MoMoColors.surfaceLight : MoMoColors.cardNavy,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isLocked ? [] : [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ColorFiltered(
                  colorFilter: isLocked 
                      ? const ColorFilter.matrix(<double>[
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0,      0,      0,      0.5, 0,
                        ])
                      : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
                  child: Image.network(
                    'https://img.logo.dev/${offer.domain}?token=pk_KTWVOCImTdGSfmRgexKG7g',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(offer.iconData, color: isLocked ? Colors.grey : offer.brandColor, size: 32),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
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
                            isStreakLock ? 'Requires 3-Mo Streak' : 'Needs ${offer.requiredScore} pts',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.textSecondary),
                          ),
                        )
                      else 
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: MoMoColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Active',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.success),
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
                  
                  if (isLocked) ...[
                    const SizedBox(height: 12),
                    if (isStreakLock) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: consecutiveMonths / 3.0,
                                backgroundColor: Colors.grey.withOpacity(0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(MoMoColors.yellow),
                                minHeight: 6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$consecutiveMonths / 3 Months',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: MoMoColors.textMuted),
                          ),
                        ],
                      ),
                    ] else if (userScore != null && offer.requiredScore > 0) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: userScore / offer.requiredScore,
                                backgroundColor: Colors.grey.withOpacity(0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(MoMoColors.yellow),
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
                    ],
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
