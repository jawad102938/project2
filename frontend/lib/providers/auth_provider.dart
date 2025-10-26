import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

/// Authentication state management provider
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoggedIn => _isAuthenticated;  // Alias for isAuthenticated
  bool get isLoading => _isLoading;
  String? get error => _error;
  UserRole? get userRole => _user?.role;

  /// Initialize auth provider (load saved user data)
  Future<void> init() async {
    _setLoading(true);
    try {
      await _authService.init();
      
      final isLoggedIn = await _authService.isLoggedIn();
      if (isLoggedIn) {
        // Try to get current user from API
        final response = await _authService.getCurrentUser();
        if (response['success']) {
          _user = response['data'] as User;
          _isAuthenticated = true;
          _error = null;
        } else {
          // If API call fails, try to load from storage
          _user = await _authService.getStoredUser();
          _isAuthenticated = _user != null;
        }
      }
    } catch (e) {
      _error = e.toString();
      _isAuthenticated = false;
    } finally {
      _setLoading(false);
    }
  }

  /// Register patient
  Future<bool> registerPatient({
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
    _setLoading(true);
    _clearError();

    try {
      final response = await _authService.registerPatient(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        dateOfBirth: dateOfBirth,
        gender: gender,
        bloodGroup: bloodGroup,
        address: address,
        emergencyContact: emergencyContact,
      );

      if (response['success']) {
        final authResponse = response['data'] as AuthResponse;
        _user = authResponse.user;
        _isAuthenticated = true;
        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ?? 'Registration failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Register doctor
  Future<bool> registerDoctor({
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
    _setLoading(true);
    _clearError();

    try {
      final response = await _authService.registerDoctor(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        specialization: specialization,
        qualifications: qualifications,
        licenseNumber: licenseNumber,
        experience: experience,
        onlineConsultationFee: onlineConsultationFee,
        homeVisitFee: homeVisitFee,
        bio: bio,
        languages: languages,
      );

      if (response['success']) {
        final authResponse = response['data'] as AuthResponse;
        _user = authResponse.user;
        _isAuthenticated = true;
        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ?? 'Registration failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Login user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );

      if (response['success']) {
        final authResponse = response['data'] as AuthResponse;
        _user = authResponse.user;
        _isAuthenticated = true;
        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = response['error'] ?? 'Login failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout user
  Future<void> logout() async {
    _setLoading(true);
    
    try {
      await _authService.logout();
      _user = null;
      _isAuthenticated = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh user data
  Future<void> refreshUser() async {
    if (!_isAuthenticated) return;

    try {
      final response = await _authService.getCurrentUser();
      if (response['success']) {
        _user = response['data'] as User;
        notifyListeners();
      }
    } catch (e) {
      // Silently fail, keep existing user data
    }
  }

  /// Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Clear error
  void _clearError() {
    _error = null;
  }

  /// Clear error manually
  void clearError() {
    _clearError();
    notifyListeners();
  }
}

