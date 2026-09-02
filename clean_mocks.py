import re

with open('frontend/lib/state/app_state.dart', 'r') as f:
    content = f.read()

# Remove the private generator methods
patterns_to_remove = [
    r"List<ScoreFactor> _generateDefaultFactors\(\) \{.*?(?=  List<ScoreHistoryPoint> _generateDefaultHistory\(\) \{)",
    r"List<ScoreHistoryPoint> _generateDefaultHistory\(\) \{.*?(?=  List<SimulatorAction> _generateDefaultSimulatorActions\(\) \{)",
    r"List<SimulatorAction> _generateDefaultSimulatorActions\(\) \{.*?(?=  void _generateDefaultTransactions\(\) \{)",
    r"void _generateDefaultTransactions\(\) \{.*?(?=  void _initAiAdvisorDefaults\(\) \{)",
    r"void _initAiAdvisorDefaults\(\) \{.*?(?=  void _initCreditPurchaseDefaults\(\) \{)",
    r"void _initCreditPurchaseDefaults\(\) \{.*?\n  \}\n"
]

for p in patterns_to_remove:
    content = re.sub(p, "", content, flags=re.DOTALL)

with open('frontend/lib/state/app_state.dart', 'w') as f:
    f.write(content)
