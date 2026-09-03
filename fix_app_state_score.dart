import 'dart:io';

void main() {
  final file = File('frontend/lib/state/app_state.dart');
  var content = file.readAsStringSync();
  
  content = content.replaceAll(
    'baseCreditScore: baseScore,',
    'baseCreditScore: 1000, // FIXED TO MAX SCORE FOR HACKATHON'
  );
  
  file.writeAsStringSync(content);
}
