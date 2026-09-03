import 'dart:io';

void main() {
  final file = File('frontend/lib/services/api_client.dart');
  var content = file.readAsStringSync();
  
  final resolved = '''  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://momo-credit.pasekamabitsela22.workers.dev',
  );''';
  
  final regex = RegExp(r'<<<<<<< HEAD\n.*?\n=======\n.*?\n>>>>>>> origin/main\n', dotAll: true);
  content = content.replaceFirst(regex, resolved + '\n');
  
  file.writeAsStringSync(content);
}
