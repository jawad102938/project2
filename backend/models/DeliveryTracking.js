const mongoose = require('mongoose');

const deliveryTrackingSchema = new mongoose.Schema({
  equipmentRequest: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'EquipmentRequest',
    required: true,
    unique: true,
  },
  deliveryPerson: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  vehicle: {
    type: String,
    vehicleNumber: String,
  },
  route: {
    origin: {
      address: String,
      coordinates: {
        latitude: Number,
        longitude: Number,
      },
    },
    destination: {
      address: String,
      coordinates: {
        latitude: Number,
        longitude: Number,
      },
    },
    distance: Number, // in kilometers
    estimatedDuration: Number, // in minutes
  },
  status: {
    type: String,
    enum: [
      'assigned',
      'preparing',
      'picked_up',
      'in_transit',
      'nearby',
      'delivered',
      'failed',
      'cancelled',
    ],
    default: 'assigned',
  },
  timeline: [{
    status: String,
    timestamp: {
      type: Date,
      default: Date.now,
    },
    location: {
      latitude: Number,
      longitude: Number,
      address: String,
    },
    notes: String,
  }],
  currentLocation: {
    latitude: Number,
    longitude: Number,
    lastUpdated: Date,
  },
  scheduledPickupTime: Date,
  actualPickupTime: Date,
  scheduledDeliveryTime: Date,
  estimatedArrivalTime: Date,
  actualDeliveryTime: Date,
  deliveryAttempts: [{
    attemptNumber: Number,
    timestamp: Date,
    status: {
      type: String,
      enum: ['successful', 'failed', 'rescheduled'],
    },
    reason: String,
    notes: String,
  }],
  proofOfDelivery: {
    recipientName: String,
    recipientSignature: String,
    photos: [String],
    timestamp: Date,
    notes: String,
  },
  specialInstructions: String,
  contactAttempts: [{
    timestamp: Date,
    method: {
      type: String,
      enum: ['phone', 'sms', 'app'],
    },
    successful: Boolean,
    notes: String,
  }],
  delay: {
    isDelayed: {
      type: Boolean,
      default: false,
    },
    reason: String,
    estimatedDelay: Number, // in minutes
  },
  rating: {
    score: {
      type: Number,
      min: 1,
      max: 5,
    },
    feedback: String,
    timestamp: Date,
  },
}, {
  timestamps: true,
});

// Pre-find middleware to populate references
deliveryTrackingSchema.pre(/^find/, function(next) {
  this.populate('equipmentRequest', 'requestNumber patient deliveryAddress')
      .populate('deliveryPerson', 'firstName lastName phoneNumber profileImage');
  next();
});

// Method to update location
deliveryTrackingSchema.methods.updateLocation = function(latitude, longitude, address) {
  this.currentLocation = {
    latitude,
    longitude,
    lastUpdated: new Date(),
  };
  
  this.timeline.push({
    status: this.status,
    timestamp: new Date(),
    location: { latitude, longitude, address },
    notes: 'Location updated',
  });
};

// Method to update status
deliveryTrackingSchema.methods.updateDeliveryStatus = function(newStatus, notes, location) {
  this.status = newStatus;
  
  const timelineEntry = {
    status: newStatus,
    timestamp: new Date(),
    notes,
  };
  
  if (location) {
    timelineEntry.location = location;
  }
  
  this.timeline.push(timelineEntry);
};

// Method to calculate delay
deliveryTrackingSchema.methods.checkForDelay = function() {
  if (this.estimatedArrivalTime && this.status !== 'delivered') {
    const now = new Date();
    const estimatedTime = new Date(this.estimatedArrivalTime);
    
    if (now > estimatedTime) {
      const delayMinutes = Math.floor((now - estimatedTime) / 1000 / 60);
      this.delay.isDelayed = true;
      this.delay.estimatedDelay = delayMinutes;
      return true;
    }
  }
  return false;
};

const DeliveryTracking = mongoose.model('DeliveryTracking', deliveryTrackingSchema);

module.exports = DeliveryTracking;
