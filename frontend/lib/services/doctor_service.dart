import 'api_service.dart';
import '../models/doctor_models.dart';
import '../models/appointment_model.dart';

/// Service for doctor-specific API calls
class DoctorService {
  final ApiService _apiService = ApiService();

  /// Get doctor dashboard statistics
  Future<Map<String, dynamic>> getDoctorDashboardStats() async {
    try {
      final response = await _apiService.get(
        '/doctor/dashboard-stats',
        includeAuth: true,
      );

      if (response['success'] == true && response['stats'] != null) {
        return {
          'success': true,
          'stats': DoctorDashboardStats.fromJson(response['stats']),
          'todaySchedule': (response['todaySchedule'] as List?)
              ?.map((a) => Appointment.fromJson(a))
              .toList() ?? [],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch dashboard stats',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching dashboard stats: ${e.toString()}',
      };
    }
  }

  /// Get doctor appointments with filters
  Future<Map<String, dynamic>> getDoctorAppointments({
    String? status,
    String? date,
    String? type,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (date != null) queryParams['date'] = date;
      if (type != null) queryParams['type'] = type;

      final queryString = queryParams.isEmpty
          ? ''
          : '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}';

      final response = await _apiService.get(
        '/doctor/appointments$queryString',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'appointments': (response['appointments'] as List?)
              ?.map((a) => Appointment.fromJson(a))
              .toList() ?? [],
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

  /// Update appointment status
  Future<Map<String, dynamic>> updateAppointmentStatus({
    required String appointmentId,
    required String status,
    String? notes,
  }) async {
    try {
      final response = await _apiService.put(
        '/doctor/appointments/$appointmentId/status',
        {
          'status': status,
          if (notes != null) 'notes': notes,
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'appointment': Appointment.fromJson(response['appointment']),
          'message': response['message'] ?? 'Status updated successfully',
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to update status',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error updating status: ${e.toString()}',
      };
    }
  }

  /// Get doctor earnings
  Future<Map<String, dynamic>> getDoctorEarnings({
    String period = 'month',
  }) async {
    try {
      final response = await _apiService.get(
        '/doctor/earnings?period=$period',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'earnings': EarningsReport.fromJson(response),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch earnings',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching earnings: ${e.toString()}',
      };
    }
  }

  /// Set doctor availability
  Future<Map<String, dynamic>> setDoctorAvailability({
    required String date,
    required List<AvailabilitySlot> slots,
  }) async {
    try {
      final response = await _apiService.post(
        '/doctor/availability',
        {
          'date': date,
          'action': 'create',
          'slots': slots.map((s) => s.toJson()).toList(),
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'count': response['count'] ?? 0,
          'message': response['message'] ?? 'Availability set successfully',
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to set availability',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error setting availability: ${e.toString()}',
      };
    }
  }

  /// Delete availability slots
  Future<Map<String, dynamic>> deleteAvailability({
    required String date,
  }) async {
    try {
      final response = await _apiService.post(
        '/doctor/availability',
        {
          'date': date,
          'action': 'delete',
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Slots deleted successfully',
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to delete slots',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error deleting slots: ${e.toString()}',
      };
    }
  }

  /// Create prescription
  Future<Map<String, dynamic>> createPrescription({
    required String patientId,
    String? appointmentId,
    required String diagnosis,
    required List<Medication> medications,
    List<String>? labTests,
    String? notes,
    DateTime? followUpDate,
    String? digitalSignature,
  }) async {
    try {
      final response = await _apiService.post(
        '/doctor/prescriptions',
        {
          'patientId': patientId,
          if (appointmentId != null) 'appointmentId': appointmentId,
          'diagnosis': diagnosis,
          'medications': medications.map((m) => m.toJson()).toList(),
          if (labTests != null) 'labTests': labTests,
          if (notes != null) 'notes': notes,
          if (followUpDate != null) 'followUpDate': followUpDate.toIso8601String(),
          if (digitalSignature != null) 'digitalSignature': digitalSignature,
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'prescription': Prescription.fromJson(response['prescription']),
          'message': response['message'] ?? 'Prescription created successfully',
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to create prescription',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error creating prescription: ${e.toString()}',
      };
    }
  }

  /// Get patient prescriptions
  Future<Map<String, dynamic>> getPatientPrescriptions({
    required String patientId,
  }) async {
    try {
      final response = await _apiService.get(
        '/doctor/patients/$patientId/prescriptions',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'prescriptions': (response['prescriptions'] as List?)
              ?.map((p) => Prescription.fromJson(p))
              .toList() ?? [],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch prescriptions',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching prescriptions: ${e.toString()}',
      };
    }
  }

  /// Get all doctor prescriptions
  Future<Map<String, dynamic>> getDoctorPrescriptions({
    String? status,
    int limit = 50,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      queryParams['limit'] = limit.toString();

      final queryString = queryParams.isEmpty
          ? ''
          : '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}';

      final response = await _apiService.get(
        '/doctor/prescriptions$queryString',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'prescriptions': (response['prescriptions'] as List?)
              ?.map((p) => Prescription.fromJson(p))
              .toList() ?? [],
          'count': response['count'] ?? 0,
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch prescriptions',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching prescriptions: ${e.toString()}',
      };
    }
  }

  /// Get patient medical history
  Future<Map<String, dynamic>> getPatientMedicalHistory({
    required String patientId,
  }) async {
    try {
      final response = await _apiService.get(
        '/doctor/patients/$patientId/medical-history',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'medicalRecord': PatientMedicalRecord.fromJson(response),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to fetch medical history',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching medical history: ${e.toString()}',
      };
    }
  }
}

