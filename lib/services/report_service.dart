import 'dart:convert';

import 'package:http/http.dart' as http;

import '../auth_service.dart';
import '../config.dart';

class ReportException implements Exception {
  final String code;
  final String message;
  ReportException(this.code, this.message);
}

class ReportCheckResult {
  final int total;
  final Map<String, int> categories;
  final DateTime? lastReportedAt;

  const ReportCheckResult({
    required this.total,
    required this.categories,
    this.lastReportedAt,
  });

  factory ReportCheckResult.fromJson(Map<String, dynamic> json) {
    final cats = <String, int>{};
    (json['categories'] as Map<String, dynamic>? ?? {}).forEach((k, v) {
      cats[k] = (v as num).toInt();
    });
    return ReportCheckResult(
      total: (json['total'] as num?)?.toInt() ?? 0,
      categories: cats,
      lastReportedAt: DateTime.tryParse(json['lastReportedAt'] as String? ?? ''),
    );
  }
}

class ReportService {
  static Never _fail(http.Response res) {
    String code = 'server_error';
    String message = 'Request failed';
    try {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      code = body['code'] as String? ?? code;
      message = body['error'] as String? ?? message;
    } catch (_) {}
    throw ReportException(code, message);
  }

  static Future<ReportCheckResult> check(String type, String value) async {
    final uri = Uri.parse('$apiBase/api/reports/check')
        .replace(queryParameters: {'type': type, 'value': value});
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) _fail(res);
    return ReportCheckResult.fromJson(jsonDecode(res.body));
  }

  static Future<void> submit({
    required String type,
    required String value,
    required String category,
    String note = '',
    String? token, // optional: if null, the saved login token is used
  }) async {
    // The report is linked to the logged-in user in MongoDB.
    final authToken = token ?? await AuthService.getToken();

    final res = await http
        .post(
          Uri.parse('$apiBase/api/reports'),
          headers: {
            'Content-Type': 'application/json',
            if (authToken != null && authToken.isNotEmpty)
              'Authorization': 'Bearer $authToken',
          },
          body: jsonEncode({
            'type': type,
            'value': value,
            'category': category,
            'note': note,
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 201) _fail(res);
  }
}