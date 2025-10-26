const mongoose = require('mongoose');

const appointmentAuditSchema = new mongoose.Schema({
  appointment: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Appointment',
    required: [true, 'Appointment is required']
  },
  action: {
    type: String,
    enum: ['created', 'confirmed', 'cancelled', 'rescheduled', 'completed', 'no_show', 'payment_updated', 'status_changed'],
    required: [true, 'Action is required']
  },
  performedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'User who performed action is required']
  },
  performedByRole: {
    type: String,
    enum: ['patient', 'doctor', 'admin', 'system'],
    required: true
  },
  previousData: {
    type: mongoose.Schema.Types.Mixed,
    default: null
  },
  newData: {
    type: mongoose.Schema.Types.Mixed,
    default: null
  },
  reason: {
    type: String,
    maxlength: 500,
    default: null
  },
  ipAddress: {
    type: String,
    default: null
  },
  userAgent: {
    type: String,
    default: null
  }
}, {
  timestamps: true
});

// Indexes
appointmentAuditSchema.index({ appointment: 1, createdAt: -1 });
appointmentAuditSchema.index({ performedBy: 1, createdAt: -1 });

// Static method to create audit log
appointmentAuditSchema.statics.logAction = async function(appointmentId, action, userId, userRole, data = {}) {
  return await this.create({
    appointment: appointmentId,
    action,
    performedBy: userId,
    performedByRole: userRole,
    previousData: data.previousData || null,
    newData: data.newData || null,
    reason: data.reason || null,
    ipAddress: data.ipAddress || null,
    userAgent: data.userAgent || null
  });
};

// Static method to get appointment history
appointmentAuditSchema.statics.getAppointmentHistory = function(appointmentId) {
  return this.find({ appointment: appointmentId })
    .populate('performedBy', 'firstName lastName email role')
    .sort({ createdAt: -1 });
};

const AppointmentAudit = mongoose.model('AppointmentAudit', appointmentAuditSchema);

module.exports = AppointmentAudit;

