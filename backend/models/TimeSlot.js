const mongoose = require('mongoose');

const timeSlotSchema = new mongoose.Schema({
  doctor: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'Doctor is required']
  },
  date: {
    type: Date,
    required: [true, 'Date is required']
  },
  dayOfWeek: {
    type: String,
    enum: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'],
    required: true
  },
  slots: [{
    startTime: { type: String, required: true }, // Format: "09:00"
    endTime: { type: String, required: true },   // Format: "09:30"
    isBooked: { type: Boolean, default: false },
    appointmentId: { 
      type: mongoose.Schema.Types.ObjectId, 
      ref: 'Appointment',
      default: null
    }
  }],
  isAvailable: {
    type: Boolean,
    default: true
  }
}, {
  timestamps: true
});

// Indexes
timeSlotSchema.index({ doctor: 1, date: 1 }, { unique: true });
timeSlotSchema.index({ date: 1, isAvailable: 1 });

// Static method to generate time slots for a doctor
timeSlotSchema.statics.generateSlotsForDay = function(doctorId, date, availability) {
  const dayOfWeek = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'][date.getDay()];
  const dayAvailability = availability[dayOfWeek];
  
  if (!dayAvailability || !dayAvailability.available) {
    return null;
  }
  
  // Generate 30-minute slots from provided slots or default hours
  const slots = [];
  const defaultSlots = dayAvailability.slots || ['09:00-17:00'];
  
  defaultSlots.forEach(slotRange => {
    const [startStr, endStr] = slotRange.split('-');
    const [startHour, startMin] = startStr.split(':').map(Number);
    const [endHour, endMin] = endStr.split(':').map(Number);
    
    let currentHour = startHour;
    let currentMin = startMin;
    
    while (currentHour < endHour || (currentHour === endHour && currentMin < endMin)) {
      const startTime = `${String(currentHour).padStart(2, '0')}:${String(currentMin).padStart(2, '0')}`;
      
      // Add 30 minutes
      currentMin += 30;
      if (currentMin >= 60) {
        currentMin -= 60;
        currentHour += 1;
      }
      
      const endTime = `${String(currentHour).padStart(2, '0')}:${String(currentMin).padStart(2, '0')}`;
      
      slots.push({
        startTime,
        endTime,
        isBooked: false
      });
    }
  });
  
  return {
    doctor: doctorId,
    date: new Date(date.setHours(0, 0, 0, 0)),
    dayOfWeek,
    slots,
    isAvailable: true
  };
};

// Method to book a slot
timeSlotSchema.methods.bookSlot = function(startTime, endTime, appointmentId) {
  const slot = this.slots.find(s => s.startTime === startTime && s.endTime === endTime);
  if (slot && !slot.isBooked) {
    slot.isBooked = true;
    slot.appointmentId = appointmentId;
    return true;
  }
  return false;
};

// Method to release a slot
timeSlotSchema.methods.releaseSlot = function(startTime, endTime) {
  const slot = this.slots.find(s => s.startTime === startTime && s.endTime === endTime);
  if (slot) {
    slot.isBooked = false;
    slot.appointmentId = null;
    return true;
  }
  return false;
};

// Method to get available slots
timeSlotSchema.methods.getAvailableSlots = function() {
  return this.slots.filter(slot => !slot.isBooked);
};

const TimeSlot = mongoose.model('TimeSlot', timeSlotSchema);

module.exports = TimeSlot;

