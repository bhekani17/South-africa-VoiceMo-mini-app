import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_exception.dart';
import 'api_logger.dart';

class ApiClient {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://momo-credit.pasekamabitsela22.workers.dev',
  );

  static String? _sessionToken;

  static void setSessionToken(String token) {
    _sessionToken = token;
  }

  static void clearSessionToken() {
    _sessionToken = null;
  }

  static Map<String, String> get _authHeaders => {
    'Content-Type': 'application/json',
    if (_sessionToken != null) 'Authorization': 'Bearer $_sessionToken',
  };

  static Future<Map<String, dynamic>> _handleResponse(
    http.Response response,
    ApiLogEntry entry,
    int startTime,
  ) async {
    final duration = DateTime.now().millisecondsSinceEpoch - startTime;
    Map<String, dynamic>? responseBody;
    try {
      responseBody = jsonDecode(response.body);
    } catch (_) {}

    ApiLogger.instance.completeRequest(
      entry,
      response.statusCode,
      responseBody,
      duration,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseBody ?? {};
    }
    
    try {
      final errorData = responseBody ?? {};
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error or invalid response');
    }
  }

  static Future<Map<String, dynamic>> _get(
    String path, {
    String? label,
    bool isMomoApi = false,
  }) async {
    final url = '$baseUrl$path';
    final startTime = DateTime.now().millisecondsSinceEpoch;
    final entry = ApiLogger.instance.startRequest(
      'GET',
      url,
      label: label,
      isMomoApi: isMomoApi,
    );
    
    try {
      final response = await http.get(Uri.parse(url), headers: _authHeaders);
      return await _handleResponse(response, entry, startTime);
    } catch (e) {
      ApiLogger.instance.completeRequest(
        entry,
        0,
        {'error': e.toString()},
        DateTime.now().millisecondsSinceEpoch - startTime,
      );
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> _post(
    String path, {
    Map<String, dynamic>? body,
    String? label,
    bool isMomoApi = false,
  }) async {
    final url = '$baseUrl$path';
    final startTime = DateTime.now().millisecondsSinceEpoch;
    final entry = ApiLogger.instance.startRequest(
      'POST',
      url,
      body: body,
      label: label,
      isMomoApi: isMomoApi,
    );
    
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: _authHeaders,
        body: body != null ? jsonEncode(body) : null,
      );
      return await _handleResponse(response, entry, startTime);
    } catch (e) {
      ApiLogger.instance.completeRequest(
        entry,
        0,
        {'error': e.toString()},
        DateTime.now().millisecondsSinceEpoch - startTime,
      );
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> momoSSOLogin(String msisdn) async {
    return _post(
      '/v1/auth/momo-sso',
      body: {'msisdn': msisdn},
      label: 'MoMo SSO Login',
      isMomoApi: true,
    );
  }

  static Future<Map<String, dynamic>> getUserSummary(String userId) async {
    return _get('/v1/users/$userId/summary', label: 'Get User Summary');
  }

  static Future<Map<String, dynamic>> getUserScore(String userId) async {
    return _get('/v1/users/$userId/score', label: 'Get Credit Score');
  }

  static Future<Map<String, dynamic>> getUserLoans(String userId) async {
    return _get('/v1/users/$userId/loans', label: 'Get User Loans');
  }

  static Future<Map<String, dynamic>> applyLoan(
    String userId,
    double amount, {
    String? productType,
    String? merchantPhone,
    String? merchantName,
    String? note,
  }) async {
    return _post(
      '/v1/loans/apply',
      body: {
        'user_id': userId,
        'amount': amount,
        if (productType != null) 'product_type': productType,
        if (merchantPhone != null) 'merchant_phone': merchantPhone,
        if (merchantName != null) 'merchant_name': merchantName,
        if (note != null) 'note': note,
      },
      label: 'Apply for Loan / Advance',
      isMomoApi: true,
    );
  }

  static Future<Map<String, dynamic>> repayLoan(String loanId, double amount) async {
    return _post(
      '/v1/loans/$loanId/repay',
      body: {'amount': amount},
      label: 'Repay Loan',
    );
  }

  static Future<Map<String, dynamic>> getAiAdvice(String userId) async {
    return _get('/v1/users/$userId/ai-coach', label: 'Get AI Initial Advice');
  }

  static Future<Map<String, dynamic>> getAiCoachAdvice(String userId, String message, {List<Map<String, dynamic>>? history}) async {
    if (userId.isEmpty) throw Exception('No user ID');
    return _post(
      '/v1/users/$userId/ai-coach/chat',
      body: {
        'message': message,
        'history': history ?? [],
      },
      label: 'Ask AI Coach',
    );
  }

  static Future<Map<String, dynamic>> sendMoney({
    required String userId,
    required String recipientPhone,
    required String recipientName,
    required double amount,
    String? note,
  }) async {
    return _post(
      '/v1/momo/transfer',
      body: {
        'user_id': userId,
        'recipient_phone': recipientPhone,
        'recipient_name': recipientName,
        'amount': amount,
        'note': note ?? 'Transfer to $recipientName',
      },
      label: 'MoMo Transfer',
      isMomoApi: true,
    );
  }

  static Future<Map<String, dynamic>> requestPayment({
    required String payerPhone,
    required double amount,
    String? message,
  }) async {
    return _post(
      '/v1/momo/requesttopay',
      body: {
        'payer_phone': payerPhone,
        'amount': amount,
        'message': message ?? 'MoMo Payment Request',
      },
      label: 'MoMo Request to Pay',
      isMomoApi: true,
    );
  }

  static Future<Map<String, dynamic>> getScoreBreakdown(String userId) async {
    return _get('/v1/users/$userId/score/breakdown', label: 'Get Score Breakdown');
  }

  static Future<Map<String, dynamic>> getScoreHistory(String userId, {int limit = 12}) async {
    return _get('/v1/users/$userId/score/history?limit=$limit', label: 'Get Score History');
  }

  static Future<Map<String, dynamic>> getScoreTips(String userId) async {
    return _get('/v1/users/$userId/score/tips', label: 'Get Score Tips');
  }

  static Future<Map<String, dynamic>> getLoanEligibility(String userId) async {
    return _get('/v1/users/$userId/loan-eligibility-preview', label: 'Loan Eligibility Preview');
  }

  static Future<Map<String, dynamic>> syncHistory(String userId) async {
    return _post('/v1/users/$userId/sync-history', label: 'Sync MoMo History');
  }

  static Future<Map<String, dynamic>> rolloverLoan(String loanId) async {
    return _post('/v1/loans/$loanId/rollover', label: 'Rollover Loan');
  }

  static Future<Map<String, dynamic>> claimDailyLogin(String userId) async {
    return _post('/v1/users/$userId/gamification/login', label: 'Daily Login XP');
  }

  static Future<Map<String, dynamic>> completeQuiz(String userId, {double score = 100}) async {
    return _post(
      '/v1/users/$userId/gamification/quiz',
      body: {'score': score},
      label: 'Complete Quiz',
    );
  }

  static Future<Map<String, dynamic>> submitDispute(String userId, String reason, String details) async {
    return _post(
      '/v1/support/disputes/$userId',
      body: {'reason': reason, 'details': details},
      label: 'Submit Dispute',
    );
  }
}
