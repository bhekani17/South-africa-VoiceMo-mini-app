import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';
import '../state/app_state.dart';
import '../services/api_client.dart';
import '../screens/shell/main_navigation_shell.dart';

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
        bool isChatLoading = false;
        final TextEditingController chatController = TextEditingController();
        final ScrollController scrollController = ScrollController();
        
        List<ChatMessage> messages = [
          ChatMessage(
            text: initialResponse?['advice'] ?? 'Hello, I am your MoMo AI Advisor.',
            isUser: false,
            aiData: initialResponse,
          )
        ];

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            
            void scrollToBottom() {
              Future.delayed(const Duration(milliseconds: 100), () {
                if (scrollController.hasClients) {
                  scrollController.animateTo(
                    scrollController.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                }
              });
            }

            return Container(
              height: MediaQuery.of(ctx).size.height * 0.85,
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: MoMoColors.navyBackground,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MoMoColors.yellow,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: MoMoColors.yellow.withOpacity(0.35),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.auto_awesome, color: MoMoColors.textDark, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'MoMo AI Insights',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                      ),
                      const Spacer(),
                      IconButton(icon: const Icon(Icons.close, color: MoMoColors.textSecondary), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Chat Messages List
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        if (msg.isUser) {
                          return Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12, left: 40),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: MoMoColors.yellow,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(4),
                                ),
                              ),
                              child: Text(
                                msg.text,
                                style: const TextStyle(color: MoMoColors.textDark, fontSize: 15),
                              ),
                            ),
                          );
                        } else {
                          // AI Message
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 24, right: 20),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: MoMoColors.surfaceLight,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                  bottomLeft: Radius.circular(4),
                                ),
                                border: Border.all(color: MoMoColors.borderSubtle),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (msg.aiData?['credit_impact_tag'] != null)
                                    Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: MoMoColors.yellow.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        msg.aiData!['credit_impact_tag'].toString().toUpperCase(),
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: MoMoColors.yellow, letterSpacing: 1),
                                      ),
                                    ),
                                  Text(
                                    msg.text,
                                    style: const TextStyle(fontSize: 15, height: 1.4, color: MoMoColors.textPrimary),
                                  ),
                                  if (msg.aiData?['suggested_products'] != null && (msg.aiData!['suggested_products'] as List).isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    const Text('Suggested For You', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: MoMoColors.textSecondary)),
                                    const SizedBox(height: 12),
                                    ...(msg.aiData!['suggested_products'] as List).map((product) {
                                      return GestureDetector(
                                        onTap: () {
                                          Navigator.pop(ctx);
                                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const MainNavigationShell(initialIndex: 1)));
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.only(bottom: 10),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: MoMoColors.cardNavy,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: MoMoColors.borderSubtle),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.arrow_circle_right_outlined, color: MoMoColors.yellow, size: 20),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(product['name'] ?? 'Product', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: MoMoColors.textPrimary)),
                                                    const SizedBox(height: 2),
                                                    Text(product['reason'] ?? '', style: const TextStyle(fontSize: 12, color: MoMoColors.textSecondary)),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ] else if (msg.aiData?['level_up_tips'] != null && (msg.aiData!['level_up_tips'] as List).isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    const Text('Tips', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: MoMoColors.textSecondary)),
                                    const SizedBox(height: 12),
                                    ...(msg.aiData!['level_up_tips'] as List).map((tip) {
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 8.0),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Icon(Icons.check_circle_outline, color: MoMoColors.success, size: 16),
                                            const SizedBox(width: 8),
                                            Expanded(child: Text(tip.toString(), style: const TextStyle(fontSize: 13, color: MoMoColors.textSecondary))),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),

                  // Chat Input Area
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: chatController,
                          style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Ask MoMo AI...',
                            hintStyle: const TextStyle(color: MoMoColors.textMuted),
                            filled: true,
                            fillColor: MoMoColors.surfaceLight,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          onSubmitted: (val) {
                            // Can handle enter key here if desired
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: const BoxDecoration(
                          color: MoMoColors.yellow,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: isChatLoading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: MoMoColors.textDark, strokeWidth: 2))
                            : const Icon(Icons.send, color: MoMoColors.textDark, size: 20),
                          onPressed: isChatLoading ? null : () async {
                            if (chatController.text.trim().isEmpty) return;
                            final query = chatController.text.trim();
                            chatController.clear();
                            
                            setModalState(() {
                              messages.add(ChatMessage(text: query, isUser: true));
                              isChatLoading = true;
                            });
                            scrollToBottom();

                            try {


                              List<Map<String, dynamic>> apiHistory = [];
                              for (var i = 0; i < messages.length - 1; i++) {
                                var m = messages[i];
                                apiHistory.add({
                                  'role': m.isUser ? 'user' : 'model',
                                  'text': m.text
                                });
                              }

                              final newResponse = await ApiClient.getAiCoachAdvice(
                                appState.currentUser.id, 
                                query,
                                history: apiHistory
                              );
                              
                              setModalState(() {
                                messages.add(ChatMessage(
                                  text: newResponse['advice'] ?? 'I have no advice at the moment.',
                                  isUser: false,
                                  aiData: newResponse,
                                ));
                                isChatLoading = false;
                              });
                              scrollToBottom();
                            } catch (e) {
                              setModalState(() => isChatLoading = false);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                            }
                          },
                        ),
                      ),
                    ],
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
    final informalBonus = appState.totalInformalMerchantScoreBonus;
    final totalInvested = appState.totalInvestedPortfolioValue;

    return Container(
      decoration: BoxDecoration(
        color: MoMoColors.cardNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MoMoColors.yellow.withOpacity(0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: MoMoColors.yellow.withOpacity(0.08),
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
                                  color: MoMoColors.yellow.withOpacity(0.35),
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
                        color: MoMoColors.yellow.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: MoMoColors.yellow.withOpacity(0.4)),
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
