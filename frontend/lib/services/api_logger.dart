import 'package:flutter/foundation.dart';

class ApiLogEntry {
  final String id;
  final DateTime timestamp;
  final String method;
  final String endpoint;
  final String label;
  final Map<String, dynamic>? requestBody;
  final bool isMomoApi;

  int? statusCode;
  Map<String, dynamic>? responseBody;
  int? durationMs;
  bool isPending;
  bool isError;

  ApiLogEntry({
    required this.id,
    required this.timestamp,
    required this.method,
    required this.endpoint,
    required this.label,
    required this.isMomoApi,
    this.requestBody,
    this.statusCode,
    this.responseBody,
    this.durationMs,
    this.isPending = true,
    this.isError = false,
  });
}

class ApiLogger extends ChangeNotifier {
  static final ApiLogger instance = ApiLogger._();
  ApiLogger._();

  final List<ApiLogEntry> entries = [];
  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  ApiLogEntry startRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    String? label,
    bool isMomoApi = false,
  }) {
    final entry = ApiLogEntry(
      id: '${DateTime.now().millisecondsSinceEpoch}_${entries.length}',
      timestamp: DateTime.now(),
      method: method,
      endpoint: endpoint,
      label: label ?? endpoint,
      requestBody: body,
      isMomoApi: isMomoApi,
      isPending: true,
    );
    entries.insert(0, entry);
    _unreadCount++;
    notifyListeners();
    return entry;
  }

  void completeRequest(
    ApiLogEntry entry,
    int statusCode,
    Map<String, dynamic>? responseBody,
    int durationMs,
  ) {
    entry.statusCode = statusCode;
    entry.responseBody = responseBody;
    entry.durationMs = durationMs;
    entry.isPending = false;
    entry.isError = statusCode == 0 || statusCode >= 400;
    notifyListeners();
  }

  void clear() {
    entries.clear();
    _unreadCount = 0;
    notifyListeners();
  }

  void markAllRead() {
    _unreadCount = 0;
    notifyListeners();
  }
}
