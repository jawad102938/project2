const mongoose = require('mongoose');

const transactionAuditSchema = new mongoose.Schema({
  transactionType: {
    type: String,
    enum: ['payment', 'payout', 'refund', 'adjustment', 'fee'],
    required: true
  },
  relatedModel: {
    type: String,
    enum: ['Payment', 'Payout', 'Appointment'],
    required: true
  },
  relatedId: {
    type: mongoose.Schema.Types.ObjectId,
    required: true,
    refPath: 'relatedModel'
  },
  // Who performed the action
  performedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  userRole: {
    type: String,
    enum: ['patient', 'doctor', 'admin', 'system'],
    required: true
  },
  // Action details
  action: {
    type: String,
    required: true
  },
  actionDescription: String,
  // Previous and new state
  previousState: {
    type: Map,
    of: mongoose.Schema.Types.Mixed
  },
  newState: {
    type: Map,
    of: mongoose.Schema.Types.Mixed
  },
  // Financial details
  amount: Number,
  currency: {
    type: String,
    default: 'USD'
  },
  // Request details
  ipAddress: String,
  userAgent: String,
  requestData: {
    type: Map,
    of: mongoose.Schema.Types.Mixed
  },
  responseData: {
    type: Map,
    of: mongoose.Schema.Types.Mixed
  },
  // Status
  status: {
    type: String,
    enum: ['success', 'failed', 'pending'],
    default: 'success'
  },
  errorMessage: String,
  // Additional metadata
  tags: [String],
  notes: String,
  metadata: {
    type: Map,
    of: mongoose.Schema.Types.Mixed
  }
}, {
  timestamps: true
});

// Indexes
transactionAuditSchema.index({ transactionType: 1 });
transactionAuditSchema.index({ relatedModel: 1, relatedId: 1 });
transactionAuditSchema.index({ performedBy: 1 });
transactionAuditSchema.index({ createdAt: -1 });
transactionAuditSchema.index({ status: 1 });

// Static method to log payment action
transactionAuditSchema.statics.logPaymentAction = async function(data) {
  return await this.create({
    transactionType: 'payment',
    relatedModel: 'Payment',
    relatedId: data.paymentId,
    performedBy: data.userId,
    userRole: data.userRole,
    action: data.action,
    actionDescription: data.description,
    previousState: data.previousState,
    newState: data.newState,
    amount: data.amount,
    ipAddress: data.ipAddress,
    userAgent: data.userAgent,
    status: data.status || 'success',
    tags: data.tags,
    notes: data.notes
  });
};

// Static method to log payout action
transactionAuditSchema.statics.logPayoutAction = async function(data) {
  return await this.create({
    transactionType: 'payout',
    relatedModel: 'Payout',
    relatedId: data.payoutId,
    performedBy: data.userId,
    userRole: data.userRole,
    action: data.action,
    actionDescription: data.description,
    previousState: data.previousState,
    newState: data.newState,
    amount: data.amount,
    ipAddress: data.ipAddress,
    userAgent: data.userAgent,
    status: data.status || 'success',
    tags: data.tags,
    notes: data.notes
  });
};

// Instance method to get public JSON
transactionAuditSchema.methods.toPublicJSON = function() {
  return {
    id: this._id,
    transactionType: this.transactionType,
    relatedModel: this.relatedModel,
    relatedId: this.relatedId,
    performedBy: this.performedBy,
    userRole: this.userRole,
    action: this.action,
    actionDescription: this.actionDescription,
    amount: this.amount,
    currency: this.currency,
    status: this.status,
    createdAt: this.createdAt
  };
};

module.exports = mongoose.model('TransactionAudit', transactionAuditSchema);

