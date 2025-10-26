import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// --- Equipment Models ---

/// Represents a piece of medical equipment available for rental
class Equipment {
  final String id;
  final String name;
  final EquipmentCategory category;
  final String? subcategory;
  final String description;
  final Map<String, dynamic>? specifications;
  final List<EquipmentImage> images;
  final RentalTerms rentalTerms;
  final EquipmentInventory inventory;
  final EquipmentCondition condition;
  final bool requiresDoctorRecommendation;
  final DeliveryInformation deliveryInformation;
  final bool isActive;
  final int lowStockAlert;
  final int totalRentals;
  final EquipmentRating rating;
  final DateTime createdAt;
  final DateTime updatedAt;

  Equipment({
    required this.id,
    required this.name,
    required this.category,
    this.subcategory,
    required this.description,
    this.specifications,
    this.images = const [],
    required this.rentalTerms,
    required this.inventory,
    required this.condition,
    this.requiresDoctorRecommendation = false,
    required this.deliveryInformation,
    this.isActive = true,
    this.lowStockAlert = 2,
    this.totalRentals = 0,
    required this.rating,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Equipment.fromJson(Map<String, dynamic> json) {
    return Equipment(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      category: EquipmentCategory.values.firstWhere(
          (e) => e.toString().split('.').last == (json['category'] ?? 'Mobility'),
          orElse: () => EquipmentCategory.Mobility),
      subcategory: json['subcategory'],
      description: json['description'],
      specifications: json['specifications'],
      images: (json['images'] as List?)
              ?.map((img) => EquipmentImage.fromJson(img))
              .toList() ??
          [],
      rentalTerms: RentalTerms.fromJson(json['rentalTerms']),
      inventory: EquipmentInventory.fromJson(json['inventory']),
      condition: EquipmentCondition.values.firstWhere(
          (e) => e.toString().split('.').last == (json['condition'] ?? 'Good'),
          orElse: () => EquipmentCondition.Good),
      requiresDoctorRecommendation: json['requiresDoctorRecommendation'] ?? false,
      deliveryInformation: DeliveryInformation.fromJson(json['deliveryInformation']),
      isActive: json['isActive'] ?? true,
      lowStockAlert: json['lowStockAlert'] ?? 2,
      totalRentals: json['totalRentals'] ?? 0,
      rating: EquipmentRating.fromJson(json['rating'] ?? {'average': 0, 'count': 0}),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.toString().split('.').last,
      'subcategory': subcategory,
      'description': description,
      'specifications': specifications,
      'images': images.map((img) => img.toJson()).toList(),
      'rentalTerms': rentalTerms.toJson(),
      'inventory': inventory.toJson(),
      'condition': condition.toString().split('.').last,
      'requiresDoctorRecommendation': requiresDoctorRecommendation,
      'deliveryInformation': deliveryInformation.toJson(),
      'isActive': isActive,
      'lowStockAlert': lowStockAlert,
      'totalRentals': totalRentals,
      'rating': rating.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get isAvailable => isActive && inventory.availableUnits > 0;
  bool get isLowStock => inventory.availableUnits <= lowStockAlert;
}

class EquipmentImage {
  final String url;
  final String? caption;

  EquipmentImage({required this.url, this.caption});

  factory EquipmentImage.fromJson(Map<String, dynamic> json) {
    return EquipmentImage(
      url: json['url'],
      caption: json['caption'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'url': url, 'caption': caption};
  }
}

class RentalTerms {
  final double dailyRate;
  final double? weeklyRate;
  final double? monthlyRate;
  final double securityDeposit;
  final int minRentalDays;
  final int maxRentalDays;

  RentalTerms({
    required this.dailyRate,
    this.weeklyRate,
    this.monthlyRate,
    required this.securityDeposit,
    this.minRentalDays = 1,
    this.maxRentalDays = 365,
  });

  factory RentalTerms.fromJson(Map<String, dynamic> json) {
    return RentalTerms(
      dailyRate: (json['dailyRate'] as num).toDouble(),
      weeklyRate: json['weeklyRate'] != null ? (json['weeklyRate'] as num).toDouble() : null,
      monthlyRate: json['monthlyRate'] != null ? (json['monthlyRate'] as num).toDouble() : null,
      securityDeposit: (json['securityDeposit'] as num).toDouble(),
      minRentalDays: json['minRentalDays'] ?? 1,
      maxRentalDays: json['maxRentalDays'] ?? 365,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dailyRate': dailyRate,
      'weeklyRate': weeklyRate,
      'monthlyRate': monthlyRate,
      'securityDeposit': securityDeposit,
      'minRentalDays': minRentalDays,
      'maxRentalDays': maxRentalDays,
    };
  }
}

class EquipmentInventory {
  final int totalUnits;
  final int availableUnits;
  final int inUseUnits;
  final int maintenanceUnits;

  EquipmentInventory({
    required this.totalUnits,
    required this.availableUnits,
    this.inUseUnits = 0,
    this.maintenanceUnits = 0,
  });

  factory EquipmentInventory.fromJson(Map<String, dynamic> json) {
    return EquipmentInventory(
      totalUnits: json['totalUnits'] ?? 0,
      availableUnits: json['availableUnits'] ?? 0,
      inUseUnits: json['inUseUnits'] ?? 0,
      maintenanceUnits: json['maintenanceUnits'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalUnits': totalUnits,
      'availableUnits': availableUnits,
      'inUseUnits': inUseUnits,
      'maintenanceUnits': maintenanceUnits,
    };
  }
}

class DeliveryInformation {
  final bool requiresSetup;
  final int setupTime; // in minutes
  final bool requiresTraining;
  final double? weight; // in kg
  final Dimensions? dimensions;

  DeliveryInformation({
    this.requiresSetup = false,
    this.setupTime = 0,
    this.requiresTraining = false,
    this.weight,
    this.dimensions,
  });

  factory DeliveryInformation.fromJson(Map<String, dynamic> json) {
    return DeliveryInformation(
      requiresSetup: json['requiresSetup'] ?? false,
      setupTime: json['setupTime'] ?? 0,
      requiresTraining: json['requiresTraining'] ?? false,
      weight: json['weight'] != null ? (json['weight'] as num).toDouble() : null,
      dimensions: json['dimensions'] != null ? Dimensions.fromJson(json['dimensions']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'requiresSetup': requiresSetup,
      'setupTime': setupTime,
      'requiresTraining': requiresTraining,
      'weight': weight,
      'dimensions': dimensions?.toJson(),
    };
  }
}

class Dimensions {
  final double length;
  final double width;
  final double height;

  Dimensions({required this.length, required this.width, required this.height});

  factory Dimensions.fromJson(Map<String, dynamic> json) {
    return Dimensions(
      length: (json['length'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'length': length, 'width': width, 'height': height};
  }
}

class EquipmentRating {
  final double average;
  final int count;

  EquipmentRating({required this.average, required this.count});

  factory EquipmentRating.fromJson(Map<String, dynamic> json) {
    return EquipmentRating(
      average: (json['average'] as num?)?.toDouble() ?? 0.0,
      count: json['count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'average': average, 'count': count};
  }
}

// --- Equipment Request Models ---

/// Represents a patient's request to rent medical equipment
class EquipmentRequest {
  final String id;
  final String requestNumber;
  final String patientId;
  final String equipmentId;
  final Equipment? equipment; // Populated equipment data
  final int quantity;
  final RentalPeriod rentalPeriod;
  final DeliveryAddress deliveryAddress;
  final DoctorRecommendation? doctorRecommendation;
  final DoctorApproval? doctorApproval;
  final AlamgirApproval? alamgirApproval;
  final List<DeliveryTimelineEntry> deliveryTimeline;
  final EquipmentRequestStatus status;
  final List<StatusHistory> statusHistory;
  final AlamgirReview? alamgirReview;
  final String? deliveryPersonId;
  final DeliveryInfo? delivery;
  final ReturnInfo? returnInfo;
  final RequestPricing pricing;
  final PaymentInfo payment;
  final String? notes;
  final String? internalNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  EquipmentRequest({
    required this.id,
    required this.requestNumber,
    required this.patientId,
    required this.equipmentId,
    this.equipment,
    required this.quantity,
    required this.rentalPeriod,
    required this.deliveryAddress,
    this.doctorRecommendation,
    this.doctorApproval,
    this.alamgirApproval,
    this.deliveryTimeline = const [],
    required this.status,
    this.statusHistory = const [],
    this.alamgirReview,
    this.deliveryPersonId,
    this.delivery,
    this.returnInfo,
    required this.pricing,
    required this.payment,
    this.notes,
    this.internalNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EquipmentRequest.fromJson(Map<String, dynamic> json) {
    return EquipmentRequest(
      id: json['_id'] ?? json['id'],
      requestNumber: json['requestNumber'],
      patientId: json['patient'] is Map ? json['patient']['_id'] : json['patient'],
      equipmentId: json['equipment'] is Map ? json['equipment']['_id'] : json['equipment'],
      equipment: json['equipment'] is Map ? Equipment.fromJson(json['equipment']) : null,
      quantity: json['quantity'] ?? 1,
      rentalPeriod: RentalPeriod.fromJson(json['rentalPeriod']),
      deliveryAddress: DeliveryAddress.fromJson(json['deliveryAddress']),
      doctorRecommendation: json['doctorRecommendation'] != null
          ? DoctorRecommendation.fromJson(json['doctorRecommendation'])
          : null,
      doctorApproval: json['doctorApproval'] != null
          ? DoctorApproval.fromJson(json['doctorApproval'])
          : null,
      alamgirApproval: json['alamgirApproval'] != null
          ? AlamgirApproval.fromJson(json['alamgirApproval'])
          : null,
      deliveryTimeline: (json['deliveryTimeline'] as List?)
              ?.map((dt) => DeliveryTimelineEntry.fromJson(dt))
              .toList() ??
          [],
      status: EquipmentRequestStatus.values.firstWhere(
          (e) => e.toString().split('.').last == (json['status'] ?? 'pendingDoctorApproval'),
          orElse: () => EquipmentRequestStatus.pendingDoctorApproval),
      statusHistory: (json['statusHistory'] as List?)
              ?.map((sh) => StatusHistory.fromJson(sh))
              .toList() ??
          [],
      alamgirReview: json['alamgirReview'] != null
          ? AlamgirReview.fromJson(json['alamgirReview'])
          : null,
      deliveryPersonId:
          json['deliveryPerson'] is Map ? json['deliveryPerson']['_id'] : json['deliveryPerson'],
      delivery: json['delivery'] != null ? DeliveryInfo.fromJson(json['delivery']) : null,
      returnInfo: json['return'] != null ? ReturnInfo.fromJson(json['return']) : null,
      pricing: RequestPricing.fromJson(json['pricing']),
      payment: PaymentInfo.fromJson(json['payment']),
      notes: json['notes'],
      internalNotes: json['internalNotes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestNumber': requestNumber,
      'patientId': patientId,
      'equipmentId': equipmentId,
      'quantity': quantity,
      'rentalPeriod': rentalPeriod.toJson(),
      'deliveryAddress': deliveryAddress.toJson(),
      'doctorRecommendation': doctorRecommendation?.toJson(),
      'status': status.toString().split('.').last,
      'statusHistory': statusHistory.map((sh) => sh.toJson()).toList(),
      'alamgirReview': alamgirReview?.toJson(),
      'deliveryPersonId': deliveryPersonId,
      'delivery': delivery?.toJson(),
      'return': returnInfo?.toJson(),
      'pricing': pricing.toJson(),
      'payment': payment.toJson(),
      'notes': notes,
      'internalNotes': internalNotes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class RentalPeriod {
  final DateTime startDate;
  final DateTime endDate;
  final int duration; // in days

  RentalPeriod({
    required this.startDate,
    required this.endDate,
    required this.duration,
  });

  factory RentalPeriod.fromJson(Map<String, dynamic> json) {
    return RentalPeriod(
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      duration: json['duration'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'duration': duration,
    };
  }
}

class DeliveryAddress {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;
  final Coordinates? coordinates;
  final String? landmark;
  final String contactPhone;

  DeliveryAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    this.country = 'Pakistan',
    this.coordinates,
    this.landmark,
    required this.contactPhone,
  });

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    return DeliveryAddress(
      street: json['street'],
      city: json['city'],
      state: json['state'],
      zipCode: json['zipCode'],
      country: json['country'] ?? 'Pakistan',
      coordinates:
          json['coordinates'] != null ? Coordinates.fromJson(json['coordinates']) : null,
      landmark: json['landmark'],
      contactPhone: json['contactPhone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
      'coordinates': coordinates?.toJson(),
      'landmark': landmark,
      'contactPhone': contactPhone,
    };
  }

  String get fullAddress => '$street, $city, $state $zipCode';
}

class Coordinates {
  final double latitude;
  final double longitude;

  Coordinates({required this.latitude, required this.longitude});

  factory Coordinates.fromJson(Map<String, dynamic> json) {
    return Coordinates(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'latitude': latitude, 'longitude': longitude};
  }
}

class DoctorRecommendation {
  final String? doctorId;
  final String? appointmentId;
  final String? notes;
  final bool required;

  DoctorRecommendation({
    this.doctorId,
    this.appointmentId,
    this.notes,
    this.required = false,
  });

  factory DoctorRecommendation.fromJson(Map<String, dynamic> json) {
    return DoctorRecommendation(
      doctorId: json['doctor'] is Map ? json['doctor']['_id'] : json['doctor'],
      appointmentId:
          json['appointmentId'] is Map ? json['appointmentId']['_id'] : json['appointmentId'],
      notes: json['notes'],
      required: json['required'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'doctor': doctorId,
      'appointmentId': appointmentId,
      'notes': notes,
      'required': required,
    };
  }
}

/// Represents doctor approval for equipment request
class DoctorApproval {
  final String? approvedById;
  final String? approvedByName; // Populated doctor name
  final DateTime? approvedAt;
  final String? notes;
  final bool rejected;
  final String? rejectionReason;

  DoctorApproval({
    this.approvedById,
    this.approvedByName,
    this.approvedAt,
    this.notes,
    this.rejected = false,
    this.rejectionReason,
  });

  factory DoctorApproval.fromJson(Map<String, dynamic> json) {
    return DoctorApproval(
      approvedById: json['approvedBy'] is Map ? json['approvedBy']['_id'] : json['approvedBy'],
      approvedByName: json['approvedBy'] is Map 
          ? '${json['approvedBy']['firstName']} ${json['approvedBy']['lastName']}'
          : null,
      approvedAt: json['approvedAt'] != null ? DateTime.parse(json['approvedAt']) : null,
      notes: json['notes'],
      rejected: json['rejected'] ?? false,
      rejectionReason: json['rejectionReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'approvedBy': approvedById,
      'approvedAt': approvedAt?.toIso8601String(),
      'notes': notes,
      'rejected': rejected,
      'rejectionReason': rejectionReason,
    };
  }
}

/// Represents Alamgir approval for equipment request
class AlamgirApproval {
  final String? approvedById;
  final String? approvedByName; // Populated Alamgir staff name
  final DateTime? approvedAt;
  final String? notes;
  final bool rejected;
  final String? rejectionReason;

  AlamgirApproval({
    this.approvedById,
    this.approvedByName,
    this.approvedAt,
    this.notes,
    this.rejected = false,
    this.rejectionReason,
  });

  factory AlamgirApproval.fromJson(Map<String, dynamic> json) {
    return AlamgirApproval(
      approvedById: json['approvedBy'] is Map ? json['approvedBy']['_id'] : json['approvedBy'],
      approvedByName: json['approvedBy'] is Map 
          ? '${json['approvedBy']['firstName']} ${json['approvedBy']['lastName']}'
          : null,
      approvedAt: json['approvedAt'] != null ? DateTime.parse(json['approvedAt']) : null,
      notes: json['notes'],
      rejected: json['rejected'] ?? false,
      rejectionReason: json['rejectionReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'approvedBy': approvedById,
      'approvedAt': approvedAt?.toIso8601String(),
      'notes': notes,
      'rejected': rejected,
      'rejectionReason': rejectionReason,
    };
  }
}

/// Represents a delivery timeline entry
class DeliveryTimelineEntry {
  final String status;
  final DateTime timestamp;
  final String? notes;
  final String? updatedById;
  final String? updatedByName; // Populated user name

  DeliveryTimelineEntry({
    required this.status,
    required this.timestamp,
    this.notes,
    this.updatedById,
    this.updatedByName,
  });

  factory DeliveryTimelineEntry.fromJson(Map<String, dynamic> json) {
    return DeliveryTimelineEntry(
      status: json['status'],
      timestamp: DateTime.parse(json['timestamp']),
      notes: json['notes'],
      updatedById: json['updatedBy'] is Map ? json['updatedBy']['_id'] : json['updatedBy'],
      updatedByName: json['updatedBy'] is Map 
          ? '${json['updatedBy']['firstName']} ${json['updatedBy']['lastName']}'
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
      'updatedBy': updatedById,
    };
  }
}

class StatusHistory {
  final String status;
  final DateTime timestamp;
  final String? updatedBy;
  final String? notes;

  StatusHistory({
    required this.status,
    required this.timestamp,
    this.updatedBy,
    this.notes,
  });

  factory StatusHistory.fromJson(Map<String, dynamic> json) {
    return StatusHistory(
      status: json['status'],
      timestamp: DateTime.parse(json['timestamp']),
      updatedBy: json['updatedBy'] is Map ? json['updatedBy']['_id'] : json['updatedBy'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'updatedBy': updatedBy,
      'notes': notes,
    };
  }
}

class AlamgirReview {
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final bool approved;
  final String? notes;
  final String? rejectionReason;

  AlamgirReview({
    this.reviewedBy,
    this.reviewedAt,
    required this.approved,
    this.notes,
    this.rejectionReason,
  });

  factory AlamgirReview.fromJson(Map<String, dynamic> json) {
    return AlamgirReview(
      reviewedBy: json['reviewedBy'] is Map ? json['reviewedBy']['_id'] : json['reviewedBy'],
      reviewedAt: json['reviewedAt'] != null ? DateTime.parse(json['reviewedAt']) : null,
      approved: json['approved'] ?? false,
      notes: json['notes'],
      rejectionReason: json['rejectionReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reviewedBy': reviewedBy,
      'reviewedAt': reviewedAt?.toIso8601String(),
      'approved': approved,
      'notes': notes,
      'rejectionReason': rejectionReason,
    };
  }
}

class DeliveryInfo {
  final DateTime? scheduledDate;
  final DateTime? actualDeliveryDate;
  final String? deliveryTime;
  final ProofOfDelivery? proofOfDelivery;

  DeliveryInfo({
    this.scheduledDate,
    this.actualDeliveryDate,
    this.deliveryTime,
    this.proofOfDelivery,
  });

  factory DeliveryInfo.fromJson(Map<String, dynamic> json) {
    return DeliveryInfo(
      scheduledDate: json['scheduledDate'] != null ? DateTime.parse(json['scheduledDate']) : null,
      actualDeliveryDate:
          json['actualDeliveryDate'] != null ? DateTime.parse(json['actualDeliveryDate']) : null,
      deliveryTime: json['deliveryTime'],
      proofOfDelivery: json['proofOfDelivery'] != null
          ? ProofOfDelivery.fromJson(json['proofOfDelivery'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scheduledDate': scheduledDate?.toIso8601String(),
      'actualDeliveryDate': actualDeliveryDate?.toIso8601String(),
      'deliveryTime': deliveryTime,
      'proofOfDelivery': proofOfDelivery?.toJson(),
    };
  }
}

class ProofOfDelivery {
  final String? signature;
  final List<String> photos;
  final String? receivedBy;
  final DateTime? timestamp;

  ProofOfDelivery({
    this.signature,
    this.photos = const [],
    this.receivedBy,
    this.timestamp,
  });

  factory ProofOfDelivery.fromJson(Map<String, dynamic> json) {
    return ProofOfDelivery(
      signature: json['signature'],
      photos: (json['photos'] as List?)?.map((p) => p.toString()).toList() ?? [],
      receivedBy: json['receivedBy'],
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'signature': signature,
      'photos': photos,
      'receivedBy': receivedBy,
      'timestamp': timestamp?.toIso8601String(),
    };
  }
}

class ReturnInfo {
  final DateTime? scheduledDate;
  final DateTime? actualReturnDate;
  final EquipmentCondition? condition;
  final String? notes;
  final List<String> photos;

  ReturnInfo({
    this.scheduledDate,
    this.actualReturnDate,
    this.condition,
    this.notes,
    this.photos = const [],
  });

  factory ReturnInfo.fromJson(Map<String, dynamic> json) {
    return ReturnInfo(
      scheduledDate: json['scheduledDate'] != null ? DateTime.parse(json['scheduledDate']) : null,
      actualReturnDate:
          json['actualReturnDate'] != null ? DateTime.parse(json['actualReturnDate']) : null,
      condition: json['condition'] != null
          ? EquipmentCondition.values.firstWhere(
              (e) => e.toString().split('.').last == json['condition'],
              orElse: () => EquipmentCondition.Good)
          : null,
      notes: json['notes'],
      photos: (json['photos'] as List?)?.map((p) => p.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scheduledDate': scheduledDate?.toIso8601String(),
      'actualReturnDate': actualReturnDate?.toIso8601String(),
      'condition': condition?.toString().split('.').last,
      'notes': notes,
      'photos': photos,
    };
  }
}

class RequestPricing {
  final double rentalFee;
  final double securityDeposit;
  final double deliveryFee;
  final double setupFee;
  final double lateFee;
  final double damageFee;
  final double totalAmount;

  RequestPricing({
    required this.rentalFee,
    required this.securityDeposit,
    this.deliveryFee = 0,
    this.setupFee = 0,
    this.lateFee = 0,
    this.damageFee = 0,
    required this.totalAmount,
  });

  factory RequestPricing.fromJson(Map<String, dynamic> json) {
    return RequestPricing(
      rentalFee: (json['rentalFee'] as num).toDouble(),
      securityDeposit: (json['securityDeposit'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
      setupFee: (json['setupFee'] as num?)?.toDouble() ?? 0,
      lateFee: (json['lateFee'] as num?)?.toDouble() ?? 0,
      damageFee: (json['damageFee'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['totalAmount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rentalFee': rentalFee,
      'securityDeposit': securityDeposit,
      'deliveryFee': deliveryFee,
      'setupFee': setupFee,
      'lateFee': lateFee,
      'damageFee': damageFee,
      'totalAmount': totalAmount,
    };
  }
}

class PaymentInfo {
  final String paymentStatus;
  final String? paymentMethod;
  final String? transactionId;
  final double paidAmount;
  final double refundedAmount;

  PaymentInfo({
    required this.paymentStatus,
    this.paymentMethod,
    this.transactionId,
    this.paidAmount = 0,
    this.refundedAmount = 0,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(
      paymentStatus: json['paymentStatus'] ?? 'pending',
      paymentMethod: json['paymentMethod'],
      transactionId: json['transactionId'],
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      refundedAmount: (json['refundedAmount'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'paidAmount': paidAmount,
      'refundedAmount': refundedAmount,
    };
  }
}

// --- Delivery Tracking Models ---

/// Represents delivery tracking information for an equipment request
class DeliveryTracking {
  final String id;
  final String equipmentRequestId;
  final String deliveryPersonId;
  final String? vehicle;
  final String? vehicleNumber;
  final DeliveryRoute? route;
  final DeliveryStatus status;
  final List<TimelineEvent> timeline;
  final LocationInfo? currentLocation;
  final DateTime? scheduledPickupTime;
  final DateTime? actualPickupTime;
  final DateTime? scheduledDeliveryTime;
  final DateTime? estimatedArrivalTime;
  final DateTime? actualDeliveryTime;
  final String? specialInstructions;
  final DelayInfo? delay;
  final DeliveryRating? rating;
  final DateTime createdAt;
  final DateTime updatedAt;

  DeliveryTracking({
    required this.id,
    required this.equipmentRequestId,
    required this.deliveryPersonId,
    this.vehicle,
    this.vehicleNumber,
    this.route,
    required this.status,
    this.timeline = const [],
    this.currentLocation,
    this.scheduledPickupTime,
    this.actualPickupTime,
    this.scheduledDeliveryTime,
    this.estimatedArrivalTime,
    this.actualDeliveryTime,
    this.specialInstructions,
    this.delay,
    this.rating,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DeliveryTracking.fromJson(Map<String, dynamic> json) {
    return DeliveryTracking(
      id: json['_id'] ?? json['id'],
      equipmentRequestId: json['equipmentRequest'] is Map
          ? json['equipmentRequest']['_id']
          : json['equipmentRequest'],
      deliveryPersonId:
          json['deliveryPerson'] is Map ? json['deliveryPerson']['_id'] : json['deliveryPerson'],
      vehicle: json['vehicle'],
      vehicleNumber: json['vehicleNumber'],
      route: json['route'] != null ? DeliveryRoute.fromJson(json['route']) : null,
      status: DeliveryStatus.values.firstWhere(
          (e) => e.toString().split('.').last == (json['status'] ?? 'assigned'),
          orElse: () => DeliveryStatus.assigned),
      timeline: (json['timeline'] as List?)?.map((t) => TimelineEvent.fromJson(t)).toList() ?? [],
      currentLocation: json['currentLocation'] != null
          ? LocationInfo.fromJson(json['currentLocation'])
          : null,
      scheduledPickupTime: json['scheduledPickupTime'] != null
          ? DateTime.parse(json['scheduledPickupTime'])
          : null,
      actualPickupTime:
          json['actualPickupTime'] != null ? DateTime.parse(json['actualPickupTime']) : null,
      scheduledDeliveryTime: json['scheduledDeliveryTime'] != null
          ? DateTime.parse(json['scheduledDeliveryTime'])
          : null,
      estimatedArrivalTime: json['estimatedArrivalTime'] != null
          ? DateTime.parse(json['estimatedArrivalTime'])
          : null,
      actualDeliveryTime:
          json['actualDeliveryTime'] != null ? DateTime.parse(json['actualDeliveryTime']) : null,
      specialInstructions: json['specialInstructions'],
      delay: json['delay'] != null ? DelayInfo.fromJson(json['delay']) : null,
      rating: json['rating'] != null ? DeliveryRating.fromJson(json['rating']) : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'equipmentRequestId': equipmentRequestId,
      'deliveryPersonId': deliveryPersonId,
      'vehicle': vehicle,
      'vehicleNumber': vehicleNumber,
      'route': route?.toJson(),
      'status': status.toString().split('.').last,
      'timeline': timeline.map((t) => t.toJson()).toList(),
      'currentLocation': currentLocation?.toJson(),
      'scheduledPickupTime': scheduledPickupTime?.toIso8601String(),
      'actualPickupTime': actualPickupTime?.toIso8601String(),
      'scheduledDeliveryTime': scheduledDeliveryTime?.toIso8601String(),
      'estimatedArrivalTime': estimatedArrivalTime?.toIso8601String(),
      'actualDeliveryTime': actualDeliveryTime?.toIso8601String(),
      'specialInstructions': specialInstructions,
      'delay': delay?.toJson(),
      'rating': rating?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class DeliveryRoute {
  final LocationPoint? origin;
  final LocationPoint? destination;
  final double? distance; // in kilometers
  final int? estimatedDuration; // in minutes

  DeliveryRoute({
    this.origin,
    this.destination,
    this.distance,
    this.estimatedDuration,
  });

  factory DeliveryRoute.fromJson(Map<String, dynamic> json) {
    return DeliveryRoute(
      origin: json['origin'] != null ? LocationPoint.fromJson(json['origin']) : null,
      destination: json['destination'] != null ? LocationPoint.fromJson(json['destination']) : null,
      distance: json['distance'] != null ? (json['distance'] as num).toDouble() : null,
      estimatedDuration: json['estimatedDuration'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'origin': origin?.toJson(),
      'destination': destination?.toJson(),
      'distance': distance,
      'estimatedDuration': estimatedDuration,
    };
  }
}

class LocationPoint {
  final String? address;
  final Coordinates? coordinates;

  LocationPoint({this.address, this.coordinates});

  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(
      address: json['address'],
      coordinates:
          json['coordinates'] != null ? Coordinates.fromJson(json['coordinates']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'coordinates': coordinates?.toJson(),
    };
  }
}

class TimelineEvent {
  final String status;
  final DateTime timestamp;
  final LocationInfo? location;
  final String? notes;

  TimelineEvent({
    required this.status,
    required this.timestamp,
    this.location,
    this.notes,
  });

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      status: json['status'],
      timestamp: DateTime.parse(json['timestamp']),
      location: json['location'] != null ? LocationInfo.fromJson(json['location']) : null,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'location': location?.toJson(),
      'notes': notes,
    };
  }
}

class LocationInfo {
  final double latitude;
  final double longitude;
  final String? address;
  final DateTime? lastUpdated;

  LocationInfo({
    required this.latitude,
    required this.longitude,
    this.address,
    this.lastUpdated,
  });

  factory LocationInfo.fromJson(Map<String, dynamic> json) {
    return LocationInfo(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'],
      lastUpdated: json['lastUpdated'] != null ? DateTime.parse(json['lastUpdated']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }
}

class DelayInfo {
  final bool isDelayed;
  final String? reason;
  final int? estimatedDelay; // in minutes

  DelayInfo({
    this.isDelayed = false,
    this.reason,
    this.estimatedDelay,
  });

  factory DelayInfo.fromJson(Map<String, dynamic> json) {
    return DelayInfo(
      isDelayed: json['isDelayed'] ?? false,
      reason: json['reason'],
      estimatedDelay: json['estimatedDelay'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDelayed': isDelayed,
      'reason': reason,
      'estimatedDelay': estimatedDelay,
    };
  }
}

class DeliveryRating {
  final int score; // 1-5
  final String? feedback;
  final DateTime? timestamp;

  DeliveryRating({
    required this.score,
    this.feedback,
    this.timestamp,
  });

  factory DeliveryRating.fromJson(Map<String, dynamic> json) {
    return DeliveryRating(
      score: json['score'],
      feedback: json['feedback'],
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'feedback': feedback,
      'timestamp': timestamp?.toIso8601String(),
    };
  }
}

// --- Maintenance Log Models ---

/// Represents a maintenance record for equipment
class MaintenanceLog {
  final String id;
  final String equipmentId;
  final MaintenanceType maintenanceType;
  final DateTime scheduledDate;
  final DateTime? actualDate;
  final MaintenanceStatus status;
  final String? technicianId;
  final String description;
  final String? issuesFound;
  final String? actionsTaken;
  final List<PartReplaced> partsReplaced;
  final EquipmentCondition? conditionBefore;
  final EquipmentCondition? conditionAfter;
  final MaintenanceCost cost;
  final int? duration; // in minutes
  final DateTime? nextMaintenanceDate;
  final MaintenancePriority priority;
  final List<String> photos;
  final bool isRecurring;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  MaintenanceLog({
    required this.id,
    required this.equipmentId,
    required this.maintenanceType,
    required this.scheduledDate,
    this.actualDate,
    required this.status,
    this.technicianId,
    required this.description,
    this.issuesFound,
    this.actionsTaken,
    this.partsReplaced = const [],
    this.conditionBefore,
    this.conditionAfter,
    required this.cost,
    this.duration,
    this.nextMaintenanceDate,
    required this.priority,
    this.photos = const [],
    this.isRecurring = false,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MaintenanceLog.fromJson(Map<String, dynamic> json) {
    return MaintenanceLog(
      id: json['_id'] ?? json['id'],
      equipmentId: json['equipment'] is Map ? json['equipment']['_id'] : json['equipment'],
      maintenanceType: MaintenanceType.values.firstWhere(
          (e) => e.toString().split('.').last == (json['maintenanceType'] ?? 'Preventive'),
          orElse: () => MaintenanceType.Preventive),
      scheduledDate: DateTime.parse(json['scheduledDate']),
      actualDate: json['actualDate'] != null ? DateTime.parse(json['actualDate']) : null,
      status: MaintenanceStatus.values.firstWhere(
          (e) => e.toString().split('.').last == (json['status'] ?? 'scheduled'),
          orElse: () => MaintenanceStatus.scheduled),
      technicianId: json['technician'] is Map ? json['technician']['_id'] : json['technician'],
      description: json['description'],
      issuesFound: json['issuesFound'],
      actionsTaken: json['actionsTaken'],
      partsReplaced: (json['partsReplaced'] as List?)
              ?.map((p) => PartReplaced.fromJson(p))
              .toList() ??
          [],
      conditionBefore: json['conditionBefore'] != null
          ? EquipmentCondition.values.firstWhere(
              (e) => e.toString().split('.').last == json['conditionBefore'],
              orElse: () => EquipmentCondition.Good)
          : null,
      conditionAfter: json['conditionAfter'] != null
          ? EquipmentCondition.values.firstWhere(
              (e) => e.toString().split('.').last == json['conditionAfter'],
              orElse: () => EquipmentCondition.Good)
          : null,
      cost: MaintenanceCost.fromJson(json['cost']),
      duration: json['duration'],
      nextMaintenanceDate: json['nextMaintenanceDate'] != null
          ? DateTime.parse(json['nextMaintenanceDate'])
          : null,
      priority: MaintenancePriority.values.firstWhere(
          (e) => e.toString().split('.').last == (json['priority'] ?? 'Medium'),
          orElse: () => MaintenancePriority.Medium),
      photos: (json['photos'] as List?)?.map((p) => p['url'].toString()).toList() ?? [],
      isRecurring: json['isRecurring'] ?? false,
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'equipmentId': equipmentId,
      'maintenanceType': maintenanceType.toString().split('.').last,
      'scheduledDate': scheduledDate.toIso8601String(),
      'actualDate': actualDate?.toIso8601String(),
      'status': status.toString().split('.').last,
      'technicianId': technicianId,
      'description': description,
      'issuesFound': issuesFound,
      'actionsTaken': actionsTaken,
      'partsReplaced': partsReplaced.map((p) => p.toJson()).toList(),
      'conditionBefore': conditionBefore?.toString().split('.').last,
      'conditionAfter': conditionAfter?.toString().split('.').last,
      'cost': cost.toJson(),
      'duration': duration,
      'nextMaintenanceDate': nextMaintenanceDate?.toIso8601String(),
      'priority': priority.toString().split('.').last,
      'photos': photos,
      'isRecurring': isRecurring,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class PartReplaced {
  final String partName;
  final String? partNumber;
  final int quantity;
  final double cost;

  PartReplaced({
    required this.partName,
    this.partNumber,
    required this.quantity,
    required this.cost,
  });

  factory PartReplaced.fromJson(Map<String, dynamic> json) {
    return PartReplaced(
      partName: json['partName'],
      partNumber: json['partNumber'],
      quantity: json['quantity'],
      cost: (json['cost'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'partName': partName,
      'partNumber': partNumber,
      'quantity': quantity,
      'cost': cost,
    };
  }
}

class MaintenanceCost {
  final double laborCost;
  final double partsCost;
  final double totalCost;

  MaintenanceCost({
    this.laborCost = 0,
    this.partsCost = 0,
    required this.totalCost,
  });

  factory MaintenanceCost.fromJson(Map<String, dynamic> json) {
    return MaintenanceCost(
      laborCost: (json['laborCost'] as num?)?.toDouble() ?? 0,
      partsCost: (json['partsCost'] as num?)?.toDouble() ?? 0,
      totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'laborCost': laborCost,
      'partsCost': partsCost,
      'totalCost': totalCost,
    };
  }
}

// --- Enums ---

enum EquipmentCategory {
  Mobility,
  Respiratory,
  Monitoring,
  // ignore: constant_identifier_names
  Daily_Living,
}

enum EquipmentCondition {
  Excellent,
  Good,
  Fair,
  // ignore: constant_identifier_names
  Needs_Maintenance,
  Damaged,
}

enum EquipmentRequestStatus {
  pendingDoctorApproval,
  doctorApproved,
  doctorRejected,
  pendingAlamgirApproval,
  alamgirApproved,
  alamgirRejected,
  inProcess,
  dispatched,
  delivered,
  inUse,
  returnRequested,
  returned,
  cancelled,
}

enum DeliveryStatus {
  assigned,
  preparing,
  // ignore: constant_identifier_names
  picked_up,
  // ignore: constant_identifier_names
  in_transit,
  nearby,
  delivered,
  failed,
  cancelled,
}

enum MaintenanceType {
  Preventive,
  Corrective,
  Inspection,
  Calibration,
  Repair,
}

enum MaintenanceStatus {
  scheduled,
  // ignore: constant_identifier_names
  in_progress,
  completed,
  cancelled,
  overdue,
}

enum MaintenancePriority {
  Low,
  Medium,
  High,
  Critical,
}

// --- Utility Classes ---

/// Alamgir Dashboard Statistics
class AlamgirDashboardStats {
  final int pendingRequests;
  final int activeDeliveries;
  final int totalEquipment;
  final int availableEquipment;
  final int lowStockCount;
  final int lowStockItems;
  final int upcomingMaintenanceCount;
  final int overdueMaintenanceCount;
  final RevenueStats revenue;

  AlamgirDashboardStats({
    required this.pendingRequests,
    required this.activeDeliveries,
    required this.totalEquipment,
    required this.availableEquipment,
    required this.lowStockCount,
    required this.lowStockItems,
    required this.upcomingMaintenanceCount,
    required this.overdueMaintenanceCount,
    required this.revenue,
  });

  factory AlamgirDashboardStats.fromJson(Map<String, dynamic> json) {
    return AlamgirDashboardStats(
      pendingRequests: json['pendingRequests'] ?? 0,
      activeDeliveries: json['activeDeliveries'] ?? 0,
      totalEquipment: json['totalEquipment'] ?? 0,
      availableEquipment: json['availableEquipment'] ?? 0,
      lowStockCount: json['lowStockCount'] ?? 0,
      lowStockItems: json['lowStockItems'] ?? 0,
      upcomingMaintenanceCount: json['upcomingMaintenanceCount'] ?? 0,
      overdueMaintenanceCount: json['overdueMaintenanceCount'] ?? 0,
      revenue: RevenueStats.fromJson(json['revenue'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pendingRequests': pendingRequests,
      'activeDeliveries': activeDeliveries,
      'totalEquipment': totalEquipment,
      'availableEquipment': availableEquipment,
      'lowStockCount': lowStockCount,
      'lowStockItems': lowStockItems,
      'upcomingMaintenanceCount': upcomingMaintenanceCount,
      'overdueMaintenanceCount': overdueMaintenanceCount,
      'revenue': revenue.toJson(),
    };
  }
}

class RevenueStats {
  final double totalRevenue;
  final int totalRequests;

  RevenueStats({
    this.totalRevenue = 0,
    this.totalRequests = 0,
  });

  factory RevenueStats.fromJson(Map<String, dynamic> json) {
    return RevenueStats(
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0,
      totalRequests: json['totalRequests'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRevenue': totalRevenue,
      'totalRequests': totalRequests,
    };
  }
}

/// Helper to format equipment status for display
String formatEquipmentRequestStatus(EquipmentRequestStatus status) {
  switch (status) {
    case EquipmentRequestStatus.pendingDoctorApproval:
      return 'Pending Doctor Approval';
    case EquipmentRequestStatus.doctorApproved:
      return 'Doctor Approved';
    case EquipmentRequestStatus.doctorRejected:
      return 'Doctor Rejected';
    case EquipmentRequestStatus.pendingAlamgirApproval:
      return 'Pending Alamgir Approval';
    case EquipmentRequestStatus.alamgirApproved:
      return 'Alamgir Approved';
    case EquipmentRequestStatus.alamgirRejected:
      return 'Alamgir Rejected';
    case EquipmentRequestStatus.inProcess:
      return 'In Process';
    case EquipmentRequestStatus.dispatched:
      return 'Dispatched';
    case EquipmentRequestStatus.delivered:
      return 'Delivered';
    case EquipmentRequestStatus.inUse:
      return 'In Use';
    case EquipmentRequestStatus.returnRequested:
      return 'Return Requested';
    case EquipmentRequestStatus.returned:
      return 'Returned';
    case EquipmentRequestStatus.cancelled:
      return 'Cancelled';
  }
}

/// Helper to get color for equipment request status
Color getEquipmentRequestStatusColor(EquipmentRequestStatus status) {
  switch (status) {
    case EquipmentRequestStatus.pendingDoctorApproval:
      return Colors.orange;
    case EquipmentRequestStatus.doctorApproved:
      return Colors.blue;
    case EquipmentRequestStatus.doctorRejected:
      return Colors.red;
    case EquipmentRequestStatus.pendingAlamgirApproval:
      return Colors.purple;
    case EquipmentRequestStatus.alamgirApproved:
      return Colors.green;
    case EquipmentRequestStatus.alamgirRejected:
      return Colors.red;
    case EquipmentRequestStatus.inProcess:
      return Colors.indigo;
    case EquipmentRequestStatus.dispatched:
      return Colors.teal;
    case EquipmentRequestStatus.delivered:
      return Colors.green[700]!;
    case EquipmentRequestStatus.inUse:
      return Colors.indigo;
    case EquipmentRequestStatus.returnRequested:
      return Colors.amber;
    case EquipmentRequestStatus.returned:
      return Colors.grey;
    case EquipmentRequestStatus.cancelled:
      return Colors.red.shade300;
  }
}

