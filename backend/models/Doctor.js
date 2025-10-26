const mongoose = require('mongoose');
const User = require('./User');

const doctorSchema = new mongoose.Schema({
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
  specialization: {
    type: String,
    required: [true, 'Specialization is required'],
    trim: true
  },
  qualifications: [{
    degree: { type: String, required: true },
    institution: { type: String, required: true },
    year: { type: Number, required: true }
  }],
  licenseNumber: {
    type: String,
    required: [true, 'Medical license number is required'],
    unique: true,
    trim: true
  },
  experience: {
    type: Number, // Years of experience
    required: [true, 'Years of experience is required'],
    min: 0
  },
  onlineConsultationFee: {
    type: Number,
    required: [true, 'Online consultation fee is required'],
    min: 0
  },
  homeVisitFee: {
    type: Number,
    required: [true, 'Home visit fee is required'],
    min: 0
  },
  bio: {
    type: String,
    maxlength: 1000,
    default: ''
  },
  languages: [{
    type: String,
    trim: true
  }],
  availability: {
    monday: { available: { type: Boolean, default: false }, slots: [{ type: String }] },
    tuesday: { available: { type: Boolean, default: false }, slots: [{ type: String }] },
    wednesday: { available: { type: Boolean, default: false }, slots: [{ type: String }] },
    thursday: { available: { type: Boolean, default: false }, slots: [{ type: String }] },
    friday: { available: { type: Boolean, default: false }, slots: [{ type: String }] },
    saturday: { available: { type: Boolean, default: false }, slots: [{ type: String }] },
    sunday: { available: { type: Boolean, default: false }, slots: [{ type: String }] }
  },
  rating: {
    average: { type: Number, default: 0, min: 0, max: 5 },
    count: { type: Number, default: 0 }
  },
  isVerified: {
    type: Boolean,
    default: false
  },
  verificationDocuments: [{
    type: { type: String }, // e.g., 'license', 'degree', 'id'
    url: { type: String },
    uploadedAt: { type: Date, default: Date.now }
  }]
});

// Add virtual for full name
doctorSchema.virtual('fullName').get(function() {
  return `Dr. ${this.firstName} ${this.lastName}`;
});

// Override toPublicJSON to include doctor-specific data
doctorSchema.methods.toPublicJSON = function() {
  const userJSON = User.prototype.toPublicJSON.call(this);
  return {
    ...userJSON,
    firstName: this.firstName,
    lastName: this.lastName,
    fullName: this.fullName,
    phone: this.phone,
    specialization: this.specialization,
    qualifications: this.qualifications,
    licenseNumber: this.licenseNumber,
    experience: this.experience,
    onlineConsultationFee: this.onlineConsultationFee,
    homeVisitFee: this.homeVisitFee,
    bio: this.bio,
    languages: this.languages,
    availability: this.availability,
    rating: this.rating,
    isVerified: this.isVerified
  };
};

const Doctor = User.discriminator('doctor', doctorSchema);

module.exports = Doctor;

