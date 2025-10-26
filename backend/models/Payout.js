const mongoose = require('mongoose');

const payoutSchema = new mongoose.Schema({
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
    enum: ['pending', 'processing', 'completed', 'failed', 'cancelled'],
    default: 'pending'
  },
  payoutMethod: {
    type: String,
    enum: ['bank_transfer', 'mobile_money', 'check', 'cash'],
    default: 'bank_transfer'
  },
  // Doctor bank details
  bankDetails: {
    accountName: String,
    bankName: String,
    accountNumber: String,
    swiftCode: String,
    routingNumber: String
  },
  // Related payments
  payments: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Payment'
  }],
  // Transaction details
  transactionReference: String,
  transactionDate: Date,
  processingFee: {
    type: Number,
    default: 0
  },
  netAmount: Number,
  // Processing info
  processedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User'
  },
  processedAt: Date,
  processingNotes: String,
  // Failure info
  failureReason: String,
  failedAt: Date,
  // Metadata
  metadata: {
    type: Map,
    of: mongoose.Schema.Types.Mixed
  }
}, {
  timestamps: true
});

// Indexes
payoutSchema.index({ doctor: 1 });
payoutSchema.index({ status: 1 });
payoutSchema.index({ createdAt: -1 });

// Calculate net amount after processing fee
payoutSchema.methods.calculateNetAmount = function(processingFeePercentage = 2) {
  this.processingFee = (this.amount * processingFeePercentage) / 100;
  this.netAmount = this.amount - this.processingFee;
};

// Instance method to mark as completed
payoutSchema.methods.markCompleted = function(processedBy, transactionReference) {
  this.status = 'completed';
  this.processedBy = processedBy;
  this.processedAt = new Date();
  this.transactionDate = new Date();
  this.transactionReference = transactionReference;
};

// Instance method to mark as failed
payoutSchema.methods.markFailed = function(reason) {
  this.status = 'failed';
  this.failureReason = reason;
  this.failedAt = new Date();
};

// Instance method to get public JSON
payoutSchema.methods.toPublicJSON = function() {
  return {
    id: this._id,
    doctorId: this.doctor,
    amount: this.amount,
    currency: this.currency,
    status: this.status,
    payoutMethod: this.payoutMethod,
    bankDetails: this.bankDetails,
    transactionReference: this.transactionReference,
    transactionDate: this.transactionDate,
    processingFee: this.processingFee,
    netAmount: this.netAmount,
    processedAt: this.processedAt,
    failureReason: this.failureReason,
    createdAt: this.createdAt,
    updatedAt: this.updatedAt
  };
};

module.exports = mongoose.model('Payout', payoutSchema);

