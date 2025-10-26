import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'storage_service.dart';
import '../utils/constants.dart';

/// Authentication service for managing user authentication
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  /// Register a new patient
  Future<Map<String, dynamic>> registerPatient({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required DateTime dateOfBirth,
    required String gender,
    String? bloodGroup,
    Map<String, dynamic>? address,
    Map<String, dynamic>? emergencyContact,
  }) async {
    try {
      final response = await _apiService.post('/auth/register/patient', {
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'gender': gender,
        if (bloodGroup != null) 'bloodGroup': bloodGroup,
        if (address != null) 'address': address,
        if (emergencyContact != null) 'emergencyContact': emergencyContact,
      }, includeAuth: false);

      if (response['success']) {
        // Save auth data
        final authResponse = AuthResponse.fromJson(response['data']);
        await _saveAuthData(authResponse);
        return {'success': true, 'data': authResponse};
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'error': 'Registration failed: ${e.toString()}'
      };
    }
  }

  /// Register a new doctor
  Future<Map<String, dynamic>> registerDoctor({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String specialization,
    required List<Map<String, dynamic>> qualifications,
    required String licenseNumber,
    required int experience,
    required double onlineConsultationFee,
    required double homeVisitFee,
    String? bio,
    List<String>? languages,
  }) async {
    try {
      final response = await _apiService.post('/auth/register/doctor', {
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'specialization': specialization,
        'qualifications': qualifications,
        'licenseNumber': licenseNumber,
        'experience': experience,
        'onlineConsultationFee': onlineConsultationFee,
        'homeVisitFee': homeVisitFee,
        if (bio != null) 'bio': bio,
        if (languages != null) 'languages': languages,
      }, includeAuth: false);

      if (response['success']) {
        // Save auth data
        final authResponse = AuthResponse.fromJson(response['data']);
        await _saveAuthData(authResponse);
        return {'success': true, 'data': authResponse};
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'error': 'Registration failed: ${e.toString()}'
      };
    }
  }

  /// Login user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post('/auth/login', {
        'email': email,
        'password': password,
      }, includeAuth: false);

      if (response['success'] == true && response['data'] != null) {
        try {
          // Save auth data
          final authResponse = AuthResponse.fromJson(response['data']);
          await _saveAuthData(authResponse);
          return {'success': true, 'data': authResponse};
        } catch (parseError) {
          debugPrint('Error parsing auth response: $parseError');
          debugPrint('Response data: ${response['data']}');
          return {
            'success': false,
            'error': 'Invalid response format: ${parseError.toString()}'
          };
        }
      }

      // Return the error from backend
      return {
        'success': false,
        'error': response['message'] ?? response['error'] ?? 'Login failed'
      };
    } catch (e) {
      debugPrint('Login error: $e');
      return {
        'success': false,
        'error': 'Login failed: ${e.toString()}'
      };
    }
  }

  /// Logout user
  Future<Map<String, dynamic>> logout() async {
    try {
      // Call logout endpoint (optional, since JWT is stateless)
      await _apiService.post('/auth/logout', {});

      // Clear local data
      await _clearAuthData();

      return {'success': true, 'message': 'Logged out successfully'};
    } catch (e) {
      // Even if API call fails, clear local data
      await _clearAuthData();
      return {'success': true, 'message': 'Logged out locally'};
    }
  }

  /// Get current user
  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _apiService.get('/auth/me');

      if (response['success']) {
        final userData = response['data']['user'];
        final role = userData['role'] as String?;
        
        User user;
        switch (role?.toLowerCase()) {
          case 'patient':
            user = PatientUser.fromJson(userData);
            break;
          case 'doctor':
            user = DoctorUser.fromJson(userData);
            break;
          default:
            user = User.fromJson(userData);
        }

        // Update stored user data
        await _storageService.setObject(AppConstants.keyUserData, user.toJson());

        return {'success': true, 'data': user};
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to get user: ${e.toString()}'
      };
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _storageService.getString(AppConstants.keyAccessToken);
    return token != null && token.isNotEmpty;
  }

  /// Get stored token
  Future<String?> getToken() async {
    return await _storageService.getString(AppConstants.keyAccessToken);
  }

  /// Get stored user data
  Future<User?> getStoredUser() async {
    final userData = await _storageService.getObject(AppConstants.keyUserData);
    if (userData == null) return null;

    final role = userData['role'] as String?;
    switch (role?.toLowerCase()) {
      case 'patient':
        return PatientUser.fromJson(userData);
      case 'doctor':
        return DoctorUser.fromJson(userData);
      default:
        return User.fromJson(userData);
    }
  }

  /// Save authentication data
  Future<void> _saveAuthData(AuthResponse authResponse) async {
    await _storageService.setString(AppConstants.keyAccessToken, authResponse.token);
    await _storageService.setString(AppConstants.keyUserRole, authResponse.user.role.name);
    await _storageService.setObject(AppConstants.keyUserData, authResponse.user.toJson());
    
    // Set token in API service
    _apiService.setToken(authResponse.token);
  }

  /// Clear authentication data
  Future<void> _clearAuthData() async {
    await _storageService.remove(AppConstants.keyAccessToken);
    await _storageService.remove(AppConstants.keyUserRole);
    await _storageService.remove(AppConstants.keyUserData);
    
    // Clear token from API service
    _apiService.setToken(null);
  }

  /// Initialize auth service (call on app startup)
  Future<void> init() async {
    // Load token into API service if available
    final token = await getToken();
    if (token != null) {
      _apiService.setToken(token);
    }
  }
}

