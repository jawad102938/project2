const mongoose = require('mongoose');

const paymentSchema = new mongoose.Schema({
  appointment: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Appointment',
    required: true
  },
  patient: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  doctor: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  amount: {
    type: Number,
    required: true,
    min: 0
  },
  currency: {
    type: String,
    default: 'USD'
  },
  status: {
    type: String,
    enum: ['pending', 'proof_uploaded', 'verified', 'rejected', 'refunded', 'completed'],
    default: 'pending'
  },
  paymentMethod: {
    type: String,
    enum: ['bank_transfer', 'card', 'mobile_money', 'cash'],
    default: 'bank_transfer'
  },
  // Bank transfer details
  bankAccount: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'BankAccount'
  },
  referenceNumber: {
    type: String,
    unique: true,
    sparse: true
  },
  // Payment proof
  proofOfPayment: {
    imageUrl: String,
    uploadedAt: Date,
    fileName: String,
    fileSize: Number
  },
  transactionDetails: {
    bankName: String,
    accountNumber: String,
    transactionId: String,
    transactionDate: Date,
    remarks: String
  },
  // Verification
  verificationStatus: {
    verifiedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User'
    },
    verifiedAt: Date,
    verificationNotes: String,
    rejectionReason: String
  },
  // Financial tracking
  platformFee: {
    type: Number,
    default: 0
  },
  doctorEarnings: {
    type: Number,
    default: 0
  },
  payoutStatus: {
    type: String,
    enum: ['pending', 'processing', 'completed', 'failed'],
    default: 'pending'
  },
  payoutDate: Date,
  // Metadata
  metadata: {
    type: Map,
    of: mongoose.Schema.Types.Mixed
  }
}, {
  timestamps: true
});

// Indexes
paymentSchema.index({ appointment: 1 });
paymentSchema.index({ patient: 1 });
paymentSchema.index({ doctor: 1 });
paymentSchema.index({ status: 1 });
paymentSchema.index({ referenceNumber: 1 });
paymentSchema.index({ createdAt: -1 });

// Generate unique reference number
paymentSchema.methods.generateReferenceNumber = function() {
  const timestamp = Date.now().toString(36).toUpperCase();
  const random = Math.random().toString(36).substring(2, 8).toUpperCase();
  this.referenceNumber = `MC-${timestamp}-${random}`;
  return this.referenceNumber;
};

// Calculate platform fee and doctor earnings
paymentSchema.methods.calculateEarnings = function(platformFeePercentage = 15) {
  this.platformFee = (this.amount * platformFeePercentage) / 100;
  this.doctorEarnings = this.amount - this.platformFee;
};

// Instance method to get public JSON
paymentSchema.methods.toPublicJSON = function() {
  return {
    id: this._id,
    appointmentId: this.appointment,
    amount: this.amount,
    currency: this.currency,
    status: this.status,
    paymentMethod: this.paymentMethod,
    referenceNumber: this.referenceNumber,
    proofOfPayment: this.proofOfPayment,
    transactionDetails: this.transactionDetails,
    verificationStatus: this.verificationStatus,
    platformFee: this.platformFee,
    doctorEarnings: this.doctorEarnings,
    payoutStatus: this.payoutStatus,
    createdAt: this.createdAt,
    updatedAt: this.updatedAt
  };
};

module.exports = mongoose.model('Payment', paymentSchema);

