import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';

class AuthService {
  static const String _tokenKey = 'scam_sathi_auth_token';
  static const String _nameKey = 'scam_sathi_user_name';
  static const String _emailKey = 'scam_sathi_user_email';
  static const String _photoKey = 'scam_sathi_user_photo';

  static const String baseUrl = '$apiBase/api/auth';

  // Same keys as scan_history_storage.dart (cleared on logout so
  // one user's history is never shown to the next user).
  static const String _historyKey = 'scam_sathi_scan_history';
  static const String _pendingKey = 'scam_sathi_pending_scans';

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    return _authenticate('/login', {
      'email': email.trim(),
      'password': password,
    });
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String mobile = '',
  }) async {
    return _authenticate('/register', {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      if (mobile.trim().isNotEmpty) 'mobile': mobile.trim(),
    });
  }

  static Future<Map<String, dynamic>> _authenticate(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$endpoint'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected response from server.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        decoded['message']?.toString() ?? 'Authentication failed.',
      );
    }

    final token = decoded['token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('Login token was not received.');
    }

    final prefs = await SharedPreferences.getInstance();

    // A different person may be logging in on this phone:
    // remove the previous user's local history first.
    await prefs.remove(_historyKey);
    await prefs.remove(_pendingKey);

    await prefs.setString(_tokenKey, token);

    // ---- Save the user's profile details ----
    // The backend may send them inside a "user" object or at the top level.
    final Map<String, dynamic> user = decoded['user'] is Map
        ? Map<String, dynamic>.from(decoded['user'] as Map)
        : decoded;

    String pick(List<String> keys) {
      for (final k in keys) {
        final v = user[k];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      }
      return '';
    }

    final name = pick(['name', 'fullName', 'username']);
    final email = pick(['email']);
    final photo = pick([
      'photo',
      'photoUrl',
      'picture',
      'avatar',
      'profilePicture',
      'image',
    ]);

    await prefs.setString(
      _nameKey,
      name.isNotEmpty ? name : (body['name']?.toString() ?? ''),
    );
    await prefs.setString(
      _emailKey,
      email.isNotEmpty ? email : (body['email']?.toString() ?? ''),
    );
    await prefs.setString(_photoKey, photo);

    return decoded;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Asks the backend whether the saved login is still valid.
  /// true  = valid (user exists in MongoDB)
  /// false = token expired / user no longer exists -> log in again
  /// null  = could not reach the server (offline) -> keep the user logged in
  static Future<bool?> validateSession() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return false;

    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/me'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['user'] is Map) {
          final u = decoded['user'] as Map;
          final prefs = await SharedPreferences.getInstance();
          final name = u['name']?.toString().trim() ?? '';
          final email = u['email']?.toString().trim() ?? '';
          if (name.isNotEmpty) await prefs.setString(_nameKey, name);
          if (email.isNotEmpty) await prefs.setString(_emailKey, email);
        }
        return true;
      }

      if (response.statusCode == 401) return false;
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Returns the saved profile: keys 'name', 'email', 'photo'
  /// (empty string when not available).
  static Future<Map<String, String>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_nameKey) ?? '',
      'email': prefs.getString(_emailKey) ?? '',
      'photo': prefs.getString(_photoKey) ?? '',
    };
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_photoKey);
    await prefs.remove(_historyKey);
    await prefs.remove(_pendingKey);
  }
}