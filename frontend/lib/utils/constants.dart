import 'package:flutter/material.dart';

/// Application-wide constants and configuration

class AppConstants {
  // API Configuration
  static const String apiBaseUrl = 'http://localhost:5000/api';
  static const String apiVersion = 'v1';
  
  // App Information
  static const String appName = 'Mediconnect';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserData = 'user_data';
  static const String keyUserRole = 'user_role';
  
  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 30);
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // Appointment Durations (in minutes)
  static const int defaultAppointmentDuration = 30;
  static const List<int> appointmentDurations = [15, 30, 45, 60];
}

/// Application color scheme
class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF2196F3);
  static const Color secondary = Color(0xFF00BCD4);
  static const Color accent = Color(0xFFFF9800);
  
  // Background Colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color cardBackground = Colors.white;
  
  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  
  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
  
  // Role Colors
  static const Color patientColor = Color(0xFF2196F3);
  static const Color doctorColor = Color(0xFF4CAF50);
  static const Color adminColor = Color(0xFFFF5722);
  static const Color alamgirColor = Color(0xFF9C27B0);
  
  // Appointment Status Colors
  static const Color appointmentPending = Color(0xFFFF9800);
  static const Color appointmentConfirmed = Color(0xFF4CAF50);
  static const Color appointmentCancelled = Color(0xFFF44336);
  static const Color appointmentCompleted = Color(0xFF9E9E9E);
}

/// User roles enumeration
enum UserRole {
  patient,
  doctor,
  admin,
  alamgir,
}

/// Appointment status enumeration
enum AppointmentStatus {
  pending,
  confirmed,
  cancelled,
  completed,
  inProgress,
}

/// Payment status enumeration
enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded,
}

/// Consultation type enumeration
enum ConsultationType {
  video,
  audio,
  chat,
}

/// Text styles
class AppTextStyles {
  static const TextStyle headline1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle headline2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle headline3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    color: AppColors.textSecondary,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.textHint,
  );
}

/// Spacing constants
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

/// Border radius constants
class AppRadius {
  static const double sm = 4.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double xl = 16.0;
  static const double xxl = 24.0;
}

