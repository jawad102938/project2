const mongoose = require('mongoose');

const bankAccountSchema = new mongoose.Schema({
  accountName: {
    type: String,
    required: [true, 'Account name is required']
  },
  bankName: {
    type: String,
    required: [true, 'Bank name is required']
  },
  accountNumber: {
    type: String,
    required: [true, 'Account number is required']
  },
  accountType: {
    type: String,
    enum: ['checking', 'savings', 'business'],
    default: 'business'
  },
  currency: {
    type: String,
    default: 'USD'
  },
  swiftCode: String,
  routingNumber: String,
  branchName: String,
  branchCode: String,
  // Account status
  isActive: {
    type: Boolean,
    default: true
  },
  isPrimary: {
    type: Boolean,
    default: false
  },
  // Usage tracking
  usageCount: {
    type: Number,
    default: 0
  },
  totalReceived: {
    type: Number,
    default: 0
  },
  lastUsedAt: Date,
  // Limits and thresholds
  dailyLimit: {
    type: Number,
    default: 10000
  },
  monthlyLimit: {
    type: Number,
    default: 100000
  },
  // Additional info
  instructions: String,
  notes: String,
  qrCodeUrl: String,
  // Metadata
  metadata: {
    type: Map,
    of: mongoose.Schema.Types.Mixed
  }
}, {
  timestamps: true
});

// Indexes
bankAccountSchema.index({ isActive: 1, isPrimary: 1 });
bankAccountSchema.index({ usageCount: 1 });

// Instance method to increment usage
bankAccountSchema.methods.recordUsage = function(amount) {
  this.usageCount += 1;
  this.totalReceived += amount;
  this.lastUsedAt = new Date();
};

// Instance method to get public JSON
bankAccountSchema.methods.toPublicJSON = function() {
  return {
    id: this._id,
    accountName: this.accountName,
    bankName: this.bankName,
    accountNumber: this.accountNumber,
    accountType: this.accountType,
    currency: this.currency,
    swiftCode: this.swiftCode,
    routingNumber: this.routingNumber,
    branchName: this.branchName,
    branchCode: this.branchCode,
    instructions: this.instructions,
    qrCodeUrl: this.qrCodeUrl,
    isActive: this.isActive
  };
};

// Static method to get least used active account
bankAccountSchema.statics.getLeastUsedAccount = async function() {
  return await this.findOne({ isActive: true })
    .sort({ usageCount: 1 })
    .exec();
};

// Static method to get primary account
bankAccountSchema.statics.getPrimaryAccount = async function() {
  return await this.findOne({ isActive: true, isPrimary: true }).exec();
};

module.exports = mongoose.model('BankAccount', bankAccountSchema);

