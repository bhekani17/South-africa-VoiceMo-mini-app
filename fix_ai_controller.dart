import 'dart:io';

void main() {
  final file = File('backend/src/controllers/aiCoachController.js');
  var content = file.readAsStringSync();
  
  content = content.replaceAll(
    'Return JSON: { "advice": "string", "credit_impact_tag": "string (e.g. \\\'Score Booster\\\', \\\'Debt Alert\\\', \\\'Savings Tip\\\')", "level_up_tips": ["Tip 1", "Tip 2", "Tip 3"] }`;',
    'Return JSON: { "advice": "string", "credit_impact_tag": "string", "suggested_products": [{"name": "string (MUST EXACTLY MATCH ONE OF: Spaza Shop Credit, Airtime Advance, Data Advance, JUMO QwikLoan, Shoprite, PayJustNow, Lula (SME Finance), TymeBank, M-KOPA, Pineapple Insurance, FinChoice)", "reason": "string (why they need it)"}] }`;'
  );
  
  file.writeAsStringSync(content);
}
