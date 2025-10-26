const mongoose = require('mongoose');

const appointmentSchema = new mongoose.Schema({
  patient: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'Patient is required']
  },
  doctor: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'Doctor is required']
  },
  appointmentType: {
    type: String,
    enum: ['online', 'home_visit'],
    required: [true, 'Appointment type is required']
  },
  appointmentDate: {
    type: Date,
    required: [true, 'Appointment date is required']
  },
  timeSlot: {
    startTime: { type: String, required: true }, // Format: "09:00"
    endTime: { type: String, required: true }     // Format: "09:30"
  },
  status: {
    type: String,
    enum: ['pending', 'confirmed', 'in_progress', 'completed', 'cancelled', 'no_show'],
    default: 'pending'
  },
  fee: {
    type: Number,
    required: [true, 'Fee is required'],
    min: 0
  },
  paymentStatus: {
    type: String,
    enum: ['unpaid', 'paid', 'refunded'],
    default: 'unpaid'
  },
  reason: {
    type: String,
    required: [true, 'Reason for appointment is required'],
    maxlength: 500
  },
  symptoms: [{
    type: String,
    trim: true
  }],
  notes: {
    type: String,
    maxlength: 1000,
    default: ''
  },
  prescription: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Prescription',
    default: null
  },
  cancelledBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    default: null
  },
  cancellationReason: {
    type: String,
    maxlength: 500,
    default: null
  },
  cancelledAt: {
    type: Date,
    default: null
  },
  completedAt: {
    type: Date,
    default: null
  },
  startedAt: {
    type: Date,
    default: null
  },
  doctorNotes: {
    type: String,
    maxlength: 1000,
    default: ''
  },
  rating: {
    score: { type: Number, min: 1, max: 5, default: null },
    review: { type: String, maxlength: 500, default: null },
    ratedAt: { type: Date, default: null }
  }
}, {
  timestamps: true
});

// Indexes for better query performance
appointmentSchema.index({ patient: 1, appointmentDate: -1 });
appointmentSchema.index({ doctor: 1, appointmentDate: -1 });
appointmentSchema.index({ status: 1, appointmentDate: 1 });

// Virtual for formatted date
appointmentSchema.virtual('formattedDate').get(function() {
  return this.appointmentDate.toLocaleDateString();
});

// Virtual for full time slot
appointmentSchema.virtual('fullTimeSlot').get(function() {
  return `${this.timeSlot.startTime} - ${this.timeSlot.endTime}`;
});

// Method to check if appointment can be cancelled
appointmentSchema.methods.canBeCancelled = function() {
  const now = new Date();
  const appointmentTime = new Date(this.appointmentDate);
  const hoursDiff = (appointmentTime - now) / (1000 * 60 * 60);
  
  // Can cancel if more than 2 hours before appointment and status is pending or confirmed
  return hoursDiff > 2 && ['pending', 'confirmed'].includes(this.status);
};

// Method to check if appointment can be rated
appointmentSchema.methods.canBeRated = function() {
  return this.status === 'completed' && !this.rating.score;
};

// Static method to get upcoming appointments
appointmentSchema.statics.getUpcoming = function(userId, userRole) {
  const query = {
    appointmentDate: { $gte: new Date() },
    status: { $in: ['pending', 'confirmed'] }
  };
  
  if (userRole === 'patient') {
    query.patient = userId;
  } else if (userRole === 'doctor') {
    query.doctor = userId;
  }
  
  return this.find(query)
    .populate('patient', 'firstName lastName email phone profileImage')
    .populate('doctor', 'firstName lastName specialization profileImage onlineConsultationFee homeVisitFee')
    .sort({ appointmentDate: 1 })
    .limit(10);
};

// Static method to check for conflicting appointments
appointmentSchema.statics.hasConflict = async function(doctorId, appointmentDate, timeSlot) {
  const startTime = new Date(appointmentDate);
  const [hours, minutes] = timeSlot.startTime.split(':');
  startTime.setHours(parseInt(hours), parseInt(minutes), 0, 0);
  
  const endTime = new Date(appointmentDate);
  const [endHours, endMinutes] = timeSlot.endTime.split(':');
  endTime.setHours(parseInt(endHours), parseInt(endMinutes), 0, 0);
  
  const conflict = await this.findOne({
    doctor: doctorId,
    appointmentDate: {
      $gte: new Date(appointmentDate).setHours(0, 0, 0, 0),
      $lt: new Date(appointmentDate).setHours(23, 59, 59, 999)
    },
    status: { $in: ['pending', 'confirmed', 'in_progress'] },
    $or: [
      {
        'timeSlot.startTime': { $lt: timeSlot.endTime },
        'timeSlot.endTime': { $gt: timeSlot.startTime }
      }
    ]
  });
  
  return !!conflict;
};

const Appointment = mongoose.model('Appointment', appointmentSchema);

module.exports = Appointment;

