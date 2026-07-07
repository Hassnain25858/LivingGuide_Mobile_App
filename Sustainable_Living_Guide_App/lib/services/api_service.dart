import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://localhost:7291/api';
  static const Duration _timeout = Duration(seconds: 15);

  // ════════════════════════════════
  //  REGISTER
  // ════════════════════════════════
  static Future<ApiResult> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
            }),
          )
          .timeout(_timeout);

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResult.success(body['message'] ?? 'Account created!');
      } else if (response.statusCode == 409) {
        return ApiResult.error('Email already registered. Please login.');
      } else {
        return ApiResult.error(body['message'] ?? 'Registration failed.');
      }
    } catch (e) {
      return ApiResult.error(_handleError(e));
    }
  }

  // ════════════════════════════════
  //  LOGIN
  // ════════════════════════════════
  static Future<ApiResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(_timeout);

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        debugPrint('🔍 LOGIN RESPONSE: ${jsonEncode(body)}');
        await _saveSession(token: body['token'], user: body['user']);
        return ApiResult.success('Welcome back!', data: body);
      } else if (response.statusCode == 401) {
        return ApiResult.error('Invalid email or password.');
      } else {
        return ApiResult.error(body['message'] ?? 'Login failed.');
      }
    } catch (e) {
      return ApiResult.error(_handleError(e));
    }
  }

  // ════════════════════════════════
  //  LOGOUT
  // ════════════════════════════════
  static Future<void> logout() async {
    try {
      final headers = await authHeaders();
      await http
          .post(Uri.parse('$baseUrl/auth/logout'), headers: headers)
          .timeout(_timeout);
    } catch (_) {}
    finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('jwt_token');
      await prefs.remove('user_data');
    }
  }

  // ════════════════════════════════
  //  GET PROFILE  — uid (String) use karta hai
  // ════════════════════════════════
  static Future<ApiResult> getProfile(String uid) async {
    try {
      final headers = await authHeaders();
      final response = await http
          .get(Uri.parse('$baseUrl/users/$uid/profile'), headers: headers)
          .timeout(_timeout);

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResult.success('Profile loaded.', data: body);
      } else {
        throw ApiException(
            body['message'] ?? 'Profile load nahi hua.', response.statusCode);
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(_handleError(e), 0);
    }
  }

  // ════════════════════════════════
  //  UPDATE PROFILE  — uid (String)
  // ════════════════════════════════
  static Future<ApiResult> updateProfile(
    String uid, {
    required String name,
    String? phone,
    String? location,
  }) async {
    try {
      final headers = await authHeaders();
      final response = await http
          .put(
            Uri.parse('$baseUrl/users/$uid/profile'),
            headers: headers,
            body: jsonEncode({
              'name': name,
              if (phone != null) 'phone': phone,
              if (location != null) 'location': location,
            }),
          )
          .timeout(_timeout);

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await _updateLocalUser(body);
        return ApiResult.success('Profile update ho gaya!', data: body);
      } else {
        throw ApiException(
            body['message'] ?? 'Update fail hua.', response.statusCode);
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(_handleError(e), 0);
    }
  }

  // ════════════════════════════════
  //  UPLOAD AVATAR  — uid (String)
  // ════════════════════════════════
  static Future<String> uploadAvatar(String uid, File imageFile) async {
    try {
      final token = await getToken();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/users/$uid/avatar'),
      );
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.files.add(
        await http.MultipartFile.fromPath('avatar', imageFile.path),
      );

      final streamed = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamed);
      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return body['avatarUrl'];
      } else {
        throw ApiException(
            body['message'] ?? 'Avatar upload fail hua.', response.statusCode);
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(_handleError(e), 0);
    }
  }

  // ════════════════════════════════
  //  CHANGE PASSWORD  — uid (String)
  // ════════════════════════════════
  static Future<void> changePassword(
    String uid, {
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final headers = await authHeaders();
      final response = await http
          .post(
            Uri.parse('$baseUrl/users/$uid/change-password'),
            headers: headers,
            body: jsonEncode({
              'currentPassword': currentPassword,
              'newPassword': newPassword,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        final body = jsonDecode(response.body);
        throw ApiException(
            body['message'] ?? 'Password change fail hua.', response.statusCode);
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(_handleError(e), 0);
    }
  }

  // ════════════════════════════════
  //  DELETE ACCOUNT  — uid (String)
  // ════════════════════════════════
  static Future<void> deleteAccount(String uid) async {
    try {
      final headers = await authHeaders();
      final response = await http
          .delete(Uri.parse('$baseUrl/users/$uid'), headers: headers)
          .timeout(_timeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        final body = jsonDecode(response.body);
        throw ApiException(
            body['message'] ?? 'Account delete fail hua.', response.statusCode);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('jwt_token');
      await prefs.remove('user_data');
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(_handleError(e), 0);
    }
  }

  // ════════════════════════════════
  //  ECO STATS  — uid (String)
  // ════════════════════════════════
  static Future<ApiResult> getEcoStats(String uid) async {
    try {
      final headers = await authHeaders();
      final response = await http
          .get(Uri.parse('$baseUrl/users/$uid/stats'), headers: headers)
          .timeout(_timeout);

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResult.success('Stats loaded.', data: body);
      } else {
        throw ApiException(
            body['message'] ?? 'Stats load nahi hui.', response.statusCode);
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(_handleError(e), 0);
    }
  }

  // ════════════════════════════════
  //  SESSION HELPERS
  // ════════════════════════════════
  static Future<void> _saveSession({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);
      await prefs.setString('user_data', jsonEncode(user));
      debugPrint('✅ Session saved — uid: ${_extractUid(user)}');
    } catch (e) {
      debugPrint('❌ Session save error: $e');
    }
  }

  static Future<void> _updateLocalUser(Map<String, dynamic> updatedUser) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(updatedUser));
    } catch (e) {
      debugPrint('Local user update error: $e');
    }
  }

  // uid extract karo — 'uid', 'Uid', 'id', 'Id' sab try karo
  static String _extractUid(Map<String, dynamic> user) {
    final raw = user['uid']
        ?? user['Uid']
        ?? user['id']
        ?? user['Id']
        ?? user['userId']
        ?? user['UserId']
        ?? '';
    return raw.toString();
  }

  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('jwt_token');
    } catch (_) {
      return null;
    }
  }

  // ════════════════════════════════════════════════════════════════════
  //  GET USER  — uid String return karta hai
  // ════════════════════════════════════════════════════════════════════
  static Future<Map<String, dynamic>?> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString('user_data');

      if (str != null && str.isNotEmpty) {
        final user = jsonDecode(str) as Map<String, dynamic>;
        final uid = _extractUid(user);
        debugPrint('✅ getUser() from cache — uid: $uid — keys: ${user.keys.toList()}');
        return user;
      }

      // Cache miss — token se fresh fetch
      debugPrint('⚠️  user_data cache miss — token se fetch karte hain');
      final token = prefs.getString('jwt_token');
      if (token == null || token.isEmpty) {
        debugPrint('❌ No token found');
        return null;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      debugPrint('🌐 /auth/me status: ${response.statusCode} body: ${response.body}');

      if (response.statusCode == 200) {
        final user = jsonDecode(response.body) as Map<String, dynamic>;
        await prefs.setString('user_data', jsonEncode(user));
        debugPrint('✅ getUser() from server — uid: ${_extractUid(user)}');
        return user;
      }

      return null;
    } catch (e) {
      debugPrint('❌ getUser() error: $e');
      return null;
    }
  }

  // uid String return karta hai (GUID)
  static Future<String?> getUserUid() async {
    final user = await getUser();
    if (user == null) return null;
    final uid = _extractUid(user);
    return uid.isEmpty ? null : uid;
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<Map<String, String>> authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ════════════════════════════════
  //  ERROR HANDLER
  // ════════════════════════════════
  static String _handleError(Object e) {
    final msg = e.toString();
    if (msg.contains('MissingPluginException')) {
      return 'Plugin error — terminal mein flutter pub get run karo.';
    }
    if (msg.contains('SocketException') || msg.contains('Failed to fetch')) {
      return 'Server se connect nahi ho saka.';
    }
    if (msg.contains('TimeoutException')) {
      return 'Timeout — dobara try karo.';
    }
    return 'Kuch ghalat hua: $msg';
  }
}

// ════════════════════════════════
//  API EXCEPTION
// ════════════════════════════════
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

// ════════════════════════════════
//  RESULT WRAPPER
// ════════════════════════════════
class ApiResult {
  final bool success;
  final String message;
  final dynamic data;

  ApiResult._({required this.success, required this.message, this.data});

  factory ApiResult.success(String msg, {dynamic data}) =>
      ApiResult._(success: true, message: msg, data: data);

  factory ApiResult.error(String msg) =>
      ApiResult._(success: false, message: msg);
}