import 'package:flutter/foundation.dart';
import '../models/payment_models.dart';
import 'api_service.dart';

/// Payment Service for handling payment-related API calls
class PaymentService {
  final ApiService _apiService = ApiService();

  /// Initiate payment for an appointment
  Future<Map<String, dynamic>> initiatePayment({
    required String appointmentId,
  }) async {
    try {
      final response = await _apiService.post(
        '/payments/initiate',
        {
          'appointmentId': appointmentId,
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'],
          'payment': Payment.fromJson(response['data']['payment']),
          'bankAccount': BankAccount.fromJson(response['data']['bankAccount']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to initiate payment',
      };
    } catch (e) {
      debugPrint('Payment service - initiate payment error: $e');
      return {
        'success': false,
        'message': 'Error initiating payment: ${e.toString()}',
      };
    }
  }

  /// Upload payment proof
  Future<Map<String, dynamic>> uploadPaymentProof({
    required String paymentId,
    required String imageUrl,
    required String transactionId,
    required DateTime transactionDate,
    String? bankName,
    String? remarks,
    String? fileName,
    int? fileSize,
  }) async {
    try {
      final response = await _apiService.post(
        '/payments/upload-proof',
        {
          'paymentId': paymentId,
          'imageUrl': imageUrl,
          'transactionId': transactionId,
          'transactionDate': transactionDate.toIso8601String(),
          'bankName': bankName,
          'remarks': remarks,
          'fileName': fileName,
          'fileSize': fileSize,
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'],
          'payment': Payment.fromJson(response['data']['payment']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to upload payment proof',
      };
    } catch (e) {
      debugPrint('Payment service - upload proof error: $e');
      return {
        'success': false,
        'message': 'Error uploading payment proof: ${e.toString()}',
      };
    }
  }

  /// Get payment status for an appointment
  Future<Map<String, dynamic>> getPaymentStatus({
    required String appointmentId,
  }) async {
    try {
      final response = await _apiService.get(
        '/payments/status/$appointmentId',
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'payment': Payment.fromJson(response['data']['payment']),
          'bankAccount': response['data']['bankAccount'] != null
              ? BankAccount.fromJson(response['data']['bankAccount'])
              : null,
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to get payment status',
      };
    } catch (e) {
      debugPrint('Payment service - get status error: $e');
      return {
        'success': false,
        'message': 'Error getting payment status: ${e.toString()}',
      };
    }
  }

  /// Get patient payment history
  Future<Map<String, dynamic>> getPaymentHistory({
    String? status,
    int limit = 20,
    int page = 1,
  }) async {
    try {
      final queryParams = {
        'limit': limit.toString(),
        'page': page.toString(),
      };
      if (status != null) queryParams['status'] = status;

      final response = await _apiService.get(
        '/payments/patient/history',
        queryParameters: queryParams,
        includeAuth: true,
      );

      if (response['success'] == true) {
        final paymentsData = response['data']['payments'] as List;
        final payments = paymentsData.map((json) => Payment.fromJson(json)).toList();

        return {
          'success': true,
          'payments': payments,
          'pagination': response['data']['pagination'],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to get payment history',
        'payments': <Payment>[],
      };
    } catch (e) {
      debugPrint('Payment service - get history error: $e');
      return {
        'success': false,
        'message': 'Error getting payment history: ${e.toString()}',
        'payments': <Payment>[],
      };
    }
  }

  /// Get pending payments (Admin only)
  Future<Map<String, dynamic>> getPendingPayments({
    int limit = 20,
    int page = 1,
  }) async {
    try {
      final response = await _apiService.get(
        '/payments/admin/pending',
        queryParameters: {
          'limit': limit.toString(),
          'page': page.toString(),
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        final paymentsData = response['data']['payments'] as List;
        final payments = paymentsData.map((json) => Payment.fromJson(json)).toList();

        return {
          'success': true,
          'payments': payments,
          'pagination': response['data']['pagination'],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to get pending payments',
        'payments': <Payment>[],
      };
    } catch (e) {
      debugPrint('Payment service - get pending error: $e');
      return {
        'success': false,
        'message': 'Error getting pending payments: ${e.toString()}',
        'payments': <Payment>[],
      };
    }
  }

  /// Verify payment (Admin only)
  Future<Map<String, dynamic>> verifyPayment({
    required String paymentId,
    required String status,
    String? notes,
    String? rejectionReason,
  }) async {
    try {
      final response = await _apiService.put(
        '/payments/admin/$paymentId/verify',
        {
          'status': status,
          'notes': notes,
          'rejectionReason': rejectionReason,
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'],
          'payment': Payment.fromJson(response['data']['payment']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to verify payment',
      };
    } catch (e) {
      debugPrint('Payment service - verify payment error: $e');
      return {
        'success': false,
        'message': 'Error verifying payment: ${e.toString()}',
      };
    }
  }

  /// Get doctor payouts
  Future<Map<String, dynamic>> getDoctorPayouts({
    String? status,
    int limit = 20,
    int page = 1,
  }) async {
    try {
      final queryParams = {
        'limit': limit.toString(),
        'page': page.toString(),
      };
      if (status != null) queryParams['status'] = status;

      final response = await _apiService.get(
        '/payments/doctor/payouts',
        queryParameters: queryParams,
        includeAuth: true,
      );

      if (response['success'] == true) {
        final payoutsData = response['data']['payouts'] as List;
        final payouts = payoutsData.map((json) => Payout.fromJson(json)).toList();

        return {
          'success': true,
          'payouts': payouts,
          'summary': response['data']['summary'],
          'pagination': response['data']['pagination'],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to get payouts',
        'payouts': <Payout>[],
      };
    } catch (e) {
      debugPrint('Payment service - get payouts error: $e');
      return {
        'success': false,
        'message': 'Error getting payouts: ${e.toString()}',
        'payouts': <Payout>[],
      };
    }
  }

  /// Process payout (Admin only)
  Future<Map<String, dynamic>> processPayout({
    required String doctorId,
    required double amount,
    required List<String> paymentIds,
    required BankDetails bankDetails,
    String? notes,
  }) async {
    try {
      final response = await _apiService.post(
        '/payments/admin/payouts/process',
        {
          'doctorId': doctorId,
          'amount': amount,
          'paymentIds': paymentIds,
          'bankDetails': bankDetails.toJson(),
          'notes': notes,
        },
        includeAuth: true,
      );

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'],
          'payout': Payout.fromJson(response['data']['payout']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to process payout',
      };
    } catch (e) {
      debugPrint('Payment service - process payout error: $e');
      return {
        'success': false,
        'message': 'Error processing payout: ${e.toString()}',
      };
    }
  }
}

