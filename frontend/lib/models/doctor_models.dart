import 'appointment_model.dart';

/// Doctor Dashboard Statistics
class DoctorDashboardStats {
  final int todayAppointments;
  final int pendingToday;
  final int totalPatients;
  final double monthlyEarnings;
  final double rating;
  final int totalReviews;
  final int upcomingAppointments;

  DoctorDashboardStats({
    required this.todayAppointments,
    required this.pendingToday,
    required this.totalPatients,
    required this.monthlyEarnings,
    required this.rating,
    required this.totalReviews,
    required this.upcomingAppointments,
  });

  factory DoctorDashboardStats.fromJson(Map<String, dynamic> json) {
    return DoctorDashboardStats(
      todayAppointments: json['todayAppointments'] ?? 0,
      pendingToday: json['pendingToday'] ?? 0,
      totalPatients: json['totalPatients'] ?? 0,
      monthlyEarnings: ((json['monthlyEarnings'] ?? 0) as num).toDouble(),
      rating: ((json['rating'] ?? 0) as num).toDouble(),
      totalReviews: json['totalReviews'] ?? 0,
      upcomingAppointments: json['upcomingAppointments'] ?? 0,
    );
  }
}

/// Medication in a prescription
class Medication {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;
  final String? instructions;

  Medication({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
    this.instructions,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      name: json['name'] ?? '',
      dosage: json['dosage'] ?? '',
      frequency: json['frequency'] ?? '',
      duration: json['duration'] ?? '',
      instructions: json['instructions'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      if (instructions != null) 'instructions': instructions,
    };
  }
}

/// Prescription
class Prescription {
  final String id;
  final String patientId;
  final String doctorId;
  final String? appointmentId;
  final String diagnosis;
  final List<Medication> medications;
  final List<String> labTests;
  final String? notes;
  final DateTime? followUpDate;
  final String status;
  final String? digitalSignature;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Populated fields
  final PatientInfo? patient;
  final DoctorInfo? doctor;

  Prescription({
    required this.id,
    required this.patientId,
    required this.doctorId,
    this.appointmentId,
    required this.diagnosis,
    required this.medications,
    required this.labTests,
    this.notes,
    this.followUpDate,
    required this.status,
    this.digitalSignature,
    required this.createdAt,
    required this.updatedAt,
    this.patient,
    this.doctor,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      id: json['_id'] ?? json['id'] ?? '',
      patientId: json['patient'] is String ? json['patient'] : json['patient']?['_id'] ?? '',
      doctorId: json['doctor'] is String ? json['doctor'] : json['doctor']?['_id'] ?? '',
      appointmentId: json['appointment'],
      diagnosis: json['diagnosis'] ?? '',
      medications: (json['medications'] as List?)
          ?.map((m) => Medication.fromJson(m))
          .toList() ?? [],
      labTests: List<String>.from(json['labTests'] ?? []),
      notes: json['notes'],
      followUpDate: json['followUpDate'] != null 
          ? DateTime.parse(json['followUpDate']) 
          : null,
      status: json['status'] ?? 'active',
      digitalSignature: json['digitalSignature'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      patient: json['patient'] is Map ? PatientInfo.fromJson(json['patient']) : null,
      doctor: json['doctor'] is Map ? DoctorInfo.fromJson(json['doctor']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      if (appointmentId != null) 'appointmentId': appointmentId,
      'diagnosis': diagnosis,
      'medications': medications.map((m) => m.toJson()).toList(),
      'labTests': labTests,
      if (notes != null) 'notes': notes,
      if (followUpDate != null) 'followUpDate': followUpDate!.toIso8601String(),
      'status': status,
      if (digitalSignature != null) 'digitalSignature': digitalSignature,
    };
  }
}

/// Patient basic info for prescriptions
class PatientInfo {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? bloodGroup;

  PatientInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
  });

  factory PatientInfo.fromJson(Map<String, dynamic> json) {
    return PatientInfo(
      id: json['_id'] ?? json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      dateOfBirth: json['dateOfBirth'] != null 
          ? DateTime.parse(json['dateOfBirth']) 
          : null,
      gender: json['gender'],
      bloodGroup: json['bloodGroup'],
    );
  }

  String get fullName => '$firstName $lastName';
  
  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    int age = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }
}

/// Doctor basic info
class DoctorInfo {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String specialization;
  final String licenseNumber;

  DoctorInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.specialization,
    required this.licenseNumber,
  });

  factory DoctorInfo.fromJson(Map<String, dynamic> json) {
    return DoctorInfo(
      id: json['_id'] ?? json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      specialization: json['specialization'] ?? '',
      licenseNumber: json['licenseNumber'] ?? '',
    );
  }

  String get fullName => 'Dr. $firstName $lastName';
}

/// Medical History Summary
class MedicalHistory {
  final List<String> conditions;
  final List<String> surgeries;
  final List<String> medications;
  final List<String> allergies;

  MedicalHistory({
    required this.conditions,
    required this.surgeries,
    required this.medications,
    required this.allergies,
  });

  factory MedicalHistory.fromJson(Map<String, dynamic> json) {
    return MedicalHistory(
      conditions: List<String>.from(json['conditions'] ?? []),
      surgeries: List<String>.from(json['surgeries'] ?? []),
      medications: List<String>.from(json['medications'] ?? []),
      allergies: List<String>.from(json['allergies'] ?? []),
    );
  }
}

/// Patient Medical Record
class PatientMedicalRecord {
  final PatientInfo patient;
  final MedicalHistory? medicalHistory;
  final List<Appointment> appointments;
  final List<Prescription> prescriptions;

  PatientMedicalRecord({
    required this.patient,
    this.medicalHistory,
    required this.appointments,
    required this.prescriptions,
  });

  factory PatientMedicalRecord.fromJson(Map<String, dynamic> json) {
    return PatientMedicalRecord(
      patient: PatientInfo.fromJson(json['patient']),
      medicalHistory: json['patient']?['medicalHistory'] != null
          ? MedicalHistory.fromJson(json['patient']['medicalHistory'])
          : null,
      appointments: (json['appointments'] as List?)
          ?.map((a) => Appointment.fromJson(a))
          .toList() ?? [],
      prescriptions: (json['prescriptions'] as List?)
          ?.map((p) => Prescription.fromJson(p))
          .toList() ?? [],
    );
  }
}

/// Earnings Report
class EarningsReport {
  final double totalEarnings;
  final int totalConsultations;
  final String period;
  final Map<String, EarningsByType> byType;
  final Map<String, DailyEarnings> dailyBreakdown;
  final List<Appointment> recentAppointments;

  EarningsReport({
    required this.totalEarnings,
    required this.totalConsultations,
    required this.period,
    required this.byType,
    required this.dailyBreakdown,
    required this.recentAppointments,
  });

  factory EarningsReport.fromJson(Map<String, dynamic> json) {
    final byTypeMap = <String, EarningsByType>{};
    if (json['byType'] is Map) {
      (json['byType'] as Map).forEach((key, value) {
        byTypeMap[key] = EarningsByType.fromJson(value);
      });
    }

    final dailyMap = <String, DailyEarnings>{};
    if (json['dailyBreakdown'] is Map) {
      (json['dailyBreakdown'] as Map).forEach((key, value) {
        dailyMap[key] = DailyEarnings.fromJson(value);
      });
    }

    return EarningsReport(
      totalEarnings: ((json['totalEarnings'] ?? 0) as num).toDouble(),
      totalConsultations: json['totalConsultations'] ?? 0,
      period: json['period'] ?? 'month',
      byType: byTypeMap,
      dailyBreakdown: dailyMap,
      recentAppointments: (json['appointments'] as List?)
          ?.map((a) => Appointment.fromJson(a))
          .toList() ?? [],
    );
  }

  double get averageFee => totalConsultations > 0 
      ? totalEarnings / totalConsultations 
      : 0.0;
}

/// Earnings by consultation type
class EarningsByType {
  final int count;
  final double earnings;

  EarningsByType({
    required this.count,
    required this.earnings,
  });

  factory EarningsByType.fromJson(Map<String, dynamic> json) {
    return EarningsByType(
      count: json['count'] ?? 0,
      earnings: ((json['earnings'] ?? 0) as num).toDouble(),
    );
  }
}

/// Daily earnings breakdown
class DailyEarnings {
  final int count;
  final double earnings;

  DailyEarnings({
    required this.count,
    required this.earnings,
  });

  factory DailyEarnings.fromJson(Map<String, dynamic> json) {
    return DailyEarnings(
      count: json['count'] ?? 0,
      earnings: ((json['earnings'] ?? 0) as num).toDouble(),
    );
  }
}

/// Availability Slot
class AvailabilitySlot {
  final String? id;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAvailable;
  final bool isBooked;

  AvailabilitySlot({
    this.id,
    required this.startTime,
    required this.endTime,
    this.isAvailable = true,
    this.isBooked = false,
  });

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) {
    return AvailabilitySlot(
      id: json['_id'] ?? json['id'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      isAvailable: json['isAvailable'] ?? true,
      isBooked: json['isBooked'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'isAvailable': isAvailable,
      'isBooked': isBooked,
    };
  }
}

