import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String baseUrl = 'https://momo-credit.pasekamabitsela22.workers.dev';

    static Future<Map<String, dynamic>> login(String phone, String pin) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone_number': phone, 'pin': pin}),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to login: ${response.body}');
  }

  static Future<Map<String, dynamic>> register(String fullName, String saId, String phone, String pin) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'full_name': fullName,
        'sa_id': saId,
        'phone_number': phone,
        'pin': pin
      }),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to register: ${response.body}');
  },
      body: jsonEncode({'momo_mini_app_token': 'test-token', 'phone_number': phone}),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to login');
  }

  static Future<Map<String, dynamic>> getAiAdvice(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/v1/users/$userId/ai-coach'));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to fetch AI advice');
  }

  static Future<Map<String, dynamic>> applyLoan(String userId, double amount) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/loans/apply'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId, 'amount': amount}),
    );
    if (response.statusCode == 201) return jsonDecode(response.body);
    throw Exception('Failed to apply for loan: ${response.body}');
  }

  static Future<Map<String, dynamic>> repayLoan(String loanId, double amount) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/loans/$loanId/repay'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'amount': amount}),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to repay loan: ${response.body}');
  }


  static Future<Map<String, dynamic>> getUserSummary(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/v1/users/$userId/summary'));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to fetch summary');
  }

  static Future<Map<String, dynamic>> getUserScore(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/v1/users/$userId/score'));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to fetch score');
  }

  static Future<Map<String, dynamic>> getUserLoans(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/v1/users/$userId/loans'));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to fetch loans');
  }

  static Future<Map<String, dynamic>> getAiCoachAdvice(String userId, String message) async {
    if (userId.isEmpty) throw Exception('No user ID');
    final uri = Uri.parse('$baseUrl/v1/users/$userId/ai-coach')
        .replace(queryParameters: {'q': message});
    final response = await http.get(uri);
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('AI coach failed: ${response.statusCode}');
  }
}
