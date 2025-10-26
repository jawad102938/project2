const mongoose = require('mongoose');
const User = require('./User');

const alamgirSchema = new mongoose.Schema({
  firstName: {
    type: String,
    required: false,
    trim: true,
    default: 'Alamgir'
  },
  lastName: {
    type: String,
    required: false,
    trim: true,
    default: 'Welfare'
  },
  phone: {
    type: String,
    required: false,
    trim: true,
    default: '+8801234567890'
  },
  companyName: {
    type: String,
    required: false,
    trim: true,
    default: 'Alamgir Welfare Foundation'
  },
  businessLicense: {
    type: String,
    required: false,
    unique: true,
    trim: true,
    default: 'ALM-WF-2024-001'
  },
  servicesOffered: [{
    type: String,
    enum: [
      'medical_equipment_rental',
      'medical_equipment_sales',
      'home_healthcare',
      'ambulance_service',
      'nursing_care',
      'physiotherapy',
      'laboratory_services'
    ]
  }],
  address: {
    street: { type: String, required: false, default: '123 Welfare Street' },
    city: { type: String, required: false, default: 'Dhaka' },
    state: { type: String, required: false, default: 'Dhaka' },
    zipCode: { type: String, required: false, default: '1000' },
    country: { type: String, required: false, default: 'Bangladesh' }
  },
  operatingHours: {
    weekdays: { open: { type: String }, close: { type: String } },
    weekends: { open: { type: String }, close: { type: String } }
  },
  serviceArea: {
    cities: [{ type: String }],
    radius: { type: Number, default: 10 } // in kilometers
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
    type: { type: String }, // e.g., 'license', 'insurance', 'registration'
    url: { type: String },
    uploadedAt: { type: Date, default: Date.now }
  }],
  equipmentInventory: [{
    name: { type: String },
    category: { type: String },
    quantity: { type: Number },
    pricePerDay: { type: Number },
    pricePerMonth: { type: Number },
    purchasePrice: { type: Number }
  }]
});

// Add virtual for full name
alamgirSchema.virtual('fullName').get(function() {
  return `${this.firstName} ${this.lastName}`;
});

// Override toPublicJSON to include alamgir-specific data
alamgirSchema.methods.toPublicJSON = function() {
  const userJSON = User.prototype.toPublicJSON.call(this);
  return {
    ...userJSON,
    firstName: this.firstName,
    lastName: this.lastName,
    fullName: this.fullName,
    phone: this.phone,
    companyName: this.companyName,
    businessLicense: this.businessLicense,
    servicesOffered: this.servicesOffered,
    address: this.address,
    operatingHours: this.operatingHours,
    serviceArea: this.serviceArea,
    rating: this.rating,
    isVerified: this.isVerified,
    equipmentInventory: this.equipmentInventory
  };
};

const Alamgir = User.discriminator('alamgir', alamgirSchema);

module.exports = Alamgir;

