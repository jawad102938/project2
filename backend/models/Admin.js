const mongoose = require('mongoose');
const User = require('./User');

const adminSchema = new mongoose.Schema({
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
  department: {
    type: String,
    enum: ['system', 'support', 'operations', 'management'],
    default: 'support'
  },
  permissions: [{
    type: String,
    enum: [
      'manage_users',
      'manage_doctors',
      'manage_patients',
      'manage_appointments',
      'manage_equipment',
      'manage_payments',
      'view_reports',
      'system_settings'
    ]
  }],
  isSuperAdmin: {
    type: Boolean,
    default: false
  }
});

// Add virtual for full name
adminSchema.virtual('fullName').get(function() {
  return `${this.firstName} ${this.lastName}`;
});

// Override toPublicJSON to include admin-specific data
adminSchema.methods.toPublicJSON = function() {
  const userJSON = User.prototype.toPublicJSON.call(this);
  return {
    ...userJSON,
    firstName: this.firstName,
    lastName: this.lastName,
    fullName: this.fullName,
    phone: this.phone,
    department: this.department,
    permissions: this.permissions,
    isSuperAdmin: this.isSuperAdmin
  };
};

const Admin = User.discriminator('admin', adminSchema);

module.exports = Admin;

