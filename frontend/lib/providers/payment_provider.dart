import 'package:flutter/foundation.dart';
import '../models/payment_models.dart';
import '../services/payment_service.dart';

/// Provider for managing payment-related state
class PaymentProvider with ChangeNotifier {
  final PaymentService _paymentService = PaymentService();

  // State variables
  bool _isLoading = false;
  String? _error;

  // Payment data
  Payment? _currentPayment;
  BankAccount? _currentBankAccount;
  List<Payment> _paymentHistory = [];
  List<Payment> _pendingPayments = [];
  List<Payout> _payouts = [];
  Map<String, dynamic>? _payoutSummary;

  // Pagination
  Map<String, dynamic>? _pagination;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  Payment? get currentPayment => _currentPayment;
  BankAccount? get currentBankAccount => _currentBankAccount;
  List<Payment> get paymentHistory => _paymentHistory;
  List<Payment> get pendingPayments => _pendingPayments;
  List<Payout> get payouts => _payouts;
  Map<String, dynamic>? get payoutSummary => _payoutSummary;
  Map<String, dynamic>? get pagination => _pagination;

  /// Initiate payment for an appointment
  Future<bool> initiatePayment(String appointmentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _paymentService.initiatePayment(
        appointmentId: appointmentId,
      );

      if (response['success'] == true) {
        _currentPayment = response['payment'];
        _currentBankAccount = response['bankAccount'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error initiating payment: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Upload payment proof
  Future<bool> uploadPaymentProof({
    required String paymentId,
    required String imageUrl,
    required String transactionId,
    required DateTime transactionDate,
    String? bankName,
    String? remarks,
    String? fileName,
    int? fileSize,
  }) async {
    _error = null;

    try {
      final response = await _paymentService.uploadPaymentProof(
        paymentId: paymentId,
        imageUrl: imageUrl,
        transactionId: transactionId,
        transactionDate: transactionDate,
        bankName: bankName,
        remarks: remarks,
        fileName: fileName,
        fileSize: fileSize,
      );

      if (response['success'] == true) {
        _currentPayment = response['payment'];
        notifyListeners();
        return true;
      }

      _error = response['message'];
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error uploading payment proof: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Get payment status
  Future<bool> loadPaymentStatus(String appointmentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _paymentService.getPaymentStatus(
        appointmentId: appointmentId,
      );

      if (response['success'] == true) {
        _currentPayment = response['payment'];
        _currentBankAccount = response['bankAccount'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading payment status: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load payment history
  Future<bool> loadPaymentHistory({
    String? status,
    int limit = 20,
    int page = 1,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _paymentService.getPaymentHistory(
        status: status,
        limit: limit,
        page: page,
      );

      if (response['success'] == true) {
        _paymentHistory = response['payments'];
        _pagination = response['pagination'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'];
      _paymentHistory = [];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading payment history: ${e.toString()}';
      _paymentHistory = [];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load pending payments (Admin)
  Future<bool> loadPendingPayments({
    int limit = 20,
    int page = 1,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _paymentService.getPendingPayments(
        limit: limit,
        page: page,
      );

      if (response['success'] == true) {
        _pendingPayments = response['payments'];
        _pagination = response['pagination'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'];
      _pendingPayments = [];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading pending payments: ${e.toString()}';
      _pendingPayments = [];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Verify payment (Admin)
  Future<bool> verifyPayment({
    required String paymentId,
    required bool approved,
    String? notes,
    String? rejectionReason,
  }) async {
    _error = null;

    try {
      final response = await _paymentService.verifyPayment(
        paymentId: paymentId,
        status: approved ? 'verified' : 'rejected',
        notes: notes,
        rejectionReason: rejectionReason,
      );

      if (response['success'] == true) {
        // Update payment in pending list
        final index = _pendingPayments.indexWhere((p) => p.id == paymentId);
        if (index != -1) {
          _pendingPayments[index] = response['payment'];
        }
        // Remove from pending list
        _pendingPayments.removeWhere((p) => p.id == paymentId);
        
        notifyListeners();
        return true;
      }

      _error = response['message'];
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error verifying payment: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Load doctor payouts
  Future<bool> loadDoctorPayouts({
    String? status,
    int limit = 20,
    int page = 1,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _paymentService.getDoctorPayouts(
        status: status,
        limit: limit,
        page: page,
      );

      if (response['success'] == true) {
        _payouts = response['payouts'];
        _payoutSummary = response['summary'];
        _pagination = response['pagination'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'];
      _payouts = [];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading payouts: ${e.toString()}';
      _payouts = [];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear current payment
  void clearCurrentPayment() {
    _currentPayment = null;
    _currentBankAccount = null;
    notifyListeners();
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
    _currentPayment = null;
    _currentBankAccount = null;
    _paymentHistory = [];
    _pendingPayments = [];
    _payouts = [];
    _payoutSummary = null;
    _pagination = null;
    notifyListeners();
  }
}

