import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/achievement.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/project.dart';

/// Exception thrown when an API request returns a non-2xx status code.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;

  /// Raw response body.
  final String message;

  /// Field errors of a DRF 400 response, one `field: message` per line.
  String get details {
    try {
      final data = jsonDecode(message);
      if (data is Map<String, dynamic>) {
        return data.entries
            .map((entry) {
              final value = entry.value;
              return '${entry.key}: ${value is List ? value.join(', ') : value}';
            })
            .join('\n');
      }
    } on FormatException {
      // The body is not JSON (for example an HTML error page).
    }
    return '';
  }

  /// Message safe to show to users (never the raw server body).
  String get friendlyMessage {
    final base = switch (statusCode) {
      400 => 'Some fields are invalid.',
      401 => 'Your session has expired. Please log in again.',
      403 => 'You do not have permission to do this.',
      404 => 'The item no longer exists.',
      >= 500 => 'Server error. Please try again later.',
      _ => 'Request failed ($statusCode).',
    };
    final extra = statusCode == 400 ? details : '';
    return extra.isEmpty ? base : '$base\n$extra';
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// HTTP client for the MyPortfolio Django REST Framework backend.
///
/// Header keys are plain strings (not `dart:io` HttpHeaders) so the client
/// also works on Flutter Web. Reads are public; writes need a token.
class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const _json = 'application/json; charset=UTF-8';

  // ---- Projects ----

  Future<List<Project>> getProjects() =>
      _getList('/api/v1/projects/', Project.fromJson);

  Future<Project> createProject(Project project, {required String token}) =>
      _write(
        'POST',
        '/api/v1/projects/',
        project.toJson(),
        Project.fromJson,
        token: token,
      );

  Future<Project> updateProject(
    String id,
    Project project, {
    required String token,
  }) => _write(
    'PATCH',
    '/api/v1/projects/$id/',
    project.toJson(),
    Project.fromJson,
    token: token,
  );

  Future<void> deleteProject(String id, {required String token}) =>
      _delete('/api/v1/projects/$id/', token: token);

  // ---- Experiences ----

  Future<List<Experience>> getExperiences() =>
      _getList('/api/v1/experiences/', Experience.fromJson);

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) => _write(
    'POST',
    '/api/v1/experiences/',
    experience.toJson(),
    Experience.fromJson,
    token: token,
  );

  Future<Experience> updateExperience(
    String id,
    Experience experience, {
    required String token,
  }) => _write(
    'PATCH',
    '/api/v1/experiences/$id/',
    experience.toJson(),
    Experience.fromJson,
    token: token,
  );

  Future<void> deleteExperience(String id, {required String token}) =>
      _delete('/api/v1/experiences/$id/', token: token);

  // ---- Achievements ----

  Future<List<Achievement>> getAchievements() =>
      _getList('/api/v1/achievements/', Achievement.fromJson);

  Future<Achievement> createAchievement(
    Achievement achievement, {
    required String token,
  }) => _write(
    'POST',
    '/api/v1/achievements/',
    achievement.toJson(),
    Achievement.fromJson,
    token: token,
  );

  Future<Achievement> updateAchievement(
    String id,
    Achievement achievement, {
    required String token,
  }) => _write(
    'PATCH',
    '/api/v1/achievements/$id/',
    achievement.toJson(),
    Achievement.fromJson,
    token: token,
  );

  Future<void> deleteAchievement(String id, {required String token}) =>
      _delete('/api/v1/achievements/$id/', token: token);

  // ---- Authentication ----

  /// Exchanges a username and password for an API token.
  Future<String> obtainToken(String username, String password) async {
    final response = await _client.post(
      _uri('/api/v1/auth/token/'),
      headers: _headers(json: true),
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);
    final decoded = _decode(response)! as Map<String, dynamic>;
    return decoded['token']! as String;
  }

  /// Revokes [token] on the server.
  Future<void> logout({required String token}) async {
    final response = await _client.post(
      _uri('/api/v1/auth/logout/'),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  // ---- Helpers ----

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers({String? token, bool json = false}) => {
    'Accept': 'application/json',
    if (json) 'Content-Type': _json,
    if (token != null) 'Authorization': 'Token $token',
  };

  Object? _decode(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));

  Future<List<T>> _getList<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final response = await _client.get(_uri(path), headers: _headers());
    _ensureSuccess(response);
    return (_decode(response)! as List<dynamic>)
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<T> _write<T>(
    String method,
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) fromJson, {
    required String token,
  }) async {
    final request = http.Request(method, _uri(path))
      ..headers.addAll(_headers(token: token, json: true))
      ..body = jsonEncode(body);
    final response = await http.Response.fromStream(
      await _client.send(request),
    );
    _ensureSuccess(response);
    return fromJson(_decode(response)! as Map<String, dynamic>);
  }

  Future<void> _delete(String path, {required String token}) async {
    final response = await _client.delete(
      _uri(path),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw ApiException(response.statusCode, response.body);
  }
}
