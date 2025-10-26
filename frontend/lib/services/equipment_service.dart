import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/equipment_models.dart';

class EquipmentService {
  final ApiService _apiService;

  EquipmentService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

  /// Gets the equipment catalog with optional filters
  Future<Map<String, dynamic>> getEquipmentCatalog({
    EquipmentCategory? category,
    String? search,
    double? minPrice,
    double? maxPrice,
    bool? available,
    String sortBy = 'name',
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        'sortBy': sortBy,
      };

      if (category != null) {
        queryParams['category'] = category.toString().split('.').last;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (minPrice != null) {
        queryParams['minPrice'] = minPrice.toString();
      }
      if (maxPrice != null) {
        queryParams['maxPrice'] = maxPrice.toString();
      }
      if (available != null) {
        queryParams['available'] = available.toString();
      }

      final response = await _apiService.get('/equipment/catalog', queryParameters: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final equipment = (response['data']['equipment'] as List)
            .map((eq) => Equipment.fromJson(eq))
            .toList();

        return {
          'success': true,
          'message': response['message'],
          'equipment': equipment,
          'pagination': response['data']['pagination'],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to load equipment catalog'
      };
    } catch (e) {
      debugPrint('Error loading equipment catalog: $e');
      return {
        'success': false,
        'message': 'Error loading equipment catalog: ${e.toString()}'
      };
    }
  }

  /// Gets single equipment details
  Future<Map<String, dynamic>> getEquipmentDetails({required String equipmentId}) async {
    try {
      final response = await _apiService.get('/equipment/$equipmentId');

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'equipment': Equipment.fromJson(response['data']['equipment']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to load equipment details'
      };
    } catch (e) {
      debugPrint('Error loading equipment details: $e');
      return {
        'success': false,
        'message': 'Error loading equipment details: ${e.toString()}'
      };
    }
  }

  /// Creates a new equipment request
  Future<Map<String, dynamic>> createEquipmentRequest({
    required String equipmentId,
    required int quantity,
    required DateTime startDate,
    required DateTime endDate,
    required Map<String, dynamic> deliveryAddress,
    Map<String, dynamic>? doctorRecommendation,
    String? notes,
  }) async {
    try {
      final response = await _apiService.post('/equipment/requests', {
        'equipmentId': equipmentId,
        'quantity': quantity,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'deliveryAddress': deliveryAddress,
        'doctorRecommendation': doctorRecommendation,
        'notes': notes,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'equipmentRequest': EquipmentRequest.fromJson(response['data']['equipmentRequest']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to create equipment request'
      };
    } catch (e) {
      debugPrint('Error creating equipment request: $e');
      return {
        'success': false,
        'message': 'Error creating equipment request: ${e.toString()}'
      };
    }
  }

  /// Gets the patient's equipment requests
  Future<Map<String, dynamic>> getPatientRequests({
    EquipmentRequestStatus? status,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (status != null) {
        queryParams['status'] = status.toString().split('.').last;
      }

      final response =
          await _apiService.get('/equipment/requests/patient', queryParameters: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final requests = (response['data']['requests'] as List)
            .map((req) => EquipmentRequest.fromJson(req))
            .toList();

        return {
          'success': true,
          'message': response['message'],
          'requests': requests,
          'pagination': response['data']['pagination'],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to load equipment requests'
      };
    } catch (e) {
      debugPrint('Error loading patient equipment requests: $e');
      return {
        'success': false,
        'message': 'Error loading equipment requests: ${e.toString()}'
      };
    }
  }

  /// Gets Alamgir equipment requests (for management)
  Future<Map<String, dynamic>> getAlamgirRequests({
    EquipmentRequestStatus? status,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (status != null) {
        queryParams['status'] = status.toString().split('.').last;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response =
          await _apiService.get('/equipment/requests/alamgir', queryParameters: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final requests = (response['data']['requests'] as List)
            .map((req) => EquipmentRequest.fromJson(req))
            .toList();

        return {
          'success': true,
          'message': response['message'],
          'requests': requests,
          'stats': response['data']['stats'],
          'pagination': response['data']['pagination'],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to load Alamgir requests'
      };
    } catch (e) {
      debugPrint('Error loading Alamgir requests: $e');
      return {
        'success': false,
        'message': 'Error loading Alamgir requests: ${e.toString()}'
      };
    }
  }

  /// Updates equipment request status (Alamgir approval workflow)
  Future<Map<String, dynamic>> updateRequestStatus({
    required String requestId,
    required EquipmentRequestStatus status,
    String? notes,
    String? rejectionReason,
  }) async {
    try {
      final response = await _apiService.put('/equipment/requests/$requestId/status', {
        'status': status.toString().split('.').last,
        'notes': notes,
        'rejectionReason': rejectionReason,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'equipmentRequest': EquipmentRequest.fromJson(response['data']['equipmentRequest']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to update request status'
      };
    } catch (e) {
      debugPrint('Error updating request status: $e');
      return {
        'success': false,
        'message': 'Error updating request status: ${e.toString()}'
      };
    }
  }

  /// Assigns a delivery person to an equipment request
  Future<Map<String, dynamic>> assignDeliveryPerson({
    required String requestId,
    required String deliveryPersonId,
    required DateTime scheduledDeliveryTime,
    String? specialInstructions,
  }) async {
    try {
      final response =
          await _apiService.post('/equipment/requests/$requestId/assign-delivery', {
        'deliveryPersonId': deliveryPersonId,
        'scheduledDeliveryTime': scheduledDeliveryTime.toIso8601String(),
        'specialInstructions': specialInstructions,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'equipmentRequest': EquipmentRequest.fromJson(response['data']['equipmentRequest']),
          'deliveryTracking': DeliveryTracking.fromJson(response['data']['deliveryTracking']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to assign delivery person'
      };
    } catch (e) {
      debugPrint('Error assigning delivery person: $e');
      return {
        'success': false,
        'message': 'Error assigning delivery person: ${e.toString()}'
      };
    }
  }

  /// Updates delivery status and tracking
  Future<Map<String, dynamic>> updateDeliveryStatus({
    required String requestId,
    required DeliveryStatus status,
    Map<String, dynamic>? location,
    String? notes,
  }) async {
    try {
      final response = await _apiService.put('/equipment/delivery/$requestId/status', {
        'status': status.toString().split('.').last,
        'location': location,
        'notes': notes,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'deliveryTracking': DeliveryTracking.fromJson(response['data']['deliveryTracking']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to update delivery status'
      };
    } catch (e) {
      debugPrint('Error updating delivery status: $e');
      return {
        'success': false,
        'message': 'Error updating delivery status: ${e.toString()}'
      };
    }
  }

  /// Gets delivery tracking for a specific request
  Future<Map<String, dynamic>> getDeliveryTracking({required String requestId}) async {
    try {
      final response = await _apiService.get('/equipment/delivery/$requestId/tracking');

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'deliveryTracking': DeliveryTracking.fromJson(response['data']['deliveryTracking']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to load delivery tracking'
      };
    } catch (e) {
      debugPrint('Error loading delivery tracking: $e');
      return {
        'success': false,
        'message': 'Error loading delivery tracking: ${e.toString()}'
      };
    }
  }

  /// Processes equipment return
  Future<Map<String, dynamic>> returnEquipment({
    required String requestId,
    required EquipmentCondition condition,
    String? notes,
    List<String>? photos,
    DateTime? actualReturnDate,
  }) async {
    try {
      final response = await _apiService.put('/equipment/requests/$requestId/return', {
        'condition': condition.toString().split('.').last,
        'notes': notes,
        'photos': photos,
        'actualReturnDate': actualReturnDate?.toIso8601String(),
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'equipmentRequest': EquipmentRequest.fromJson(response['data']['equipmentRequest']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to process equipment return'
      };
    } catch (e) {
      debugPrint('Error processing equipment return: $e');
      return {
        'success': false,
        'message': 'Error processing equipment return: ${e.toString()}'
      };
    }
  }

  /// Schedules equipment maintenance
  Future<Map<String, dynamic>> scheduleMaintenance({
    required String equipmentId,
    required MaintenanceType maintenanceType,
    required DateTime scheduledDate,
    required String description,
    MaintenancePriority priority = MaintenancePriority.Medium,
    bool isRecurring = false,
    Map<String, dynamic>? recurrencePattern,
  }) async {
    try {
      final response = await _apiService.post('/equipment/maintenance', {
        'equipmentId': equipmentId,
        'maintenanceType': maintenanceType.toString().split('.').last,
        'scheduledDate': scheduledDate.toIso8601String(),
        'description': description,
        'priority': priority.toString().split('.').last,
        'isRecurring': isRecurring,
        'recurrencePattern': recurrencePattern,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'maintenanceLog': MaintenanceLog.fromJson(response['data']['maintenanceLog']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to schedule maintenance'
      };
    } catch (e) {
      debugPrint('Error scheduling maintenance: $e');
      return {
        'success': false,
        'message': 'Error scheduling maintenance: ${e.toString()}'
      };
    }
  }

  /// Gets maintenance history for equipment
  Future<Map<String, dynamic>> getMaintenanceHistory({required String equipmentId}) async {
    try {
      final response = await _apiService.get('/equipment/$equipmentId/maintenance');

      if (response['success'] == true && response['data'] != null) {
        final maintenanceLogs = (response['data']['maintenanceLogs'] as List)
            .map((log) => MaintenanceLog.fromJson(log))
            .toList();

        return {
          'success': true,
          'message': response['message'],
          'maintenanceLogs': maintenanceLogs,
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to load maintenance history'
      };
    } catch (e) {
      debugPrint('Error loading maintenance history: $e');
      return {
        'success': false,
        'message': 'Error loading maintenance history: ${e.toString()}'
      };
    }
  }

  /// Gets Alamgir dashboard statistics
  Future<Map<String, dynamic>> getAlamgirDashboard() async {
    try {
      final response = await _apiService.get('/equipment/alamgir/dashboard');

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'stats': AlamgirDashboardStats.fromJson(response['data']['stats']),
          'lowStockEquipment': (response['data']['lowStockEquipment'] as List?)
                  ?.map((eq) => Equipment.fromJson(eq))
                  .toList() ??
              [],
          'upcomingMaintenance': (response['data']['upcomingMaintenance'] as List?)
                  ?.map((log) => MaintenanceLog.fromJson(log))
                  .toList() ??
              [],
          'overdueMaintenance': (response['data']['overdueMaintenance'] as List?)
                  ?.map((log) => MaintenanceLog.fromJson(log))
                  .toList() ??
              [],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to load Alamgir dashboard'
      };
    } catch (e) {
      debugPrint('Error loading Alamgir dashboard: $e');
      return {
        'success': false,
        'message': 'Error loading Alamgir dashboard: ${e.toString()}'
      };
    }
  }

  // --- Alamgir Workflow Methods ---

  /// Doctor approves or rejects equipment request
  Future<Map<String, dynamic>> doctorApproveRequest({
    required String requestId,
    required bool approved,
    String? notes,
    String? rejectionReason,
  }) async {
    try {
      final response = await _apiService.put('/equipment/requests/$requestId/doctor-approve', {
        'approved': approved,
        'notes': notes,
        'rejectionReason': rejectionReason,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'request': EquipmentRequest.fromJson(response['data']['request']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to update doctor approval'
      };
    } catch (e) {
      debugPrint('Error updating doctor approval: $e');
      return {
        'success': false,
        'message': 'Error updating doctor approval: ${e.toString()}'
      };
    }
  }

  /// Get doctor's pending equipment approval requests
  Future<Map<String, dynamic>> getDoctorPendingRequests() async {
    try {
      final response = await _apiService.get('/equipment/requests/doctor-pending');

      if (response['success'] == true && response['data'] != null) {
        final requests = (response['data']['requests'] as List)
            .map((req) => EquipmentRequest.fromJson(req))
            .toList();

        return {
          'success': true,
          'message': response['message'],
          'requests': requests,
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to load doctor pending requests'
      };
    } catch (e) {
      debugPrint('Error loading doctor pending requests: $e');
      return {
        'success': false,
        'message': 'Error loading doctor pending requests: ${e.toString()}'
      };
    }
  }

  /// Alamgir approves or rejects equipment request
  Future<Map<String, dynamic>> alamgirApproveRequest({
    required String requestId,
    required bool approved,
    String? notes,
    String? rejectionReason,
  }) async {
    try {
      final response = await _apiService.put('/equipment/requests/$requestId/alamgir-approve', {
        'approved': approved,
        'notes': notes,
        'rejectionReason': rejectionReason,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'request': EquipmentRequest.fromJson(response['data']['request']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to update Alamgir approval'
      };
    } catch (e) {
      debugPrint('Error updating Alamgir approval: $e');
      return {
        'success': false,
        'message': 'Error updating Alamgir approval: ${e.toString()}'
      };
    }
  }

  /// Get Alamgir's pending equipment approval requests
  Future<Map<String, dynamic>> getAlamgirPendingRequests() async {
    try {
      final response = await _apiService.get('/equipment/requests/alamgir-pending');

      if (response['success'] == true && response['data'] != null) {
        final requests = (response['data']['requests'] as List)
            .map((req) => EquipmentRequest.fromJson(req))
            .toList();

        return {
          'success': true,
          'message': response['message'],
          'requests': requests,
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to load Alamgir pending requests'
      };
    } catch (e) {
      debugPrint('Error loading Alamgir pending requests: $e');
      return {
        'success': false,
        'message': 'Error loading Alamgir pending requests: ${e.toString()}'
      };
    }
  }

  /// Update delivery status and timeline (Alamgir workflow)
  Future<Map<String, dynamic>> updateDeliveryTimeline({
    required String requestId,
    required String status,
    String? notes,
  }) async {
    try {
      final response = await _apiService.put('/equipment/requests/$requestId/delivery-status', {
        'status': status,
        'notes': notes,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'request': EquipmentRequest.fromJson(response['data']['request']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to update delivery status'
      };
    } catch (e) {
      debugPrint('Error updating delivery status: $e');
      return {
        'success': false,
        'message': 'Error updating delivery status: ${e.toString()}'
      };
    }
  }
}

