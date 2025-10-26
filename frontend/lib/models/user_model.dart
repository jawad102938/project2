import '../utils/constants.dart';

// Type aliases for easier usage
typedef Patient = PatientUser;
typedef Doctor = DoctorUser;

/// Base User class
class User {
  final String id;
  final String email;
  final UserRole role;
  final String status;
  final String? profileImage;
  final DateTime? lastLogin;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
    this.profileImage,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      role: _parseRole(json['role']),
      status: json['status'] ?? 'active',
      profileImage: json['profileImage'],
      lastLogin: json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role.name,
      'status': status,
      'profileImage': profileImage,
      'lastLogin': lastLogin?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static UserRole _parseRole(String? role) {
    switch (role?.toLowerCase()) {
      case 'patient':
        return UserRole.patient;
      case 'doctor':
        return UserRole.doctor;
      case 'admin':
        return UserRole.admin;
      case 'alamgir':
        return UserRole.alamgir;
      default:
        return UserRole.patient;
    }
  }
}

/// Patient-specific model
class PatientUser extends User {
  final String firstName;
  final String lastName;
  final String phone;
  final DateTime dateOfBirth;
  final String gender;
  final String? bloodGroup;
  final Address? address;
  final EmergencyContact? emergencyContact;
  final MedicalHistory? medicalHistory;

  PatientUser({
    required super.id,
    required super.email,
    required super.role,
    required super.status,
    super.profileImage,
    super.lastLogin,
    required super.createdAt,
    required super.updatedAt,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.dateOfBirth,
    required this.gender,
    this.bloodGroup,
    this.address,
    this.emergencyContact,
    this.medicalHistory,
  });

  String get fullName => '$firstName $lastName';

  factory PatientUser.fromJson(Map<String, dynamic> json) {
    return PatientUser(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      role: UserRole.patient,
      status: json['status'] ?? 'active',
      profileImage: json['profileImage'],
      lastLogin: json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      phone: json['phone'] ?? '',
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      gender: json['gender'] ?? '',
      bloodGroup: json['bloodGroup'],
      address: json['address'] != null ? Address.fromJson(json['address']) : null,
      emergencyContact: json['emergencyContact'] != null 
          ? EmergencyContact.fromJson(json['emergencyContact']) 
          : null,
      medicalHistory: json['medicalHistory'] != null 
          ? MedicalHistory.fromJson(json['medicalHistory']) 
          : null,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'phone': phone,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'bloodGroup': bloodGroup,
      'address': address?.toJson(),
      'emergencyContact': emergencyContact?.toJson(),
      'medicalHistory': medicalHistory?.toJson(),
    };
  }
}

/// Doctor-specific model
class DoctorUser extends User {
  final String firstName;
  final String lastName;
  final String phone;
  final String specialization;
  final List<Qualification> qualifications;
  final String licenseNumber;
  final int experience;
  final double onlineConsultationFee;
  final double homeVisitFee;
  final String bio;
  final List<String> languages;
  final Map<String, dynamic>? availability;
  final Rating rating;
  final bool isVerified;

  DoctorUser({
    required super.id,
    required super.email,
    required super.role,
    required super.status,
    super.profileImage,
    super.lastLogin,
    required super.createdAt,
    required super.updatedAt,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.specialization,
    required this.qualifications,
    required this.licenseNumber,
    required this.experience,
    required this.onlineConsultationFee,
    required this.homeVisitFee,
    required this.bio,
    required this.languages,
    this.availability,
    required this.rating,
    required this.isVerified,
  });

  String get fullName => 'Dr. $firstName $lastName';

  factory DoctorUser.fromJson(Map<String, dynamic> json) {
    return DoctorUser(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      role: UserRole.doctor,
      status: json['status'] ?? 'pending',
      profileImage: json['profileImage'],
      lastLogin: json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      phone: json['phone'] ?? '',
      specialization: json['specialization'] ?? '',
      qualifications: (json['qualifications'] as List?)
          ?.map((q) => Qualification.fromJson(q))
          .toList() ?? [],
      licenseNumber: json['licenseNumber'] ?? '',
      experience: json['experience'] ?? 0,
      onlineConsultationFee: (json['onlineConsultationFee'] ?? 0).toDouble(),
      homeVisitFee: (json['homeVisitFee'] ?? 0).toDouble(),
      bio: json['bio'] ?? '',
      languages: List<String>.from(json['languages'] ?? []),
      availability: json['availability'],
      rating: Rating.fromJson(json['rating'] ?? {}),
      isVerified: json['isVerified'] ?? false,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'phone': phone,
      'specialization': specialization,
      'qualifications': qualifications.map((q) => q.toJson()).toList(),
      'licenseNumber': licenseNumber,
      'experience': experience,
      'onlineConsultationFee': onlineConsultationFee,
      'homeVisitFee': homeVisitFee,
      'bio': bio,
      'languages': languages,
      'availability': availability,
      'rating': rating.toJson(),
      'isVerified': isVerified,
    };
  }
}

/// Supporting classes

class Address {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  Address({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zipCode'] ?? '',
      country: json['country'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
    };
  }
}

class EmergencyContact {
  final String name;
  final String relationship;
  final String phone;

  EmergencyContact({
    required this.name,
    required this.relationship,
    required this.phone,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name'] ?? '',
      relationship: json['relationship'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'relationship': relationship,
      'phone': phone,
    };
  }
}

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

  Map<String, dynamic> toJson() {
    return {
      'conditions': conditions,
      'surgeries': surgeries,
      'medications': medications,
      'allergies': allergies,
    };
  }
}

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

class Rating {
  final double average;
  final int count;

  Rating({
    required this.average,
    required this.count,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      average: (json['average'] ?? 0).toDouble(),
      count: json['count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'average': average,
      'count': count,
    };
  }
}

/// Auth response model
class AuthResponse {
  final User user;
  final String token;

  AuthResponse({
    required this.user,
    required this.token,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // Parse user based on role
    final userData = json['user'] ?? {};
    
    // Handle null or missing user data
    if (userData.isEmpty) {
      throw Exception('Invalid auth response: user data is missing');
    }
    
    final role = userData['role'] as String?;
    
    User user;
    switch (role?.toLowerCase()) {
      case 'patient':
        user = PatientUser.fromJson(userData);
        break;
      case 'doctor':
        user = DoctorUser.fromJson(userData);
        break;
      default:
        user = User.fromJson(userData);
    }

    return AuthResponse(
      user: user,
      token: json['token'] ?? '',
    );
  }
}

