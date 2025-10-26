const mongoose = require('mongoose');
const User = require('./User');

const patientSchema = new mongoose.Schema({
  firstName: {
    type: String,
    required: [true, 'First name is required'],
    trim: true
  },
  lastName: {
    type: String,
    required: [true, 'Last name is required'],
    trim: true
  },
  phone: {
    type: String,
    required: [true, 'Phone number is required'],
    trim: true
  },
  dateOfBirth: {
    type: Date,
    required: [true, 'Date of birth is required']
  },
  gender: {
    type: String,
    enum: ['male', 'female', 'other'],
    required: [true, 'Gender is required']
  },
  bloodGroup: {
    type: String,
    enum: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
    default: null
  },
  address: {
    street: { type: String, default: '' },
    city: { type: String, default: '' },
    state: { type: String, default: '' },
    zipCode: { type: String, default: '' },
    country: { type: String, default: '' }
  },
  emergencyContact: {
    name: { type: String, default: '' },
    relationship: { type: String, default: '' },
    phone: { type: String, default: '' }
  },
  medicalHistory: {
    conditions: [{ type: String }],
    surgeries: [{ type: String }],
    medications: [{ type: String }],
    allergies: [{ type: String }]
  }
});

// Add virtual for full name
patientSchema.virtual('fullName').get(function() {
  return `${this.firstName} ${this.lastName}`;
});

// Override toPublicJSON to include patient-specific data
patientSchema.methods.toPublicJSON = function() {
  const userJSON = User.prototype.toPublicJSON.call(this);
  return {
    ...userJSON,
    firstName: this.firstName,
    lastName: this.lastName,
    fullName: this.fullName,
    phone: this.phone,
    dateOfBirth: this.dateOfBirth,
    gender: this.gender,
    bloodGroup: this.bloodGroup,
    address: this.address,
    emergencyContact: this.emergencyContact,
    medicalHistory: this.medicalHistory
  };
};

const Patient = User.discriminator('patient', patientSchema);

module.exports = Patient;

