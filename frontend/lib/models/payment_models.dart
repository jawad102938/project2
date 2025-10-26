import 'package:mediconnect/models/user_model.dart';
import 'package:mediconnect/models/appointment_model.dart';

/// Payment Model
class Payment {
  final String id;
  final String appointmentId;
  final String patientId;
  final String doctorId;
  final double amount;
  final String currency;
  final String status;
  final String paymentMethod;
  final String? referenceNumber;
  final BankAccount? bankAccount;
  final PaymentProof? proofOfPayment;
  final TransactionDetails? transactionDetails;
  final VerificationStatus? verificationStatus;
  final double platformFee;
  final double doctorEarnings;
  final String payoutStatus;
  final DateTime? payoutDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Payment({
    required this.id,
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.paymentMethod,
    this.referenceNumber,
    this.bankAccount,
    this.proofOfPayment,
    this.transactionDetails,
    this.verificationStatus,
    required this.platformFee,
    required this.doctorEarnings,
    required this.payoutStatus,
    this.payoutDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] ?? json['_id'] ?? '',
      appointmentId: json['appointmentId'] ?? json['appointment'] ?? '',
      patientId: json['patientId'] ?? json['patient'] ?? '',
      doctorId: json['doctorId'] ?? json['doctor'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'USD',
      status: json['status'] ?? 'pending',
      paymentMethod: json['paymentMethod'] ?? 'bank_transfer',
      referenceNumber: json['referenceNumber'],
      bankAccount: json['bankAccount'] != null 
          ? BankAccount.fromJson(json['bankAccount'] is Map ? json['bankAccount'] : {})
          : null,
      proofOfPayment: json['proofOfPayment'] != null
          ? PaymentProof.fromJson(json['proofOfPayment'])
          : null,
      transactionDetails: json['transactionDetails'] != null
          ? TransactionDetails.fromJson(json['transactionDetails'])
          : null,
      verificationStatus: json['verificationStatus'] != null
          ? VerificationStatus.fromJson(json['verificationStatus'])
          : null,
      platformFee: (json['platformFee'] ?? 0).toDouble(),
      doctorEarnings: (json['doctorEarnings'] ?? 0).toDouble(),
      payoutStatus: json['payoutStatus'] ?? 'pending',
      payoutDate: json['payoutDate'] != null 
          ? DateTime.parse(json['payoutDate']) 
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appointmentId': appointmentId,
      'patientId': patientId,
      'doctorId': doctorId,
      'amount': amount,
      'currency': currency,
      'status': status,
      'paymentMethod': paymentMethod,
      'referenceNumber': referenceNumber,
      'platformFee': platformFee,
      'doctorEarnings': doctorEarnings,
      'payoutStatus': payoutStatus,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'proof_uploaded':
        return 'Proof Uploaded';
      case 'verified':
        return 'Verified';
      case 'rejected':
        return 'Rejected';
      case 'refunded':
        return 'Refunded';
      case 'completed':
        return 'Completed';
      default:
        return status;
    }
  }
}

/// Bank Account Model
class BankAccount {
  final String id;
  final String accountName;
  final String bankName;
  final String accountNumber;
  final String accountType;
  final String currency;
  final String? swiftCode;
  final String? routingNumber;
  final String? branchName;
  final String? branchCode;
  final String? instructions;
  final String? qrCodeUrl;
  final bool isActive;

  BankAccount({
    required this.id,
    required this.accountName,
    required this.bankName,
    required this.accountNumber,
    required this.accountType,
    required this.currency,
    this.swiftCode,
    this.routingNumber,
    this.branchName,
    this.branchCode,
    this.instructions,
    this.qrCodeUrl,
    required this.isActive,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      id: json['id'] ?? json['_id'] ?? '',
      accountName: json['accountName'] ?? '',
      bankName: json['bankName'] ?? '',
      accountNumber: json['accountNumber'] ?? '',
      accountType: json['accountType'] ?? 'business',
      currency: json['currency'] ?? 'USD',
      swiftCode: json['swiftCode'],
      routingNumber: json['routingNumber'],
      branchName: json['branchName'],
      branchCode: json['branchCode'],
      instructions: json['instructions'],
      qrCodeUrl: json['qrCodeUrl'],
      isActive: json['isActive'] ?? true,
    );
  }
}

/// Payment Proof Model
class PaymentProof {
  final String imageUrl;
  final DateTime uploadedAt;
  final String? fileName;
  final int? fileSize;

  PaymentProof({
    required this.imageUrl,
    required this.uploadedAt,
    this.fileName,
    this.fileSize,
  });

  factory PaymentProof.fromJson(Map<String, dynamic> json) {
    return PaymentProof(
      imageUrl: json['imageUrl'] ?? '',
      uploadedAt: DateTime.parse(json['uploadedAt']),
      fileName: json['fileName'],
      fileSize: json['fileSize'],
    );
  }
}

/// Transaction Details Model
class TransactionDetails {
  final String? bankName;
  final String? accountNumber;
  final String? transactionId;
  final DateTime? transactionDate;
  final String? remarks;

  TransactionDetails({
    this.bankName,
    this.accountNumber,
    this.transactionId,
    this.transactionDate,
    this.remarks,
  });

  factory TransactionDetails.fromJson(Map<String, dynamic> json) {
    return TransactionDetails(
      bankName: json['bankName'],
      accountNumber: json['accountNumber'],
      transactionId: json['transactionId'],
      transactionDate: json['transactionDate'] != null
          ? DateTime.parse(json['transactionDate'])
          : null,
      remarks: json['remarks'],
    );
  }
}

/// Verification Status Model
class VerificationStatus {
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final String? verificationNotes;
  final String? rejectionReason;

  VerificationStatus({
    this.verifiedBy,
    this.verifiedAt,
    this.verificationNotes,
    this.rejectionReason,
  });

  factory VerificationStatus.fromJson(Map<String, dynamic> json) {
    return VerificationStatus(
      verifiedBy: json['verifiedBy'],
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.parse(json['verifiedAt'])
          : null,
      verificationNotes: json['verificationNotes'],
      rejectionReason: json['rejectionReason'],
    );
  }
}

/// Payout Model
class Payout {
  final String id;
  final String doctorId;
  final double amount;
  final String currency;
  final String status;
  final String payoutMethod;
  final BankDetails? bankDetails;
  final String? transactionReference;
  final DateTime? transactionDate;
  final double processingFee;
  final double netAmount;
  final DateTime? processedAt;
  final String? processingNotes;
  final String? failureReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  Payout({
    required this.id,
    required this.doctorId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.payoutMethod,
    this.bankDetails,
    this.transactionReference,
    this.transactionDate,
    required this.processingFee,
    required this.netAmount,
    this.processedAt,
    this.processingNotes,
    this.failureReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Payout.fromJson(Map<String, dynamic> json) {
    return Payout(
      id: json['id'] ?? json['_id'] ?? '',
      doctorId: json['doctorId'] ?? json['doctor'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'USD',
      status: json['status'] ?? 'pending',
      payoutMethod: json['payoutMethod'] ?? 'bank_transfer',
      bankDetails: json['bankDetails'] != null
          ? BankDetails.fromJson(json['bankDetails'])
          : null,
      transactionReference: json['transactionReference'],
      transactionDate: json['transactionDate'] != null
          ? DateTime.parse(json['transactionDate'])
          : null,
      processingFee: (json['processingFee'] ?? 0).toDouble(),
      netAmount: (json['netAmount'] ?? 0).toDouble(),
      processedAt: json['processedAt'] != null
          ? DateTime.parse(json['processedAt'])
          : null,
      processingNotes: json['processingNotes'],
      failureReason: json['failureReason'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'processing':
        return 'Processing';
      case 'completed':
        return 'Completed';
      case 'failed':
        return 'Failed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }
}

/// Bank Details Model (for doctor payouts)
class BankDetails {
  final String accountName;
  final String bankName;
  final String accountNumber;
  final String? swiftCode;
  final String? routingNumber;

  BankDetails({
    required this.accountName,
    required this.bankName,
    required this.accountNumber,
    this.swiftCode,
    this.routingNumber,
  });

  factory BankDetails.fromJson(Map<String, dynamic> json) {
    return BankDetails(
      accountName: json['accountName'] ?? '',
      bankName: json['bankName'] ?? '',
      accountNumber: json['accountNumber'] ?? '',
      swiftCode: json['swiftCode'],
      routingNumber: json['routingNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountName': accountName,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'swiftCode': swiftCode,
      'routingNumber': routingNumber,
    };
  }
}

