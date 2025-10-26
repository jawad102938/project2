/// Doctor qualification
class Qualification {
  final String degree;
  final String institution;
  final int year;

  Qualification({
    required this.degree,
    required this.institution,
    required this.year,
  });

  factory Qualification.fromJson(Map<String, dynamic> json) {
    return Qualification(
      degree: json['degree'] ?? '',
      institution: json['institution'] ?? '',
      year: json['year'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'degree': degree,
      'institution': institution,
      'year': year,
    };
  }
}

/// Doctor Profile for appointment booking
class DoctorProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String specialization;
  final List<Qualification> qualifications;
  final String licenseNumber;
  final int experience;
  final double onlineConsultationFee;
  final double homeVisitFee;
  final String? bio;
  final String status;
  final bool isVerified;
  final double rating;
  final int totalReviews;

  DoctorProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.specialization,
    required this.qualifications,
    required this.licenseNumber,
    required this.experience,
    required this.onlineConsultationFee,
    required this.homeVisitFee,
    this.bio,
    required this.status,
    required this.isVerified,
    this.rating = 0.0,
    this.totalReviews = 0,
  });

  factory DoctorProfile.fromJson(Map<String, dynamic> json) {
    // Parse rating - can be a number or an object {average, count}
    double rating = 0.0;
    int totalReviews = 0;
    
    if (json['rating'] != null) {
      if (json['rating'] is num) {
        rating = (json['rating'] as num).toDouble();
      } else if (json['rating'] is Map) {
        rating = ((json['rating']['average'] ?? 0) as num).toDouble();
        totalReviews = (json['rating']['count'] ?? 0) as int;
      }
    }
    
    // If totalReviews not set from rating object, check separate field
    if (totalReviews == 0 && json['totalReviews'] != null) {
      totalReviews = json['totalReviews'] as int;
    }

    return DoctorProfile(
      id: json['_id'] ?? json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      specialization: json['specialization'] ?? '',
      qualifications: (json['qualifications'] as List?)
          ?.map((q) => Qualification.fromJson(q))
          .toList() ?? [],
      licenseNumber: json['licenseNumber'] ?? '',
      experience: json['experience'] ?? 0,
      onlineConsultationFee: ((json['onlineConsultationFee'] ?? 0) as num).toDouble(),
      homeVisitFee: ((json['homeVisitFee'] ?? 0) as num).toDouble(),
      bio: json['bio'],
      status: json['status'] ?? 'pending',
      isVerified: json['isVerified'] ?? false,
      rating: rating,
      totalReviews: totalReviews,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'specialization': specialization,
      'qualifications': qualifications.map((q) => q.toJson()).toList(),
      'licenseNumber': licenseNumber,
      'experience': experience,
      'onlineConsultationFee': onlineConsultationFee,
      'homeVisitFee': homeVisitFee,
      'bio': bio,
      'status': status,
      'isVerified': isVerified,
      'rating': rating,
      'totalReviews': totalReviews,
    };
  }
}

/// Time slot for appointments
class TimeSlot {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAvailable;
  final bool isBooked;

  TimeSlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
    this.isBooked = false,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      id: json['_id'] ?? json['id'] ?? '',
      startTime: DateTime.parse(json['startTime'] ?? DateTime.now().toIso8601String()),
      endTime: DateTime.parse(json['endTime'] ?? DateTime.now().toIso8601String()),
      isAvailable: json['isAvailable'] ?? false,
      isBooked: json['isBooked'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'isAvailable': isAvailable,
      'isBooked': isBooked,
    };
  }

  @override
  String toString() {
    return '${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')} - ${endTime.hour}:${endTime.minute.toString().padLeft(2, '0')}';
  }
}

/// Appointment model
class Appointment {
  final String id;
  final String patientId;
  final DoctorProfile doctor;
  final String consultationType;
  final DateTime dateTime;
  final String status;
  final double fee;
  final String paymentStatus;
  final String? notes;
  final String? cancelledBy;
  final String? cancellationReason;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Appointment({
    required this.id,
    required this.patientId,
    required this.doctor,
    required this.consultationType,
    required this.dateTime,
    required this.status,
    required this.fee,
    required this.paymentStatus,
    this.notes,
    this.cancelledBy,
    this.cancellationReason,
    this.cancelledAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    // Handle both populated and non-populated doctor
    DoctorProfile doctorProfile;
    if (json['doctor'] is Map) {
      doctorProfile = DoctorProfile.fromJson(json['doctor']);
    } else {
      // If doctor is just an ID, create a minimal doctor profile
      doctorProfile = DoctorProfile(
        id: json['doctor'] ?? '',
        firstName: '',
        lastName: '',
        email: '',
        specialization: '',
        qualifications: [],
        licenseNumber: '',
        experience: 0,
        onlineConsultationFee: 0,
        homeVisitFee: 0,
        status: 'active',
        isVerified: true,
      );
    }

    return Appointment(
      id: json['_id'] ?? json['id'] ?? '',
      patientId: json['patient'] is String 
          ? json['patient'] 
          : json['patient']?['_id'] ?? '',
      doctor: doctorProfile,
      consultationType: json['consultationType'] ?? json['appointmentType'] ?? 'online',
      dateTime: DateTime.parse(json['dateTime'] ?? json['appointmentDate'] ?? DateTime.now().toIso8601String()),
      status: json['status'] ?? 'pending',
      fee: (json['fee'] ?? 0).toDouble(),
      paymentStatus: json['paymentStatus'] ?? 'unpaid',
      notes: json['notes'],
      cancelledBy: json['cancelledBy'],
      cancellationReason: json['cancellationReason'],
      cancelledAt: json['cancelledAt'] != null 
          ? DateTime.parse(json['cancelledAt']) 
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patient': patientId,
      'doctor': doctor.toJson(),
      'consultationType': consultationType,
      'dateTime': dateTime.toIso8601String(),
      'status': status,
      'fee': fee,
      'paymentStatus': paymentStatus,
      'notes': notes,
      'cancelledBy': cancelledBy,
      'cancellationReason': cancellationReason,
      'cancelledAt': cancelledAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool canBeCancelled() {
    final now = DateTime.now();
    final hoursDiff = dateTime.difference(now).inHours;
    return hoursDiff > 2 && ['pending', 'confirmed'].contains(status);
  }

  String get statusText {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      case 'no_show':
        return 'No Show';
      default:
        return status;
    }
  }

  String get consultationTypeText {
    return consultationType == 'online' ? 'Online Consultation' : 'Home Visit';
  }
}

/// Appointment statistics for dashboard
class AppointmentStats {
  final int upcoming;
  final int completed;
  final int cancelled;
  final int total;

  AppointmentStats({
    required this.upcoming,
    required this.completed,
    required this.cancelled,
    required this.total,
  });

  factory AppointmentStats.fromJson(Map<String, dynamic> json) {
    return AppointmentStats(
      upcoming: json['upcoming'] ?? 0,
      completed: json['completed'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}
