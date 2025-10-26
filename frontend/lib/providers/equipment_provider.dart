import 'package:flutter/foundation.dart';
import '../models/equipment_models.dart';
import '../services/equipment_service.dart';

class EquipmentProvider with ChangeNotifier {
  final EquipmentService _equipmentService;

  EquipmentProvider({EquipmentService? equipmentService})
      : _equipmentService = equipmentService ?? EquipmentService();

  bool _isLoading = false;
  String? _error;

  // Equipment Catalog
  List<Equipment> _equipmentCatalog = [];
  Map<String, dynamic>? _catalogPagination;

  // Patient-specific states
  List<EquipmentRequest> _patientRequests = [];
  EquipmentRequest? _currentRequest;
  DeliveryTracking? _currentDeliveryTracking;

  // Alamgir-specific states
  List<EquipmentRequest> _alamgirRequests = [];
  List<EquipmentRequest> _alamgirPendingRequests = [];
  AlamgirDashboardStats? _alamgirStats;
  List<Equipment> _lowStockEquipment = [];
  List<MaintenanceLog> _upcomingMaintenance = [];
  List<MaintenanceLog> _overdueMaintenance = [];
  Map<String, dynamic>? _requestStats;

  // Doctor-specific states
  List<EquipmentRequest> _doctorPendingRequests = [];

  // Equipment details
  Equipment? _selectedEquipment;
  List<MaintenanceLog> _maintenanceHistory = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Equipment> get equipmentCatalog => _equipmentCatalog;
  Map<String, dynamic>? get catalogPagination => _catalogPagination;

  List<EquipmentRequest> get patientRequests => _patientRequests;
  EquipmentRequest? get currentRequest => _currentRequest;
  DeliveryTracking? get currentDeliveryTracking => _currentDeliveryTracking;

  List<EquipmentRequest> get alamgirRequests => _alamgirRequests;
  List<EquipmentRequest> get alamgirPendingRequests => _alamgirPendingRequests;
  List<EquipmentRequest> get doctorPendingRequests => _doctorPendingRequests;
  AlamgirDashboardStats? get alamgirStats => _alamgirStats;
  List<Equipment> get lowStockEquipment => _lowStockEquipment;
  List<MaintenanceLog> get upcomingMaintenance => _upcomingMaintenance;
  List<MaintenanceLog> get overdueMaintenance => _overdueMaintenance;
  Map<String, dynamic>? get requestStats => _requestStats;

  Equipment? get selectedEquipment => _selectedEquipment;
  List<MaintenanceLog> get maintenanceHistory => _maintenanceHistory;

  /// Loads the equipment catalog with filters
  Future<bool> loadEquipmentCatalog({
    EquipmentCategory? category,
    String? search,
    double? minPrice,
    double? maxPrice,
    bool? available,
    String sortBy = 'name',
    int page = 1,
    int limit = 20,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.getEquipmentCatalog(
        category: category,
        search: search,
        minPrice: minPrice,
        maxPrice: maxPrice,
        available: available,
        sortBy: sortBy,
        page: page,
        limit: limit,
      );

      if (response['success'] == true) {
        _equipmentCatalog = response['equipment'];
        _catalogPagination = response['pagination'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load equipment catalog';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading equipment catalog: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Loads single equipment details
  Future<bool> loadEquipmentDetails({required String equipmentId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.getEquipmentDetails(equipmentId: equipmentId);

      if (response['success'] == true) {
        _selectedEquipment = response['equipment'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load equipment details';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading equipment details: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Creates a new equipment request
  Future<bool> requestEquipment({
    required String equipmentId,
    required int quantity,
    required DateTime startDate,
    required DateTime endDate,
    required Map<String, dynamic> deliveryAddress,
    Map<String, dynamic>? doctorRecommendation,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.createEquipmentRequest(
        equipmentId: equipmentId,
        quantity: quantity,
        startDate: startDate,
        endDate: endDate,
        deliveryAddress: deliveryAddress,
        doctorRecommendation: doctorRecommendation,
        notes: notes,
      );

      if (response['success'] == true) {
        _currentRequest = response['equipmentRequest'];
        // Add to patient requests list
        _patientRequests.insert(0, _currentRequest!);
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to create equipment request';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error creating equipment request: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Loads patient equipment requests
  Future<bool> loadPatientRequests({
    EquipmentRequestStatus? status,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.getPatientRequests(
        status: status,
        page: page,
        limit: limit,
      );

      if (response['success'] == true) {
        _patientRequests = response['requests'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load equipment requests';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading equipment requests: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Loads Alamgir equipment requests (for management)
  Future<bool> loadAlamgirRequests({
    EquipmentRequestStatus? status,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.getAlamgirRequests(
        status: status,
        search: search,
        page: page,
        limit: limit,
      );

      if (response['success'] == true) {
        _alamgirRequests = response['requests'];
        _requestStats = response['stats'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load Alamgir requests';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading Alamgir requests: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Updates equipment request status (Alamgir approval workflow)
  Future<bool> updateRequestStatus({
    required String requestId,
    required EquipmentRequestStatus status,
    String? notes,
    String? rejectionReason,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.updateRequestStatus(
        requestId: requestId,
        status: status,
        notes: notes,
        rejectionReason: rejectionReason,
      );

      if (response['success'] == true) {
        final updatedRequest = response['equipmentRequest'];

        // Update in alamgir requests list
        final index = _alamgirRequests.indexWhere((req) => req.id == requestId);
        if (index != -1) {
          _alamgirRequests[index] = updatedRequest;
        }

        // Update current request if it matches
        if (_currentRequest?.id == requestId) {
          _currentRequest = updatedRequest;
        }

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to update request status';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error updating request status: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Assigns a delivery person to an equipment request
  Future<bool> assignDeliveryPerson({
    required String requestId,
    required String deliveryPersonId,
    required DateTime scheduledDeliveryTime,
    String? specialInstructions,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.assignDeliveryPerson(
        requestId: requestId,
        deliveryPersonId: deliveryPersonId,
        scheduledDeliveryTime: scheduledDeliveryTime,
        specialInstructions: specialInstructions,
      );

      if (response['success'] == true) {
        final updatedRequest = response['equipmentRequest'];
        _currentDeliveryTracking = response['deliveryTracking'];

        // Update in alamgir requests list
        final index = _alamgirRequests.indexWhere((req) => req.id == requestId);
        if (index != -1) {
          _alamgirRequests[index] = updatedRequest;
        }

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to assign delivery person';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error assigning delivery person: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Updates delivery status and tracking
  Future<bool> updateDeliveryStatus({
    required String requestId,
    required DeliveryStatus status,
    Map<String, dynamic>? location,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.updateDeliveryStatus(
        requestId: requestId,
        status: status,
        location: location,
        notes: notes,
      );

      if (response['success'] == true) {
        _currentDeliveryTracking = response['deliveryTracking'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to update delivery status';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error updating delivery status: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Gets delivery tracking for a specific request
  Future<bool> loadDeliveryTracking({required String requestId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.getDeliveryTracking(requestId: requestId);

      if (response['success'] == true) {
        _currentDeliveryTracking = response['deliveryTracking'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load delivery tracking';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading delivery tracking: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Processes equipment return
  Future<bool> returnEquipment({
    required String requestId,
    required EquipmentCondition condition,
    String? notes,
    List<String>? photos,
    DateTime? actualReturnDate,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.returnEquipment(
        requestId: requestId,
        condition: condition,
        notes: notes,
        photos: photos,
        actualReturnDate: actualReturnDate,
      );

      if (response['success'] == true) {
        final updatedRequest = response['equipmentRequest'];

        // Update in patient requests list
        final index = _patientRequests.indexWhere((req) => req.id == requestId);
        if (index != -1) {
          _patientRequests[index] = updatedRequest;
        }

        // Update current request if it matches
        if (_currentRequest?.id == requestId) {
          _currentRequest = updatedRequest;
        }

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to process equipment return';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error processing equipment return: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Schedules equipment maintenance
  Future<bool> scheduleMaintenance({
    required String equipmentId,
    required MaintenanceType maintenanceType,
    required DateTime scheduledDate,
    required String description,
    MaintenancePriority priority = MaintenancePriority.Medium,
    bool isRecurring = false,
    Map<String, dynamic>? recurrencePattern,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.scheduleMaintenance(
        equipmentId: equipmentId,
        maintenanceType: maintenanceType,
        scheduledDate: scheduledDate,
        description: description,
        priority: priority,
        isRecurring: isRecurring,
        recurrencePattern: recurrencePattern,
      );

      if (response['success'] == true) {
        // Add to upcoming maintenance list
        _upcomingMaintenance.add(response['maintenanceLog']);
        _upcomingMaintenance.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to schedule maintenance';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error scheduling maintenance: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Gets maintenance history for equipment
  Future<bool> loadMaintenanceHistory({required String equipmentId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.getMaintenanceHistory(equipmentId: equipmentId);

      if (response['success'] == true) {
        _maintenanceHistory = response['maintenanceLogs'];
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load maintenance history';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading maintenance history: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Gets Alamgir dashboard statistics
  Future<bool> loadAlamgirDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _equipmentService.getAlamgirDashboard();

      if (response['success'] == true) {
        _alamgirStats = response['stats'];
        _lowStockEquipment = response['lowStockEquipment'];
        _upcomingMaintenance = response['upcomingMaintenance'];
        _overdueMaintenance = response['overdueMaintenance'];

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to load Alamgir dashboard';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error loading Alamgir dashboard: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clears any current error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Resets all equipment-related state
  void reset() {
    _isLoading = false;
    _error = null;
    _equipmentCatalog = [];
    _catalogPagination = null;
    _patientRequests = [];
    _currentRequest = null;
    _currentDeliveryTracking = null;
    _alamgirRequests = [];
    _alamgirStats = null;
    _lowStockEquipment = [];
    _upcomingMaintenance = [];
    _overdueMaintenance = [];
    _requestStats = null;
    _selectedEquipment = null;
    _maintenanceHistory = [];
    notifyListeners();
  }

  /// Sets the current request for viewing details
  void setCurrentRequest(EquipmentRequest request) {
    _currentRequest = request;
    notifyListeners();
  }

  /// Clears the selected equipment
  void clearSelectedEquipment() {
    _selectedEquipment = null;
    notifyListeners();
  }

  // --- Alamgir Workflow Methods ---

  /// Load doctor's pending equipment approval requests
  Future<bool> loadDoctorPendingRequests() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _equipmentService.getDoctorPendingRequests();
      
      if (result['success'] == true) {
        _doctorPendingRequests = result['requests'] ?? [];
        return true;
      } else {
        _error = result['message'] ?? 'Failed to load doctor pending requests';
        return false;
      }
    } catch (e) {
      _error = 'Error loading doctor pending requests: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Doctor approves or rejects equipment request
  Future<bool> doctorApproveRequest({
    required String requestId,
    required bool approved,
    String? notes,
    String? rejectionReason,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _equipmentService.doctorApproveRequest(
        requestId: requestId,
        approved: approved,
        notes: notes,
        rejectionReason: rejectionReason,
      );
      
      if (result['success'] == true) {
        // Update the request in the list
        final updatedRequest = result['request'];
        final index = _doctorPendingRequests.indexWhere((req) => req.id == requestId);
        if (index != -1) {
          _doctorPendingRequests.removeAt(index);
        }
        
        // Also update in patient requests if it exists there
        final patientIndex = _patientRequests.indexWhere((req) => req.id == requestId);
        if (patientIndex != -1) {
          _patientRequests[patientIndex] = updatedRequest;
        }
        
        return true;
      } else {
        _error = result['message'] ?? 'Failed to update doctor approval';
        return false;
      }
    } catch (e) {
      _error = 'Error updating doctor approval: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load Alamgir's pending equipment approval requests
  Future<bool> loadAlamgirPendingRequests() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _equipmentService.getAlamgirPendingRequests();
      
      if (result['success'] == true) {
        _alamgirPendingRequests = result['requests'] ?? [];
        return true;
      } else {
        _error = result['message'] ?? 'Failed to load Alamgir pending requests';
        return false;
      }
    } catch (e) {
      _error = 'Error loading Alamgir pending requests: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alamgir approves or rejects equipment request
  Future<bool> alamgirApproveRequest({
    required String requestId,
    required bool approved,
    String? notes,
    String? rejectionReason,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _equipmentService.alamgirApproveRequest(
        requestId: requestId,
        approved: approved,
        notes: notes,
        rejectionReason: rejectionReason,
      );
      
      if (result['success'] == true) {
        // Update the request in the list
        final updatedRequest = result['request'];
        final index = _alamgirPendingRequests.indexWhere((req) => req.id == requestId);
        if (index != -1) {
          _alamgirPendingRequests.removeAt(index);
        }
        
        // Also update in patient requests if it exists there
        final patientIndex = _patientRequests.indexWhere((req) => req.id == requestId);
        if (patientIndex != -1) {
          _patientRequests[patientIndex] = updatedRequest;
        }
        
        return true;
      } else {
        _error = result['message'] ?? 'Failed to update Alamgir approval';
        return false;
      }
    } catch (e) {
      _error = 'Error updating Alamgir approval: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update delivery status and timeline (Alamgir workflow)
  Future<bool> updateDeliveryTimeline({
    required String requestId,
    required String status,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _equipmentService.updateDeliveryTimeline(
        requestId: requestId,
        status: status,
        notes: notes,
      );
      
      if (result['success'] == true) {
        // Update the request in all relevant lists
        final updatedRequest = result['request'];
        
        // Update in patient requests
        final patientIndex = _patientRequests.indexWhere((req) => req.id == requestId);
        if (patientIndex != -1) {
          _patientRequests[patientIndex] = updatedRequest;
        }
        
        // Update in Alamgir requests
        final alamgirIndex = _alamgirRequests.indexWhere((req) => req.id == requestId);
        if (alamgirIndex != -1) {
          _alamgirRequests[alamgirIndex] = updatedRequest;
        }
        
        return true;
      } else {
        _error = result['message'] ?? 'Failed to update delivery status';
        return false;
      }
    } catch (e) {
      _error = 'Error updating delivery status: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

