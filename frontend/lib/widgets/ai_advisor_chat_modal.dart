import 'package:flutter/material.dart';
import '../theme/momo_theme.dart';
import '../state/app_state.dart';
import '../services/api_client.dart';
import '../screens/shell/main_navigation_shell.dart';
import 'ai_advisor_home_banner.dart'; // For ChatMessage

class AiAdvisorChatModal extends StatefulWidget {
  final Map<String, dynamic> initialResponse;
  final String userId;
  final AppState appState;

  const AiAdvisorChatModal({
    super.key, 
    required this.initialResponse,
    required this.userId,
    required this.appState,
  });

  @override
  State<AiAdvisorChatModal> createState() => _AiAdvisorChatModalState();
}

class _AiAdvisorChatModalState extends State<AiAdvisorChatModal> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  bool _isChatLoading = false;
  late List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = [
      ChatMessage(
        text: widget.initialResponse['advice'] ?? 'Hello, I am your MoMo AI Advisor.',
        isUser: false,
        aiData: widget.initialResponse,
      )
    ];
  }

  @override
  void dispose() {
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    if (_chatController.text.trim().isEmpty) return;
    final query = _chatController.text.trim();
    _chatController.clear();
    
    setState(() {
      _messages.add(ChatMessage(text: query, isUser: true));
      _isChatLoading = true;
    });
    _scrollToBottom();

    try {
      List<Map<String, dynamic>> apiHistory = [];
      for (var i = 0; i < _messages.length - 1; i++) {
        var m = _messages[i];
        apiHistory.add({
          'role': m.isUser ? 'user' : 'model',
          'text': m.text
        });
      }

      final newResponse = await ApiClient.getAiCoachAdvice(
        widget.userId, 
        query,
        history: apiHistory
      );
      
      if (!mounted) return;

      setState(() {
        _messages.add(ChatMessage(
          text: newResponse['advice'] ?? 'I have no advice at the moment.',
          isUser: false,
          aiData: newResponse,
        ));
        _isChatLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isChatLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold allows keyboard to push content up properly
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: MoMoColors.navyBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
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
                      child: const Icon(Icons.auto_awesome, color: MoMoColors.textDark, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'MoMo AI Insights',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: MoMoColors.textPrimary),
                    ),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.close, color: MoMoColors.textSecondary), onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
              
              // Chat Messages List
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: _messages.length + (_isChatLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length && _isChatLoading) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 24, right: 20),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: MoMoColors.cardNavy,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                              bottomLeft: Radius.circular(4),
                            ),
                            border: Border.all(color: MoMoColors.borderSubtle),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: MoMoColors.yellow),
                              ),
                              SizedBox(width: 12),
                              Text('AI is thinking...', style: TextStyle(color: MoMoColors.textSecondary, fontSize: 14)),
                            ],
                          ),
                        ),
                      );
                    }

                    final msg = _messages[index];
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
                                    color: MoMoColors.yellow.withValues(alpha: 0.15),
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
                                      Navigator.pop(context);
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
              Padding(
                padding: EdgeInsets.only(
                  left: 20, 
                  right: 20, 
                  bottom: 24,
                  top: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _chatController,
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
                        onSubmitted: (val) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: const BoxDecoration(
                        color: MoMoColors.yellow,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: MoMoColors.textDark, size: 20),
                        onPressed: _isChatLoading ? null : _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
