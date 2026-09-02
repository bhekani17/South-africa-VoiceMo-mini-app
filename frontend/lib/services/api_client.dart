import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_exception.dart';

class ApiClient {
  static const String baseUrl = 'https://momo-credit.pasekamabitsela22.workers.dev';

  static Future<Map<String, dynamic>> login(String phone, String pin) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone_number': phone, 'pin': pin}),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }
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
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }
  }

  static Future<Map<String, dynamic>> getAiAdvice(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/v1/users/$userId/ai-coach'));
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }
  }

  static Future<Map<String, dynamic>> applyLoan(String userId, double amount) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/loans/apply'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId, 'amount': amount}),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }
  }

  static Future<Map<String, dynamic>> repayLoan(String loanId, double amount) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/loans/$loanId/repay'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'amount': amount}),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }
  }

  static Future<Map<String, dynamic>> getUserSummary(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/v1/users/$userId/summary'));
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }
  }

  static Future<Map<String, dynamic>> getUserScore(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/v1/users/$userId/score'));
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }
  }

  static Future<Map<String, dynamic>> getUserLoans(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/v1/users/$userId/loans'));
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }
  }

  static Future<Map<String, dynamic>> getAiCoachAdvice(String userId, String message) async {
    if (userId.isEmpty) throw Exception('No user ID');
    final uri = Uri.parse('$baseUrl/v1/users/$userId/ai-coach')
        .replace(queryParameters: {'q': message});
    final response = await http.get(uri);
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }
  }

  static Future<Map<String, dynamic>> sendMoney({
    required String userId,
    required String recipientPhone,
    required String recipientName,
    required double amount,
    String? note,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/momo/transfer'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'recipient_phone': recipientPhone,
        'recipient_name': recipientName,
        'amount': amount,
        'note': note ?? 'Transfer to $recipientName',
      }),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Transfer error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Failed to connect to MoMo Transfer API');
    }
  }

  static Future<Map<String, dynamic>> requestPayment({
    required String payerPhone,
    required double amount,
    String? message,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/momo/requesttopay'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'payer_phone': payerPhone,
        'amount': amount,
        'message': message ?? 'MoMo Payment Request',
      }),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Request to Pay error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Failed to connect to MoMo Request to Pay API');
    }
  }
}

