import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';
import '../state/app_state.dart';
import '../services/api_client.dart';
import '../screens/shell/main_navigation_shell.dart';
import 'ai_advisor_chat_modal.dart'; // IMPORTANT: Import the new modal

class ChatMessage {
  final String text;
  final bool isUser;
  final Map<String, dynamic>? aiData;

  ChatMessage({required this.text, required this.isUser, this.aiData});
}

class AiAdvisorHomeBanner extends StatefulWidget {
  const AiAdvisorHomeBanner({super.key});

  @override
  State<AiAdvisorHomeBanner> createState() => _AiAdvisorHomeBannerState();
}

class _AiAdvisorHomeBannerState extends State<AiAdvisorHomeBanner> {
  bool _isLoading = false;

  Future<void> _openAiInsightsModal(BuildContext context, AppState appState) async {
    setState(() => _isLoading = true);
    
    Map<String, dynamic>? initialResponse;
    try {
      initialResponse = await ApiClient.getAiAdvice(appState.currentUser.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load AI Insights: $e')),
        );
      }
      setState(() => _isLoading = false);
      return;
    }
    
    setState(() => _isLoading = false);

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return AiAdvisorChatModal(
          initialResponse: initialResponse!,
          userId: appState.currentUser.id,
          appState: appState,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final informalBonus = appState.totalInformalMerchantScoreBonus;
    final totalInvested = appState.totalInvestedPortfolioValue;

    return Container(
      decoration: BoxDecoration(
        color: MoMoColors.cardNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MoMoColors.yellow.withValues(alpha: 0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: MoMoColors.yellow.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : () => _openAiInsightsModal(context, appState),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: MoMoColors.yellow,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: MoMoColors.yellow.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: _isLoading 
                                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: MoMoColors.textDark, strokeWidth: 2))
                                : const Icon(Icons.auto_awesome, color: MoMoColors.textDark, size: 16),
                          ),
                          const SizedBox(width: 8),
                          const Flexible(
                            child: Text(
                              'MOMO AI FINANCIAL ADVISOR',
                              style: TextStyle(
                                color: MoMoColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: MoMoColors.yellow.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: MoMoColors.yellow.withValues(alpha: 0.4)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Ask AI',
                            style: TextStyle(
                              color: MoMoColors.textDark,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_ios_rounded, color: MoMoColors.textDark, size: 10),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Analyze My Profile & Suggest Products',
                  style: TextStyle(
                    color: MoMoColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap here to let the Gemini-powered AI analyze your MoMo activity and suggest personalized credit products.',
                  style: const TextStyle(
                    color: MoMoColors.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
