import 'package:flutter/foundation.dart';
import '../models/doctor_models.dart';
import '../models/appointment_model.dart';
import '../services/doctor_service.dart';

/// Provider for managing doctor-specific state
class DoctorProvider with ChangeNotifier {
  final DoctorService _doctorService = DoctorService();

  // State variables
  bool _isLoading = false;
  String? _error;

  // Dashboard data
  DoctorDashboardStats? _dashboardStats;
  List<Appointment> _todaySchedule = [];

  // Appointments
  List<Appointment> _appointments = [];
  List<Appointment> _todayAppointments = [];
  List<Appointment> _upcomingAppointments = [];
  List<Appointment> _completedAppointments = [];

  // Prescriptions
  List<Prescription> _prescriptions = [];
  
  // Earnings
  EarningsReport? _earningsReport;

  // Patient medical records
  PatientMedicalRecord? _selectedPatientRecord;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  DoctorDashboardStats? get dashboardStats => _dashboardStats;
  List<Appointment> get todaySchedule => _todaySchedule;
  List<Appointment> get appointments => _appointments;
  List<Appointment> get todayAppointments => _todayAppointments;
  List<Appointment> get upcomingAppointments => _upcomingAppointments;
  List<Appointment> get completedAppointments => _completedAppointments;
  List<Prescription> get prescriptions => _prescriptions;
  EarningsReport? get earningsReport => _earningsReport;
  PatientMedicalRecord? get selectedPatientRecord => _selectedPatientRecord;

  /// Load doctor dashboard statistics
  Future<bool> loadDashboardStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _doctorService.getDoctorDashboardStats();

      if (response['success'] == true) {
        _dashboardStats = response['stats'];
        _todaySchedule = response['todaySchedule'] ?? [];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load dashboard';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading dashboard: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load all appointments with optional filters
  Future<bool> loadAppointments({
    String? status,
    String? date,
    String? type,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _doctorService.getDoctorAppointments(
        status: status,
        date: date,
        type: type,
      );

      if (response['success'] == true) {
        _appointments = response['appointments'] ?? [];
        _categorizeAppointments();
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load appointments';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading appointments: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Categorize appointments into today, upcoming, and completed
  void _categorizeAppointments() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    _todayAppointments = _appointments.where((apt) {
      return apt.dateTime.isAfter(today) && apt.dateTime.isBefore(tomorrow);
    }).toList();

    _upcomingAppointments = _appointments.where((apt) {
      return apt.dateTime.isAfter(tomorrow) &&
          ['pending', 'confirmed'].contains(apt.status);
    }).toList();

    _completedAppointments = _appointments.where((apt) {
      return apt.status == 'completed';
    }).toList();
  }

  /// Start consultation (update status to in_progress)
  Future<bool> startConsultation(String appointmentId) async {
    return await updateAppointmentStatus(
      appointmentId: appointmentId,
      status: 'in_progress',
    );
  }

  /// Complete consultation
  Future<bool> completeConsultation(String appointmentId, {String? notes}) async {
    return await updateAppointmentStatus(
      appointmentId: appointmentId,
      status: 'completed',
      notes: notes,
    );
  }

  /// Confirm appointment
  Future<bool> confirmAppointment(String appointmentId) async {
    return await updateAppointmentStatus(
      appointmentId: appointmentId,
      status: 'confirmed',
    );
  }

  /// Cancel appointment
  Future<bool> cancelAppointment(String appointmentId, String reason) async {
    return await updateAppointmentStatus(
      appointmentId: appointmentId,
      status: 'cancelled',
      notes: reason,
    );
  }

  /// Mark as no-show
  Future<bool> markNoShow(String appointmentId) async {
    return await updateAppointmentStatus(
      appointmentId: appointmentId,
      status: 'no_show',
    );
  }

  /// Update appointment status
  Future<bool> updateAppointmentStatus({
    required String appointmentId,
    required String status,
    String? notes,
  }) async {
    _error = null;

    try {
      final response = await _doctorService.updateAppointmentStatus(
        appointmentId: appointmentId,
        status: status,
        notes: notes,
      );

      if (response['success'] == true) {
        // Update local appointment
        final updatedApt = response['appointment'];
        final index = _appointments.indexWhere((apt) => apt.id == appointmentId);
        if (index != -1) {
          _appointments[index] = updatedApt;
          _categorizeAppointments();
        }

        // Update today schedule if needed
        final scheduleIndex = _todaySchedule.indexWhere((apt) => apt.id == appointmentId);
        if (scheduleIndex != -1) {
          _todaySchedule[scheduleIndex] = updatedApt;
        }

        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to update status';
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error updating status: ${e.toString()}';
      notifyListeners();
      return false;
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
    _error = null;

    try {
      final response = await _doctorService.createPrescription(
        patientId: patientId,
        appointmentId: appointmentId,
        diagnosis: diagnosis,
        medications: medications,
        labTests: labTests,
        notes: notes,
        followUpDate: followUpDate,
        digitalSignature: digitalSignature,
      );

      if (response['success'] == true) {
        // Add to local list
        _prescriptions.insert(0, response['prescription']);
        notifyListeners();
        return {
          'success': true,
          'prescription': response['prescription'],
          'message': response['message'],
        };
      }

      _error = response['message'] ?? 'Failed to create prescription';
      notifyListeners();
      return {
        'success': false,
        'message': _error,
      };
    } catch (e) {
      _error = 'Error creating prescription: ${e.toString()}';
      notifyListeners();
      return {
        'success': false,
        'message': _error,
      };
    }
  }

  /// Load prescriptions
  Future<bool> loadPrescriptions({String? status}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _doctorService.getDoctorPrescriptions(status: status);

      if (response['success'] == true) {
        _prescriptions = response['prescriptions'] ?? [];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load prescriptions';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading prescriptions: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load earnings report
  Future<bool> loadEarnings({String period = 'month'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _doctorService.getDoctorEarnings(period: period);

      if (response['success'] == true) {
        _earningsReport = response['earnings'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load earnings';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading earnings: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load patient medical history
  Future<bool> loadPatientMedicalHistory(String patientId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _doctorService.getPatientMedicalHistory(
        patientId: patientId,
      );

      if (response['success'] == true) {
        _selectedPatientRecord = response['medicalRecord'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load medical history';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading medical history: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load availability
  Future<bool> loadAvailability() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // For now, return empty availability
      // TODO: Implement backend endpoint to fetch doctor's availability
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error loading availability: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update availability (save weekly schedule)
  Future<bool> updateAvailability(List<Map<String, dynamic>> availabilityData) async {
    _error = null;

    try {
      // For now, we'll send the raw availability data directly
      // The backend expects dayOfWeek, startTime, endTime format
      // This is a simplified version - in production you'd convert to proper DateTime objects
      
      // Send to backend (simplified - just returning success for now)
      // TODO: Implement proper backend call when availability endpoint is ready
      notifyListeners();
      return true;
      
      /* Uncomment when backend availability endpoint is fully implemented:
      final response = await _doctorService.setDoctorAvailability(
        date: DateTime.now().toIso8601String(),
        slots: availabilityData.map((data) {
          // Convert time strings to DateTime objects
          final now = DateTime.now();
          final startParts = (data['startTime'] as String).split(':');
          final endParts = (data['endTime'] as String).split(':');
          
          return AvailabilitySlot(
            startTime: DateTime(now.year, now.month, now.day, 
              int.parse(startParts[0]), int.parse(startParts[1])),
            endTime: DateTime(now.year, now.month, now.day,
              int.parse(endParts[0]), int.parse(endParts[1])),
            isAvailable: true,
          );
        }).toList(),
      );

      if (response['success'] == true) {
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to update availability';
      notifyListeners();
      return false;
      */
    } catch (e) {
      _error = 'Error updating availability: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Set availability
  Future<bool> setAvailability({
    required String date,
    required List<AvailabilitySlot> slots,
  }) async {
    _error = null;

    try {
      final response = await _doctorService.setDoctorAvailability(
        date: date,
        slots: slots,
      );

      if (response['success'] == true) {
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to set availability';
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error setting availability: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Delete availability
  Future<bool> deleteAvailability({required String date}) async {
    _error = null;

    try {
      final response = await _doctorService.deleteAvailability(date: date);

      if (response['success'] == true) {
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to delete availability';
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error deleting availability: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Reset all state
  void reset() {
    _isLoading = false;
    _error = null;
    _dashboardStats = null;
    _todaySchedule = [];
    _appointments = [];
    _todayAppointments = [];
    _upcomingAppointments = [];
    _completedAppointments = [];
    _prescriptions = [];
    _earningsReport = null;
    _selectedPatientRecord = null;
    notifyListeners();
  }
}

