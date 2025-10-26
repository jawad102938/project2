const mongoose = require('mongoose');

const medicationSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true
  },
  dosage: {
    type: String,
    required: true
  },
  frequency: {
    type: String,
    required: true
  },
  duration: {
    type: String,
    required: true
  },
  instructions: String
});

const prescriptionSchema = new mongoose.Schema({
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
  appointment: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Appointment'
  },
  diagnosis: {
    type: String,
    required: true
  },
  medications: [medicationSchema],
  labTests: [String],
  notes: String,
  followUpDate: Date,
  status: {
    type: String,
    enum: ['active', 'completed', 'cancelled'],
    default: 'active'
  },
  digitalSignature: String
}, {
  timestamps: true
});

// Index for faster queries
prescriptionSchema.index({ patient: 1, createdAt: -1 });
prescriptionSchema.index({ doctor: 1, createdAt: -1 });
prescriptionSchema.index({ appointment: 1 });

// Populate doctor and patient info when querying
prescriptionSchema.pre(/^find/, function(next) {
  if (this.options._skipPopulate) {
    return next();
  }
  
  this.populate({
    path: 'patient',
    select: 'firstName lastName email phone dateOfBirth gender bloodGroup'
  }).populate({
    path: 'doctor',
    select: 'firstName lastName email specialization licenseNumber'
  });
  
  next();
});

module.exports = mongoose.model('Prescription', prescriptionSchema);

