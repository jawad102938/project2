const mongoose = require('mongoose');

const maintenanceLogSchema = new mongoose.Schema({
  equipment: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Equipment',
    required: true,
  },
  maintenanceType: {
    type: String,
    enum: ['Preventive', 'Corrective', 'Inspection', 'Calibration', 'Repair'],
    required: true,
  },
  scheduledDate: {
    type: Date,
    required: true,
  },
  actualDate: Date,
  status: {
    type: String,
    enum: ['scheduled', 'in_progress', 'completed', 'cancelled', 'overdue'],
    default: 'scheduled',
  },
  technician: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
  },
  description: {
    type: String,
    required: true,
  },
  issuesFound: {
    type: String,
  },
  actionsTaken: {
    type: String,
  },
  partsReplaced: [{
    partName: String,
    partNumber: String,
    quantity: Number,
    cost: Number,
  }],
  conditionBefore: {
    type: String,
    enum: ['Excellent', 'Good', 'Fair', 'Poor'],
  },
  conditionAfter: {
    type: String,
    enum: ['Excellent', 'Good', 'Fair', 'Poor'],
  },
  cost: {
    laborCost: {
      type: Number,
      default: 0,
    },
    partsCost: {
      type: Number,
      default: 0,
    },
    totalCost: {
      type: Number,
      default: 0,
    },
  },
  duration: {
    type: Number, // in minutes
  },
  nextMaintenanceDate: Date,
  priority: {
    type: String,
    enum: ['Low', 'Medium', 'High', 'Critical'],
    default: 'Medium',
  },
  photos: [{
    url: String,
    caption: String,
    timestamp: Date,
  }],
  documents: [{
    name: String,
    url: String,
    type: String,
  }],
  isRecurring: {
    type: Boolean,
    default: false,
  },
  recurrencePattern: {
    frequency: {
      type: String,
      enum: ['Daily', 'Weekly', 'Monthly', 'Quarterly', 'Yearly'],
    },
    interval: Number,
  },
  notes: String,
  internalNotes: String,
}, {
  timestamps: true,
});

// Pre-find middleware to populate references
maintenanceLogSchema.pre(/^find/, function(next) {
  this.populate('equipment', 'name category inventory')
      .populate('technician', 'firstName lastName email phoneNumber');
  next();
});

// Method to calculate total cost
maintenanceLogSchema.methods.calculateTotalCost = function() {
  const partsCost = this.partsReplaced.reduce((sum, part) => sum + (part.cost || 0), 0);
  this.cost.partsCost = partsCost;
  this.cost.totalCost = this.cost.laborCost + this.cost.partsCost;
  return this.cost.totalCost;
};

// Method to mark as overdue
maintenanceLogSchema.methods.checkOverdue = function() {
  if (this.status === 'scheduled' && new Date() > this.scheduledDate) {
    this.status = 'overdue';
    return true;
  }
  return false;
};

// Static method to find upcoming maintenance
maintenanceLogSchema.statics.findUpcomingMaintenance = function(days = 7) {
  const startDate = new Date();
  const endDate = new Date();
  endDate.setDate(endDate.getDate() + days);
  
  return this.find({
    status: 'scheduled',
    scheduledDate: {
      $gte: startDate,
      $lte: endDate,
    },
  }).sort({ scheduledDate: 1 });
};

// Static method to find overdue maintenance
maintenanceLogSchema.statics.findOverdueMaintenance = function() {
  return this.find({
    status: { $in: ['scheduled', 'overdue'] },
    scheduledDate: { $lt: new Date() },
  }).sort({ scheduledDate: 1 });
};

const MaintenanceLog = mongoose.model('MaintenanceLog', maintenanceLogSchema);

module.exports = MaintenanceLog;

