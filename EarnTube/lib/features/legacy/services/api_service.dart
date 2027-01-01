// dart, flutter, lib/services/api_service.dart, hits laravel sanctum api
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/video.dart';

class ApiService {
  static const String _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get isConfigured => _configuredBaseUrl.trim().isNotEmpty;

  static String get baseUrl {
    final value = _configuredBaseUrl.trim();
    if (value.isEmpty) {
      throw StateError(
        'API_BASE_URL is not configured. Run with '
        '--dart-define=API_BASE_URL=https://your-api.example/api',
      );
    }
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        uri.scheme != 'https' ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw StateError('API_BASE_URL must be an absolute HTTPS URL.');
    }
    return value.replaceFirst(RegExp(r'/+$'), '');
  }

  static String? _token;
  static void setToken(String t) => _token = t;
  static void clearToken() => _token = null;
  static bool isDemoMode = false;

  // bumped whenever any request comes back 401 so the UI can drop the user
  // to the login screen from wherever they are, not just at app launch.
  static final ValueNotifier<int> sessionExpired = ValueNotifier<int>(0);

  static Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  static Future<List<VideoModel>> fetchFeed({int page = 1, String section = 'all', String? query}) async {
    if (page < 1) throw ArgumentError.value(page, 'page', 'Must be positive.');
    if (isDemoMode) return [];
    final params = {
      'page': '$page',
      'section': section.trim().toLowerCase(),
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
    };
    final uri = Uri.parse('$baseUrl/videos').replace(queryParameters: params);
    final res = await http.get(uri, headers: _headers).timeout(
          const Duration(seconds: 30),
        );
    final body = _decodeResponse(res);
    final data = body['data'];
    if (data is! List) {
      throw const FormatException('Feed response is missing a data list.');
    }
    return _parseVideos(data, 'Feed');
  }

  static Future<void> markNotInterested(int videoId) async {
    if (videoId <= 0) {
      throw ArgumentError.value(videoId, 'videoId', 'Must be positive.');
    }
    if (isDemoMode) {
      throw StateError('This action is unavailable in demo mode.');
    }
    final res = await http
        .post(
          Uri.parse('$baseUrl/videos/$videoId/not-interested'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res, allowEmpty: true);
  }

  static Future<List<VideoModel>> fetchShorts({int page = 1}) async {
    if (page < 1) throw ArgumentError.value(page, 'page', 'Must be positive.');
    if (isDemoMode) return [];
    final res = await http
        .get(Uri.parse('$baseUrl/shorts?page=$page'), headers: _headers)
        .timeout(const Duration(seconds: 30));
    final body = _decodeResponse(res);
    final data = body['data'];
    if (data is! List) {
      throw const FormatException('Shorts response is missing a data list.');
    }
    return _parseVideos(data, 'Shorts');
  }

  static Future<Map<String, dynamic>> fetchEarnings() async {
    if (isDemoMode) return {};
    final res = await http
        .get(Uri.parse('$baseUrl/creator/earnings'), headers: _headers)
        .timeout(const Duration(seconds: 30));
    return _decodeResponse(res);
  }

  static Future<Map<String, dynamic>> fetchProfile() async {
    if (isDemoMode) {
      return {
        'name': 'Demo User',
        'username': 'demouser',
        'email': 'demouser@email.com',
        'subscriber_count': 0,
      };
    }
    final res = await http
        .get(Uri.parse('$baseUrl/me'), headers: _headers)
        .timeout(const Duration(seconds: 30));
    return _decodeResponse(res);
  }

  // multipart upload: video file + thumbnail + metadata
  static Future<void> uploadVideo({
    required File videoFile,
    required String title,
    required String description,
    bool isShort = false,
    File? thumbnail,
  }) async {
    if (isDemoMode) {
      throw StateError('Video uploads are unavailable in demo mode.');
    }
    if (!await videoFile.exists()) {
      throw ArgumentError.value(videoFile.path, 'videoFile', 'File does not exist.');
    }
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'Must not be empty.');
    }
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/videos'));
    req.headers.addAll({
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    });
    req.fields['title'] = title;
    req.fields['description'] = description;
    req.fields['is_short'] = isShort ? '1' : '0';
    req.files.add(await http.MultipartFile.fromPath('video', videoFile.path));
    if (thumbnail != null) {
      req.files.add(await http.MultipartFile.fromPath('thumbnail', thumbnail.path));
    }
    final streamed = await req.send().timeout(const Duration(minutes: 10));
    final responseBody = await streamed.stream
        .bytesToString()
        .timeout(const Duration(minutes: 2));
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      if (streamed.statusCode == 401) {
        clearToken();
        sessionExpired.value++;
      }
      throw ApiException(
        streamed.statusCode,
        _errorMessage(responseBody, streamed.statusCode),
      );
    }
  }

  static Future<String> login(String identifier, String password) async {
    isDemoMode = false;
    final res = await http
        .post(
          Uri.parse('$baseUrl/login'),
          headers: _headers,
          body: jsonEncode({
            'email': identifier,
            'username': identifier,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 30));
    final body = _decodeResponse(res, isAuthRequest: true);
    final token = body['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('Login response is missing an auth token.');
    }
    setToken(token);
    return token;
  }

  static Future<String> signup({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    isDemoMode = false;
    final res = await http
        .post(
          Uri.parse('$baseUrl/register'),
          headers: _headers,
          body: jsonEncode({
            'name': name,
            'username': username,
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 30));
    final body = _decodeResponse(res, isAuthRequest: true);
    final token = body['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('Registration response is missing an auth token.');
    }
    setToken(token);
    return token;
  }

  static Map<String, dynamic> _decodeResponse(
    http.Response response, {
    bool allowEmpty = false,
    bool isAuthRequest = false,
  }) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      // A 401 on /login or /register just means wrong credentials, not an
      // expired session — don't fire the global redirect-to-login for that,
      // the screen already shows its own error.
      if (response.statusCode == 401 && !isAuthRequest) {
        clearToken();
        sessionExpired.value++;
      }
      throw ApiException(
        response.statusCode,
        _errorMessage(response.body, response.statusCode),
      );
    }
    if (response.body.isEmpty && allowEmpty) return const {};
    final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('API response must be a JSON object.');
    }
    return decoded;
  }

  static Future<List<VideoModel>> _parseVideos(
    List<dynamic> data,
    String label,
  ) async {
    if (data.length >= 40) {
      return compute(
        _parseVideoRecords,
        {'data': data, 'label': label},
      );
    }
    return _parseVideoRecords({'data': data, 'label': label});
  }

  static String _errorMessage(String responseBody, int statusCode) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is Map<String, dynamic> && decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } on FormatException {
      // Use the status code when the server does not return JSON.
    }
    return 'Request failed ($statusCode). Please try again.';
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

List<VideoModel> _parseVideoRecords(Map<String, Object?> payload) {
  final data = payload['data'] as List<dynamic>;
  final label = payload['label'] as String;
  if (data.any((item) => item is! Map<String, dynamic>)) {
    throw FormatException('$label response contains an invalid video record.');
  }
  return data.cast<Map<String, dynamic>>().map(VideoModel.fromJson).toList();
}
