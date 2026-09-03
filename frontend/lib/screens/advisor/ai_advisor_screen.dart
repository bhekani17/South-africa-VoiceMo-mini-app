import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';
import '../../models/ai_advisor_model.dart';
import '../../models/credit_purchase_model.dart';
import '../../widgets/buy_with_credit_sheet.dart';

class AiAdvisorScreen extends StatefulWidget {
  final int initialTabIndex;

  const AiAdvisorScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<AiAdvisorScreen> createState() => _AiAdvisorScreenState();
}

class _AiAdvisorScreenState extends State<AiAdvisorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _promptController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTabIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _promptController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submitPrompt(AppState appState, String query) {
    if (query.trim().isEmpty) return;
    appState.sendAiAdvisorPrompt(query);
    _promptController.clear();
    _scrollToBottom();
  }

  void _showInvestModal(BuildContext context, LocalInvestmentProduct product, AppState appState) {
    double investAmount = product.minimumInvestment;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final double expectedYearlyReturn = investAmount * (product.expectedReturnAnnual / 100.0);
            final bool canAfford = appState.walletBalance >= investAmount;

            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF0F172A),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(top: BorderSide(color: MoMoColors.borderSubtle, width: 1.5)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: MoMoColors.textMuted,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: product.accentColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(product.icon, color: product.accentColor, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.title,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                            ),
                            Text(
                              product.tag,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: product.accentColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Return Info Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: product.accentColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Expected Annual Yield', style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary)),
                            const SizedBox(height: 2),
                            Text(
                              product.returnRateDescription,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: product.accentColor),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Est. Yearly Return', style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary)),
                            const SizedBox(height: 2),
                            Text(
                              '+${_currencyFormat.format(expectedYearlyReturn)}',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: MoMoColors.success),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Investment Amount Selector
                  const Text('Select Investment Amount (ZAR)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _currencyFormat.format(investAmount),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: MoMoColors.yellow),
                      ),
                      Text(
                        'Wallet: ${_currencyFormat.format(appState.walletBalance)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: canAfford ? MoMoColors.textSecondary : MoMoColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Amount Preset Pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [product.minimumInvestment, 500.0, 1000.0, 2000.0].map((amt) {
                        final isSelected = (investAmount - amt).abs() < 1;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text('R ${amt.toStringAsFixed(0)}'),
                            selected: isSelected,
                            selectedColor: MoMoColors.yellow,
                            backgroundColor: MoMoColors.surfaceLight,
                            labelStyle: TextStyle(
                              color: isSelected ? MoMoColors.textDark : MoMoColors.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                            onSelected: (val) {
                              if (val) setModalState(() => investAmount = amt);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Credit Score Benefit Alert
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: MoMoColors.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: MoMoColors.success.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: MoMoColors.success, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Earns +${product.scoreBoostPoints} Credit Score Points instantly upon deposit!',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: MoMoColors.success),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Confirm Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: canAfford
                          ? () {
                              final success = appState.investInProduct(product, investAmount);
                              Navigator.pop(ctx);
                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: const Color(0xFF0F172A),
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle_rounded, color: MoMoColors.success),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            'Invested ${_currencyFormat.format(investAmount)} into ${product.title}! (+${product.scoreBoostPoints} pts)',
                                            style: const TextStyle(fontWeight: FontWeight.w800),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MoMoColors.yellow,
                        foregroundColor: MoMoColors.textDark,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        canAfford ? 'Confirm & Invest ${_currencyFormat.format(investAmount)}' : 'Insufficient Wallet Balance',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);

    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: MoMoColors.navyBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: MoMoColors.textPrimary, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF818CF8), Color(0xFF4F46E5)]),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
            const Text(
              'AI Financial Advisor',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: MoMoColors.textPrimary),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: MoMoColors.yellow,
          indicatorWeight: 3,
          labelColor: MoMoColors.yellow,
          unselectedLabelColor: MoMoColors.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          tabs: const [
            Tab(icon: Icon(Icons.chat_bubble_outline_rounded, size: 18), text: 'AI Coach'),
            Tab(icon: Icon(Icons.pie_chart_outline_rounded, size: 18), text: 'Spending & Kasi'),
            Tab(icon: Icon(Icons.account_balance_rounded, size: 18), text: 'SA Investments'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. AI Coach Chat Tab
          _buildAiChatTab(context, appState),

          // 2. Spending Intelligence & Kasi Spaza Tab
          _buildSpendingIntelligenceTab(context, appState),

          // 3. Local South African Investments Hub
          _buildLocalInvestmentsTab(context, appState),
        ],
      ),
    );
  }

  // TAB 1: AI Coach Chat
  Widget _buildAiChatTab(BuildContext context, AppState appState) {
    final messages = appState.aiChatHistory;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _chatScrollController,
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              return _buildChatMessageBubble(context, msg, appState);
            },
          ),
        ),

        // Quick Suggestions Horizontal Carousel
        Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          color: const Color(0xFF0F172A),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _buildQuickPromptChip('How Spaza shopping builds credit', appState, Icons.storefront_rounded),
                _buildQuickPromptChip('Best SA investment for R500', appState, Icons.account_balance_rounded),
                _buildQuickPromptChip('Path to Platinum 850 score', appState, Icons.speed_rounded),
                _buildQuickPromptChip('Monthly spending breakdown', appState, Icons.pie_chart_outline_rounded),
              ],
            ),
          ),
        ),

        // Chat Input Box
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            border: Border(top: BorderSide(color: MoMoColors.borderSubtle)),
          ),
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: MoMoColors.surfaceLight,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: MoMoColors.borderSubtle),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _promptController,
                      style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: 'Ask MoMo AI about spending, Spazas, or investments...',
                        hintStyle: TextStyle(color: MoMoColors.textMuted, fontSize: 12),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (val) => _submitPrompt(appState, val),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: MoMoColors.yellow,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_upward_rounded, color: MoMoColors.textDark, size: 20),
                    onPressed: () => _submitPrompt(appState, _promptController.text),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickPromptChip(String text, AppState appState, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: ActionChip(
        avatar: Icon(icon, size: 14, color: const Color(0xFFC7D2FE)),
        label: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFC7D2FE))),
        backgroundColor: const Color(0xFF1E1B4B),
        side: const BorderSide(color: Color(0xFF4338CA)),
        onPressed: () => _submitPrompt(appState, text),
      ),
    );
  }

  Widget _buildChatMessageBubble(BuildContext context, AiAdvisorChatTurn msg, AppState appState) {
    final isAi = msg.isFromAi;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isAi ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (isAi) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF818CF8), Color(0xFF4F46E5)]),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 14),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isAi ? const Color(0xFF1E293B) : MoMoColors.yellow,
                borderRadius: BorderRadius.circular(18).copyWith(
                  bottomLeft: isAi ? const Radius.circular(2) : const Radius.circular(18),
                  bottomRight: isAi ? const Radius.circular(18) : const Radius.circular(2),
                ),
                border: isAi ? Border.all(color: const Color(0xFF334155)) : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (msg.creditImpactTag != null) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: MoMoColors.success.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        msg.creditImpactTag!,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.success),
                      ),
                    ),
                  ],
                  Text(
                    msg.text,
                    style: TextStyle(
                      color: isAi ? MoMoColors.textPrimary : MoMoColors.textDark,
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: isAi ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  if (msg.recommendedProduct != null) ...[
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: () => _showInvestModal(context, msg.recommendedProduct!, appState),
                      icon: const Icon(Icons.trending_up_rounded, size: 16),
                      label: Text('Invest in ${msg.recommendedProduct!.title}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MoMoColors.yellow,
                        foregroundColor: MoMoColors.textDark,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TAB 2: Spending Intelligence & Kasi Spaza
  Widget _buildSpendingIntelligenceTab(BuildContext context, AppState appState) {
    final categories = appState.spendingCategories;
    final informalMerchants = appState.informalMerchants;
    final totalSpent = categories.fold(0.0, (sum, item) => sum + item.amount);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Monthly Spend Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Monthly Outflows', style: TextStyle(fontSize: 12, color: MoMoColors.textSecondary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: MoMoColors.success.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('36 Transactions', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: MoMoColors.success)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _currencyFormat.format(totalSpent),
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                ),
                const SizedBox(height: 12),
                const Divider(color: MoMoColors.borderSubtle, height: 1),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: MoMoColors.success, size: 14),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Spending is within 50% essential living baseline. Healthy buffer maintained.',
                        style: TextStyle(fontSize: 11, color: MoMoColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Informal Merchant / Spaza Recognition Highlight
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF431407), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF97316).withOpacity(0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF97316),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kasi & Spaza Credit Multiplier',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                          ),
                          Text(
                            'Informal business payments counted as credit trust',
                            style: TextStyle(fontSize: 11, color: Color(0xFFFDBA74)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'You spent ${_currencyFormat.format(920.00)} at verified township micro-merchants this month. Unlike traditional banks that ignore informal transactions, MoMo Credit rewards this high-frequency economic activity with +${appState.totalInformalMerchantScoreBonus} stability points!',
                  style: const TextStyle(fontSize: 12, color: MoMoColors.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Verified Informal Merchants List
          const Text('Verified Local Small Businesses Paid', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
          const SizedBox(height: 10),

          ...informalMerchants.map((merchant) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF97316).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(merchant.icon, color: const Color(0xFFF97316), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(merchant.merchantName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text('${merchant.category} • ${merchant.location}', style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text('${merchant.visitCount} visits', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: MoMoColors.yellow)),
                            const Text(' • ', style: TextStyle(color: MoMoColors.textMuted)),
                            Text(_currencyFormat.format(merchant.totalSpent), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: MoMoColors.textPrimary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: MoMoColors.success.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '+${merchant.scorePointsEarned} pts',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: MoMoColors.success),
                        ),
                      ),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () {
                          BuyWithCreditSheet.show(
                            context,
                            initialMerchant: '${merchant.merchantName} (${merchant.location})',
                            initialCategory: CreditPurchaseCategory.spazaInformal,
                            initialAmount: 150.0,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: MoMoColors.yellow,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.shopping_bag_outlined, size: 10, color: MoMoColors.textDark),
                              SizedBox(width: 3),
                              Text(
                                'Buy Credit',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: MoMoColors.textDark),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 18),

          // Categories Breakdown List
          const Text('All Spending Categories', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
          const SizedBox(height: 10),

          ...categories.map((cat) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: cat.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(cat.icon, color: cat.color, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cat.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
                            Text('${cat.transactionCount} transactions (${cat.percentage}%)', style: const TextStyle(fontSize: 11, color: MoMoColors.textSecondary)),
                          ],
                        ),
                      ),
                      Text(
                        _currencyFormat.format(cat.amount),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.insights_rounded, size: 14, color: cat.color),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          cat.creditSignalBenefit,
                          style: TextStyle(fontSize: 11, color: cat.color, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // TAB 3: Local South African Investments
  Widget _buildLocalInvestmentsTab(BuildContext context, AppState appState) {
    final products = LocalInvestmentProduct.defaultProducts;
    final holdings = appState.investments;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Portfolio Overview Hero
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF065F46), Color(0xFF0F172A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MoMoColors.success.withOpacity(0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Local Portfolio Value', style: TextStyle(fontSize: 12, color: Color(0xFFA7F3D0))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: MoMoColors.success.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${holdings.length} Active Asset${holdings.length == 1 ? '' : 's'}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _currencyFormat.format(appState.totalInvestedPortfolioValue),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  '+${_currencyFormat.format(appState.totalInvestmentEarnings)} total accrued returns',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF6EE7B7)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Available Local Products Header
          const Text('South African Investment Instruments', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: MoMoColors.textPrimary)),
          const SizedBox(height: 10),

          ...products.map((prod) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: MoMoTheme.cardDecoration(color: MoMoColors.cardNavy),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: prod.accentColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(prod.icon, color: prod.accentColor, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(prod.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary)),
                            const SizedBox(height: 2),
                            Text(prod.tag, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: prod.accentColor)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: prod.accentColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: prod.accentColor.withOpacity(0.4)),
                        ),
                        child: Text(
                          prod.returnRateDescription,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: prod.accentColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(prod.description, style: const TextStyle(fontSize: 12, color: MoMoColors.textSecondary, height: 1.35)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: MoMoColors.surfaceLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.shield_outlined, size: 14, color: MoMoColors.yellow),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            prod.whyLocalMatters,
                            style: const TextStyle(fontSize: 11, color: MoMoColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Min: ${_currencyFormat.format(prod.minimumInvestment)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: MoMoColors.textSecondary),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _showInvestModal(context, prod, appState),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('Invest Now', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MoMoColors.yellow,
                          foregroundColor: MoMoColors.textDark,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
