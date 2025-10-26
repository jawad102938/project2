import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

/// API Service for handling all HTTP requests to the backend
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final String baseUrl = AppConstants.apiBaseUrl;
  String? _accessToken;

  /// Set authentication token
  void setToken(String? token) {
    _accessToken = token;
  }

  /// Get authentication token
  String? getToken() => _accessToken;

  /// Build headers for requests
  Map<String, String> _getHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }

    return headers;
  }

  /// Handle API response
  Map<String, dynamic> _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    
    // Try to decode response body
    dynamic body;
    try {
      body = json.decode(response.body);
    } catch (e) {
      body = {'message': response.body};
    }

    // If backend already returns a structured response with 'success', use it directly
    if (body is Map<String, dynamic> && body.containsKey('success')) {
      return body;
    }

    // Otherwise, wrap the response
    if (statusCode >= 200 && statusCode < 300) {
      return {
        'success': true,
        'data': body,
        'statusCode': statusCode,
      };
    } else {
      return {
        'success': false,
        'error': body['message'] ?? body['error'] ?? 'Unknown error occurred',
        'statusCode': statusCode,
      };
    }
  }

  /// GET request
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParameters,
    bool includeAuth = true,
  }) async {
    try {
      Uri uri = Uri.parse('$baseUrl$endpoint');
      if (queryParameters != null) {
        uri = uri.replace(queryParameters: queryParameters);
      }

      final response = await http
          .get(uri, headers: _getHeaders(includeAuth: includeAuth))
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'error': 'Connection error: ${e.toString()}',
      };
    }
  }

  /// POST request
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data, {
    bool includeAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http
          .post(
            uri,
            headers: _getHeaders(includeAuth: includeAuth),
            body: json.encode(data),
          )
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'error': 'Connection error: ${e.toString()}',
      };
    }
  }

  /// PUT request
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> data, {
    bool includeAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http
          .put(
            uri,
            headers: _getHeaders(includeAuth: includeAuth),
            body: json.encode(data),
          )
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'error': 'Connection error: ${e.toString()}',
      };
    }
  }

  /// PATCH request
  Future<Map<String, dynamic>> patch(
    String endpoint,
    Map<String, dynamic> data, {
    bool includeAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http
          .patch(
            uri,
            headers: _getHeaders(includeAuth: includeAuth),
            body: json.encode(data),
          )
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'error': 'Connection error: ${e.toString()}',
      };
    }
  }

  /// DELETE request
  Future<Map<String, dynamic>> delete(
    String endpoint, {
    bool includeAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http
          .delete(uri, headers: _getHeaders(includeAuth: includeAuth))
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'error': 'Connection error: ${e.toString()}',
      };
    }
  }

  /// Health check endpoint
  Future<Map<String, dynamic>> healthCheck() async {
    return await get('/health', includeAuth: false);
  }
}

