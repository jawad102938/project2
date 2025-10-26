const mongoose = require('mongoose');

const equipmentRequestSchema = new mongoose.Schema({
  requestNumber: {
    type: String,
    required: true,
    unique: true,
    index: true,
  },
  patient: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    index: true,
  },
  equipment: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Equipment',
    required: true,
  },
  quantity: {
    type: Number,
    required: true,
    min: 1,
    default: 1,
  },
  rentalPeriod: {
    startDate: {
      type: Date,
      required: true,
    },
    endDate: {
      type: Date,
      required: true,
    },
    duration: {
      type: Number, // in days
      required: true,
    },
  },
  deliveryAddress: {
    street: {
      type: String,
      required: true,
    },
    city: {
      type: String,
      required: true,
    },
    state: {
      type: String,
      required: true,
    },
    zipCode: {
      type: String,
      required: true,
    },
    country: {
      type: String,
      default: 'Pakistan',
    },
    coordinates: {
      latitude: Number,
      longitude: Number,
    },
    landmark: String,
    contactPhone: {
      type: String,
      required: true,
    },
  },
  doctorRecommendation: {
    doctor: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    appointmentId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Appointment',
    },
    notes: String,
    required: {
      type: Boolean,
      default: false,
    },
  },
  doctorApproval: {
    approvedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    approvedAt: Date,
    notes: String,
    rejected: {
      type: Boolean,
      default: false,
    },
    rejectionReason: String,
  },
  status: {
    type: String,
    enum: [
      'pending_doctor_approval',
      'doctor_approved',
      'doctor_rejected',
      'pending_alamgir',
      'alamgir_approved',
      'alamgir_rejected',
      'in_process',
      'dispatched',
      'delivered',
      'in_use',
      'return_requested',
      'returned',
      'cancelled',
    ],
    default: 'pending_doctor_approval',
    index: true,
  },
  statusHistory: [{
    status: String,
    timestamp: {
      type: Date,
      default: Date.now,
    },
    updatedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    notes: String,
  }],
  alamgirApproval: {
    approvedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    approvedAt: Date,
    notes: String,
    rejected: {
      type: Boolean,
      default: false,
    },
    rejectionReason: String,
  },
  deliveryTimeline: [{
    status: {
      type: String,
      required: true,
    },
    timestamp: {
      type: Date,
      default: Date.now,
    },
    notes: String,
    updatedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
  }],
  deliveryPerson: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
  },
  delivery: {
    scheduledDate: Date,
    actualDeliveryDate: Date,
    deliveryTime: String,
    proofOfDelivery: {
      signature: String,
      photos: [String],
      receivedBy: String,
      timestamp: Date,
    },
  },
  return: {
    scheduledDate: Date,
    actualReturnDate: Date,
    condition: {
      type: String,
      enum: ['Excellent', 'Good', 'Fair', 'Damaged'],
    },
    notes: String,
    photos: [String],
  },
  pricing: {
    rentalFee: {
      type: Number,
      required: true,
    },
    securityDeposit: {
      type: Number,
      required: true,
    },
    deliveryFee: {
      type: Number,
      default: 0,
    },
    setupFee: {
      type: Number,
      default: 0,
    },
    lateFee: {
      type: Number,
      default: 0,
    },
    damageFee: {
      type: Number,
      default: 0,
    },
    totalAmount: {
      type: Number,
      required: true,
    },
  },
  payment: {
    paymentStatus: {
      type: String,
      enum: ['pending', 'paid', 'partial', 'refunded'],
      default: 'pending',
    },
    paymentMethod: String,
    transactionId: String,
    paidAmount: {
      type: Number,
      default: 0,
    },
    refundedAmount: {
      type: Number,
      default: 0,
    },
  },
  notes: String,
  internalNotes: String, // Only visible to Alamgir staff
}, {
  timestamps: true,
});

// Pre-find middleware to populate references
equipmentRequestSchema.pre(/^find/, function(next) {
  this.populate('patient', 'firstName lastName email phoneNumber profileImage')
      .populate('equipment', 'name category images rentalTerms')
      .populate('deliveryPerson', 'firstName lastName phoneNumber')
      .populate('doctorRecommendation.doctor', 'firstName lastName specialization')
      .populate('doctorApproval.approvedBy', 'firstName lastName specialization')
      .populate('alamgirApproval.approvedBy', 'firstName lastName');
  next();
});

// Method to calculate total amount
equipmentRequestSchema.methods.calculateTotalAmount = function() {
  const { rentalFee, securityDeposit, deliveryFee, setupFee, lateFee, damageFee } = this.pricing;
  this.pricing.totalAmount = rentalFee + securityDeposit + deliveryFee + setupFee + lateFee + damageFee;
  return this.pricing.totalAmount;
};

// Method to update status
equipmentRequestSchema.methods.updateStatus = function(newStatus, userId, notes) {
  this.status = newStatus;
  this.statusHistory.push({
    status: newStatus,
    timestamp: new Date(),
    updatedBy: userId,
    notes,
  });
};

// Static method to generate request number
equipmentRequestSchema.statics.generateRequestNumber = async function() {
  const count = await this.countDocuments();
  const number = (count + 1).toString().padStart(6, '0');
  return `EQR-${number}`;
};

// Static method to find pending doctor approval requests
equipmentRequestSchema.statics.findDoctorPendingRequests = function(doctorId) {
  return this.find({ 
    status: 'pending_doctor_approval',
    'doctorRecommendation.doctor': doctorId 
  }).sort({ createdAt: -1 });
};

// Static method to find pending Alamgir approval requests
equipmentRequestSchema.statics.findAlamgirPendingRequests = function() {
  return this.find({ status: 'pending_alamgir' }).sort({ createdAt: -1 });
};

// Static method to find all Alamgir-managed requests
equipmentRequestSchema.statics.findAlamgirRequests = function(filters = {}) {
  const query = {};
  
  if (filters.status) {
    query.status = filters.status;
  }
  
  return this.find(query).sort({ createdAt: -1 });
};

const EquipmentRequest = mongoose.model('EquipmentRequest', equipmentRequestSchema);

module.exports = EquipmentRequest;

