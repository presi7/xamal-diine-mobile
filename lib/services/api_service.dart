import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class ApiService {
  static String? _token;

  static void setToken(String? token) {
    _token = token;
  }

  static Map<String, String> _getHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // Pour les endpoints qui attendent du form-urlencoded (ex: certains logins Laravel)
  static Map<String, String> _getFormHeaders() {
    final headers = {
      'Content-Type': 'application/x-www-form-urlencoded',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  static Future<dynamic> post(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: _getHeaders(),
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<dynamic> postForm(String url, Map<String, String> body) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: _getFormHeaders(),
        body: body, // encodé en application/x-www-form-urlencoded automatiquement
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<dynamic> get(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: _getHeaders(),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<dynamic> put(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: _getHeaders(),
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final body = response.body;
      if (body.isEmpty) return null;
      return jsonDecode(body);
    } else {
      // Tenter d'extraire un message clair depuis le JSON Laravel
      try {
        final parsed = response.body.isNotEmpty ? jsonDecode(response.body) : null;
        if (parsed is Map<String, dynamic>) {
          // Priorité aux messages de validation 422
          if (response.statusCode == 422 && parsed['errors'] is Map) {
            final errors = parsed['errors'] as Map;
            final firstKey = errors.keys.isNotEmpty ? errors.keys.first : null;
            final firstMsgs = firstKey != null ? errors[firstKey] : null;
            if (firstMsgs is List && firstMsgs.isNotEmpty) {
              throw Exception(firstMsgs.first.toString());
            }
          }
          // Message générique
          if (parsed['message'] is String && (parsed['message'] as String).isNotEmpty) {
            throw Exception(parsed['message']);
          }
          // Certains backends renvoient {success:false, message:'...'} avec 422/400
          if (parsed['success'] == false && parsed['message'] is String) {
            throw Exception(parsed['message']);
          }
        }
      } catch (_) {
        // ignore json parse errors
      }
      // Fallback: inclure un extrait du corps pour diagnostiquer
      final snippet = response.body.isNotEmpty
          ? response.body.substring(0, response.body.length.clamp(0, 200))
          : '';
      print('HTTP ${response.statusCode} body: $snippet');
      if (snippet.isNotEmpty) {
        throw Exception('Erreur (${response.statusCode}): $snippet');
      }
      throw Exception('Une erreur est survenue (${response.statusCode})');
    }
  }
}