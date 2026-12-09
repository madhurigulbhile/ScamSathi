import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';
import 'config.dart';

const String scanHistoryKey = 'scam_sathi_scan_history';
const String pendingScansKey = 'scam_sathi_pending_scans';

// Sent to the server when a screenshot had no readable text.
const String _noTextPlaceholder = '[no readable text]';

// Scan types: 'link', 'message', 'screenshot', 'qr'
class ScanRecord {
  final String? id;
  final String url;
  final String status;
  final String message;
  final DateTime timestamp;
  final String type;
  final String? scannedMessage;
  final int? score;
  final List<String> links;

  const ScanRecord({
    this.id,
    required this.url,
    required this.status,
    required this.message,
    required this.timestamp,
    this.type = 'link',
    this.scannedMessage,
    this.score,
    this.links = const [],
  });

  bool get _isTextType => type == 'message' || type == 'screenshot';

  // Local copy on the phone.
  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'status': status,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'type': type,
        'scannedMessage': scannedMessage,
        'score': score,
        'links': links,
      };

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    return ScanRecord(
      id: json['id'] as String?,
      url: json['url'] as String? ?? '',
      status: json['status'] as String? ?? 'error',
      message: json['message'] as String? ?? 'No message available',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      type: json['type'] as String? ?? 'link',
      scannedMessage: json['scannedMessage'] as String?,
      score: json['score'] is num ? (json['score'] as num).toInt() : null,
      links: (json['links'] as List<dynamic>?)?.whereType<String>().toList() ??
          const [],
    );
  }

  // What is sent to MongoDB.
  Map<String, dynamic> toServerJson() {
    String input;
    if (_isTextType) {
      final text = (scannedMessage ?? '').trim();
      input = text.isEmpty ? _noTextPlaceholder : text;
    } else {
      input = url.trim();
    }
    if (input.isEmpty) input = '[empty]';

    return {
      'scanType': type,
      'inputText': input,
      'status': status,
      'score': score,
      'summary': message,
      'links': links,
      'clientTimestamp': timestamp.toUtc().toIso8601String(),
    };
  }

  // What comes back from MongoDB.
  factory ScanRecord.fromServerJson(Map<String, dynamic> json) {
    final type = json['scanType'] as String? ?? 'link';
    final isText = type == 'message' || type == 'screenshot';
    final input = json['inputText'] as String? ?? '';

    final when = DateTime.tryParse(
          (json['clientTimestamp'] ?? json['createdAt'] ?? '').toString(),
        ) ??
        DateTime.now();

    return ScanRecord(
      id: json['_id']?.toString(),
      url: isText ? '' : input,
      status: json['status'] as String? ?? 'unknown',
      message: json['summary'] as String? ?? '',
      timestamp: when.toLocal(),
      type: type,
      scannedMessage: (isText && input != _noTextPlaceholder) ? input : null,
      score: json['score'] is num ? (json['score'] as num).toInt() : null,
      links: (json['links'] as List<dynamic>?)?.whereType<String>().toList() ??
          const [],
    );
  }
}

class ScanHistoryStorage {
  static const Duration _timeout = Duration(seconds: 12);

  // Records that are being uploaded right now.
  static final List<ScanRecord> _inFlight = [];
  static bool _flushing = false;

  // ---------- helpers ----------

  // Returns null when the user is not logged in.
  static Future<Map<String, String>?> _headers() async {
    final token = await AuthService.getToken();
    if (token == null || token.isEmpty) return null;
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<ScanRecord>> _readList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(key) ?? [];
    final records = <ScanRecord>[];

    for (final item in saved) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          records.add(ScanRecord.fromJson(decoded));
        }
      } catch (_) {}
    }
    return records;
  }

  static Future<void> _writeList(
    String key,
    List<ScanRecord> records, {
    int max = 100,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      key,
      records.take(max).map((r) => jsonEncode(r.toJson())).toList(),
    );
  }

  static Future<bool> _upload(
    Map<String, String> headers,
    ScanRecord record,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$apiBase/api/scan-history'),
            headers: headers,
            body: jsonEncode(record.toServerJson()),
          )
          .timeout(_timeout);
      return response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // Tries again for scans that could not be uploaded earlier.
  static Future<void> _flushPending(Map<String, String> headers) async {
    if (_flushing) return;
    _flushing = true;
    try {
      final pending = await _readList(pendingScansKey);
      if (pending.isEmpty) return;

      final stillPending = <ScanRecord>[];
      for (final record in pending) {
        final ok = await _upload(headers, record);
        if (!ok) stillPending.add(record);
      }
      await _writeList(pendingScansKey, stillPending, max: 200);
    } finally {
      _flushing = false;
    }
  }

  // Runs in the background so the result screen never waits for the network.
  static Future<void> _sync(ScanRecord record) async {
    final headers = await _headers();
    if (headers == null) return; // not logged in: stays on the phone only

    _inFlight.add(record);
    try {
      await _flushPending(headers);
      final ok = await _upload(headers, record);
      if (!ok) {
        final pending = await _readList(pendingScansKey);
        pending.insert(0, record);
        await _writeList(pendingScansKey, pending, max: 200);
      }
    } finally {
      _inFlight.remove(record);
    }
  }

  // ---------- public API (same names as before) ----------

  static Future<List<ScanRecord>> getHistory() async {
    final headers = await _headers();

    if (headers != null) {
      try {
        await _flushPending(headers);

        final response = await http
            .get(Uri.parse('$apiBase/api/scan-history'), headers: headers)
            .timeout(_timeout);

        if (response.statusCode == 200) {
          final body = jsonDecode(response.body);
          final fromServer = (body['scans'] as List<dynamic>? ?? [])
              .whereType<Map>()
              .map((m) =>
                  ScanRecord.fromServerJson(Map<String, dynamic>.from(m)))
              .toList();

          final pending = await _readList(pendingScansKey);

          final all = [..._inFlight, ...pending, ...fromServer]
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

          // Keep a local copy so history still opens when offline.
          await _writeList(scanHistoryKey, all, max: 200);
          return all;
        }
      } catch (_) {
        // Fall through to the local copy.
      }
    }

    final local = await _readList(scanHistoryKey);
    local.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return local;
  }

  static Future<void> addRecord(ScanRecord record) async {
    // 1. Save on the phone right away.
    final local = await _readList(scanHistoryKey);
    local.insert(0, record);
    await _writeList(scanHistoryKey, local);

    // 2. Upload to MongoDB in the background.
    unawaited(_sync(record));
  }

  // Returns true when everything was deleted.
  static Future<bool> clearHistory() async {
    final headers = await _headers();

    if (headers != null) {
      try {
        final response = await http
            .delete(Uri.parse('$apiBase/api/scan-history'), headers: headers)
            .timeout(_timeout);
        if (response.statusCode != 200) return false;
      } catch (_) {
        return false;
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(scanHistoryKey);
    await prefs.remove(pendingScansKey);
    return true;
  }
}