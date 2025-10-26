import 'api_service.dart';
import '../models/appointment_model.dart';

/// Service for handling appointment-related API calls
class AppointmentService {
  final ApiService _apiService = ApiService();

  /// Get list of available doctors with optional filters
  /// 
  /// Filters:
  /// - [specialization]: Filter by doctor specialization
  /// - [minRating]: Minimum rating (0-5)
  /// - [maxFee]: Maximum consultation fee
  /// - [search]: Search by name or specialization
  /// - [status]: Filter by doctor status (default: 'active')
  Future<Map<String, dynamic>> getAvailableDoctors({
    String? specialization,
    double? minRating,
    double? maxFee,
    String? search,
    String status = 'active',
  }) async {
    try {
      // Build query parameters
      final Map<String, dynamic> queryParams = {
        'status': status,
      };

      if (specialization != null && specialization.isNotEmpty) {
        queryParams['specialization'] = specialization;
      }
      if (minRating != null) {
        queryParams['minRating'] = minRating.toString();
      }
      if (maxFee != null) {
        queryParams['maxFee'] = maxFee.toString();
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      // Build query string
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
          .join('&');

      final response = await _apiService.get(
        '/appointments/available-doctors?$queryString',
        includeAuth: false, // Public endpoint
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'doctors': (response['data']['doctors'] as List)
              .map((json) => DoctorProfile.fromJson(json))
              .toList(),
          'count': response['data']['count'],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch doctors',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching doctors: ${e.toString()}',
      };
    }
  }

  /// Get a specific doctor's availability
  /// 
  /// [doctorId]: The ID of the doctor
  /// [startDate]: Optional start date for availability
  /// [endDate]: Optional end date for availability
  Future<Map<String, dynamic>> getDoctorAvailability({
    required String doctorId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      // Build query parameters
      final Map<String, dynamic> queryParams = {};
      
      if (startDate != null) {
        queryParams['startDate'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        queryParams['endDate'] = endDate.toIso8601String();
      }

      final queryString = queryParams.isEmpty
          ? ''
          : '?${queryParams.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';

      final response = await _apiService.get(
        '/appointments/doctors/$doctorId/availability$queryString',
        includeAuth: false, // Public endpoint
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'availability': (response['data']['availability'] as List)
              .map((json) => TimeSlot.fromJson(json))
              .toList(),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch availability',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching availability: ${e.toString()}',
      };
    }
  }

  /// Book an appointment
  /// 
  /// Requires authentication (patient only)
  Future<Map<String, dynamic>> bookAppointment({
    required String doctorId,
    required String timeSlotId,
    required String consultationType, // 'online' or 'home'
    String? notes,
    Map<String, dynamic>? symptoms,
  }) async {
    try {
      final response = await _apiService.post(
        '/appointments/book',
        {
          'doctorId': doctorId,
          'timeSlotId': timeSlotId,
          'consultationType': consultationType,
          if (notes != null) 'notes': notes,
          if (symptoms != null) 'symptoms': symptoms,
        },
        includeAuth: true, // Requires authentication
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'appointment': Appointment.fromJson(response['data']['appointment']),
          'message': response['message'] ?? 'Appointment booked successfully',
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to book appointment',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error booking appointment: ${e.toString()}',
      };
    }
  }

  /// Get patient's upcoming appointments
  /// 
  /// Requires authentication (patient only)
  Future<Map<String, dynamic>> getUpcomingAppointments() async {
    try {
      final response = await _apiService.get(
        '/appointments/patient/upcoming',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'appointments': (response['data']['appointments'] as List)
              .map((json) => Appointment.fromJson(json))
              .toList(),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch appointments',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching appointments: ${e.toString()}',
      };
    }
  }

  /// Get patient's past appointments
  /// 
  /// Requires authentication (patient only)
  Future<Map<String, dynamic>> getPastAppointments() async {
    try {
      final response = await _apiService.get(
        '/appointments/patient/past',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'appointments': (response['data']['appointments'] as List)
              .map((json) => Appointment.fromJson(json))
              .toList(),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch appointments',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching appointments: ${e.toString()}',
      };
    }
  }

  /// Get all patient appointments (upcoming + past)
  /// 
  /// Requires authentication (patient only)
  Future<Map<String, dynamic>> getAllAppointments() async {
    try {
      final response = await _apiService.get(
        '/appointments/patient',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'appointments': (response['data']['appointments'] as List)
              .map((json) => Appointment.fromJson(json))
              .toList(),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch appointments',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching appointments: ${e.toString()}',
      };
    }
  }

  /// Get appointment details by ID
  /// 
  /// Requires authentication
  Future<Map<String, dynamic>> getAppointmentDetails(String appointmentId) async {
    try {
      final response = await _apiService.get(
        '/appointments/$appointmentId',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'appointment': Appointment.fromJson(response['data']['appointment']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch appointment details',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching appointment: ${e.toString()}',
      };
    }
  }

  /// Cancel an appointment
  /// 
  /// Requires authentication
  /// [reason]: Reason for cancellation
  Future<Map<String, dynamic>> cancelAppointment({
    required String appointmentId,
    required String reason,
  }) async {
    try {
      final response = await _apiService.put(
        '/appointments/$appointmentId/cancel',
        {
          'reason': reason,
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'appointment': Appointment.fromJson(response['data']['appointment']),
          'message': response['message'] ?? 'Appointment cancelled successfully',
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to cancel appointment',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error cancelling appointment: ${e.toString()}',
      };
    }
  }
}

