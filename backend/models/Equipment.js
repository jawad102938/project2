const mongoose = require('mongoose');

const equipmentSchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Equipment name is required'],
    trim: true,
  },
  category: {
    type: String,
    enum: ['Mobility', 'Respiratory', 'Monitoring', 'Daily_Living', 'Daily Living', 'Other'],
    required: [true, 'Equipment category is required'],
  },
  subcategory: {
    type: String,
    trim: true,
  },
  description: {
    type: String,
    required: [true, 'Description is required'],
  },
  specifications: {
    type: mongoose.Schema.Types.Mixed,
  },
  images: [{
    url: String,
    caption: String,
  }],
  rentalTerms: {
    dailyRate: {
      type: Number,
      required: true,
      min: 0,
    },
    weeklyRate: {
      type: Number,
      min: 0,
    },
    monthlyRate: {
      type: Number,
      min: 0,
    },
    securityDeposit: {
      type: Number,
      required: true,
      min: 0,
    },
    minRentalDays: {
      type: Number,
      default: 1,
    },
    maxRentalDays: {
      type: Number,
      default: 365,
    },
  },
  inventory: {
    totalUnits: {
      type: Number,
      required: true,
      default: 0,
    },
    availableUnits: {
      type: Number,
      required: true,
      default: 0,
    },
    inUseUnits: {
      type: Number,
      default: 0,
    },
    maintenanceUnits: {
      type: Number,
      default: 0,
    },
  },
  condition: {
    type: String,
    enum: ['Excellent', 'Good', 'Fair', 'Needs Maintenance'],
    default: 'Good',
  },
  requiresDoctorRecommendation: {
    type: Boolean,
    default: false,
  },
  deliveryInformation: {
    requiresSetup: {
      type: Boolean,
      default: false,
    },
    setupTime: {
      type: Number, // in minutes
      default: 0,
    },
    requiresTraining: {
      type: Boolean,
      default: false,
    },
    weight: Number, // in kg
    dimensions: {
      length: Number,
      width: Number,
      height: Number,
    },
  },
  isActive: {
    type: Boolean,
    default: true,
  },
  lowStockAlert: {
    type: Number,
    default: 2,
  },
  totalRentals: {
    type: Number,
    default: 0,
  },
  rating: {
    average: {
      type: Number,
      default: 0,
      min: 0,
      max: 5,
    },
    count: {
      type: Number,
      default: 0,
    },
  },
}, {
  timestamps: true,
});

// Indexes
equipmentSchema.index({ category: 1, isActive: 1 });
equipmentSchema.index({ name: 'text', description: 'text' });

// Virtual for low stock status
equipmentSchema.virtual('isLowStock').get(function() {
  return this.inventory.availableUnits <= this.lowStockAlert;
});

// Method to check availability
equipmentSchema.methods.isAvailable = function() {
  return this.isActive && this.inventory.availableUnits > 0;
};

// Static method to find available equipment
equipmentSchema.statics.findAvailable = function(category) {
  const query = {
    isActive: true,
    'inventory.availableUnits': { $gt: 0 },
  };
  
  if (category) {
    query.category = category;
  }
  
  return this.find(query).sort({ name: 1 });
};

const Equipment = mongoose.model('Equipment', equipmentSchema);

module.exports = Equipment;

