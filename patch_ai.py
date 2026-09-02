import re

with open('frontend/lib/state/app_state.dart', 'r') as f:
    content = f.read()

new_method = """  Future<void> sendAiAdvisorPrompt(String userText) async {
    if (userText.trim().isEmpty) return;

    // 1. Add User Message
    _aiChatHistory.add(
      AiAdvisorChatTurn(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        text: userText,
        isFromAi: false,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();

    try {
      final aiData = await ApiClient.getAiAdvice(_currentUser.id);
      final coachMessage = aiData['ai_coach']['coach_message'] ?? 'Keep building your credit!';
      final tipsDynamic = aiData['ai_coach']['level_up_tips'] as List<dynamic>? ?? [];
      final tips = tipsDynamic.map((e) => e.toString()).toList();

      _aiChatHistory.add(
        AiAdvisorChatTurn(
          id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
          text: coachMessage,
          isFromAi: true,
          timestamp: DateTime.now(),
          actionSuggestions: tips,
          creditImpactTag: 'Powered by Gemini AI 🚀',
        ),
      );
    } catch (e) {
      _aiChatHistory.add(
        AiAdvisorChatTurn(
          id: 'ai_error_${DateTime.now().millisecondsSinceEpoch}',
          text: 'Oops, I am having trouble connecting to the MoMo Cloud APIs right now.',
          isFromAi: true,
          timestamp: DateTime.now(),
        ),
      );
    }
    notifyListeners();
  }"""

# Use regex to find the method and replace it
# The method starts with `void sendAiAdvisorPrompt(String userText) {` and ends before `void _initCreditPurchaseDefaults() {`
pattern = r"void sendAiAdvisorPrompt\(String userText\) \{.*?(?=  void _initCreditPurchaseDefaults\(\) \{)"
content = re.sub(pattern, new_method + "\n\n", content, flags=re.DOTALL)

with open('frontend/lib/state/app_state.dart', 'w') as f:
    f.write(content)
