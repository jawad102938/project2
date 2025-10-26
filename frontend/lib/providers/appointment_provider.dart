import 'package:flutter/foundation.dart';
import '../models/appointment_model.dart';
import '../services/appointment_service.dart';

/// Provider for managing appointment state
class AppointmentProvider with ChangeNotifier {
  final AppointmentService _appointmentService = AppointmentService();

  // State variables
  bool _isLoading = false;
  String? _error;

  // Doctors list
  List<DoctorProfile> _availableDoctors = [];
  int _doctorsCount = 0;

  // Current doctor and availability
  DoctorProfile? _selectedDoctor;
  List<TimeSlot> _doctorAvailability = [];

  // Patient's appointments
  List<Appointment> _upcomingAppointments = [];
  List<Appointment> _pastAppointments = [];
  Appointment? _selectedAppointment;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<DoctorProfile> get availableDoctors => _availableDoctors;
  int get doctorsCount => _doctorsCount;
  DoctorProfile? get selectedDoctor => _selectedDoctor;
  List<TimeSlot> get doctorAvailability => _doctorAvailability;
  List<Appointment> get upcomingAppointments => _upcomingAppointments;
  List<Appointment> get pastAppointments => _pastAppointments;
  Appointment? get selectedAppointment => _selectedAppointment;

  /// Fetch available doctors with optional filters
  Future<bool> fetchAvailableDoctors({
    String? specialization,
    double? minRating,
    double? maxFee,
    String? search,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _appointmentService.getAvailableDoctors(
        specialization: specialization,
        minRating: minRating,
        maxFee: maxFee,
        search: search,
      );

      if (response['success'] == true) {
        _availableDoctors = response['doctors'] ?? [];
        _doctorsCount = response['count'] ?? 0;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to fetch doctors';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error fetching doctors: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Select a doctor and fetch their availability
  Future<bool> selectDoctorAndFetchAvailability({
    required DoctorProfile doctor,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _selectedDoctor = doctor;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _appointmentService.getDoctorAvailability(
        doctorId: doctor.id,
        startDate: startDate,
        endDate: endDate,
      );

      if (response['success'] == true) {
        _doctorAvailability = response['availability'] ?? [];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to fetch availability';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error fetching availability: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear selected doctor and availability
  void clearSelectedDoctor() {
    _selectedDoctor = null;
    _doctorAvailability = [];
    notifyListeners();
  }

  /// Book an appointment
  Future<Map<String, dynamic>> bookAppointment({
    required String doctorId,
    required String timeSlotId,
    required String consultationType,
    String? notes,
    Map<String, dynamic>? symptoms,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _appointmentService.bookAppointment(
        doctorId: doctorId,
        timeSlotId: timeSlotId,
        consultationType: consultationType,
        notes: notes,
        symptoms: symptoms,
      );

      if (response['success'] == true) {
        // Refresh upcoming appointments after booking
        await fetchUpcomingAppointments();
        
        _isLoading = false;
        notifyListeners();
        return {
          'success': true,
          'appointment': response['appointment'],
          'message': response['message'],
        };
      }

      _error = response['message'] ?? 'Failed to book appointment';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': _error,
      };
    } catch (e) {
      _error = 'Error booking appointment: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': _error,
      };
    }
  }

  /// Fetch patient's upcoming appointments
  Future<bool> fetchUpcomingAppointments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _appointmentService.getUpcomingAppointments();

      if (response['success'] == true) {
        _upcomingAppointments = response['appointments'] ?? [];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to fetch appointments';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error fetching appointments: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Fetch patient's past appointments
  Future<bool> fetchPastAppointments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _appointmentService.getPastAppointments();

      if (response['success'] == true) {
        _pastAppointments = response['appointments'] ?? [];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to fetch appointments';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error fetching appointments: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Fetch appointment details
  Future<bool> fetchAppointmentDetails(String appointmentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _appointmentService.getAppointmentDetails(appointmentId);

      if (response['success'] == true) {
        _selectedAppointment = response['appointment'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to fetch appointment details';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error fetching appointment: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Cancel an appointment
  Future<bool> cancelAppointment({
    required String appointmentId,
    required String reason,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _appointmentService.cancelAppointment(
        appointmentId: appointmentId,
        reason: reason,
      );

      if (response['success'] == true) {
        // Refresh appointments after cancellation
        await fetchUpcomingAppointments();
        await fetchPastAppointments();
        
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to cancel appointment';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error cancelling appointment: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Reset all state
  void reset() {
    _isLoading = false;
    _error = null;
    _availableDoctors = [];
    _doctorsCount = 0;
    _selectedDoctor = null;
    _doctorAvailability = [];
    _upcomingAppointments = [];
    _pastAppointments = [];
    _selectedAppointment = null;
    notifyListeners();
  }
}

