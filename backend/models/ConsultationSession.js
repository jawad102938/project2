const mongoose = require('mongoose');

const consultationSessionSchema = new mongoose.Schema({
  appointment: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Appointment',
    required: true,
  },
  doctor: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  patient: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  sessionType: {
    type: String,
    enum: ['video', 'audio', 'chat'],
    required: true,
  },
  status: {
    type: String,
    enum: ['waiting', 'active', 'ended', 'cancelled', 'error'],
    default: 'waiting',
  },
  sessionId: {
    type: String,
    required: true,
    unique: true,
    index: true,
  },
  roomId: {
    type: String, // Socket.io room ID
  },
  startTime: {
    type: Date,
  },
  endTime: {
    type: Date,
  },
  duration: {
    type: Number, // Duration in seconds
  },
  participants: [{
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    role: {
      type: String,
      enum: ['doctor', 'patient'],
    },
    joinedAt: Date,
    leftAt: Date,
    connectionQuality: {
      type: String,
      enum: ['excellent', 'good', 'fair', 'poor'],
    },
  }],
  connectionDetails: {
    iceServers: [{
      urls: [String],
      username: String,
      credential: String,
    }],
    signalingSever: String,
  },
  mediaSettings: {
    videoEnabled: {
      type: Boolean,
      default: true,
    },
    audioEnabled: {
      type: Boolean,
      default: true,
    },
    screenShareEnabled: {
      type: Boolean,
      default: false,
    },
  },
  recording: {
    enabled: {
      type: Boolean,
      default: false,
    },
    recordingUrl: String,
    recordingDuration: Number,
  },
  notes: {
    type: String,
  },
  summary: {
    type: String,
  },
  followUpRequired: {
    type: Boolean,
    default: false,
  },
  prescriptionCreated: {
    type: Boolean,
    default: false,
  },
  technicalIssues: [{
    timestamp: Date,
    issue: String,
    severity: {
      type: String,
      enum: ['low', 'medium', 'high', 'critical'],
    },
    resolved: {
      type: Boolean,
      default: false,
    },
  }],
  feedback: {
    doctorRating: Number,
    patientRating: Number,
    doctorComments: String,
    patientComments: String,
  },
}, {
  timestamps: true,
});

// Pre-find middleware to populate references
consultationSessionSchema.pre(/^find/, function(next) {
  this.populate('doctor', 'firstName lastName profileImage specialization')
      .populate('patient', 'firstName lastName profileImage')
      .populate('appointment', 'dateTime consultationType symptoms');
  next();
});

// Method to calculate duration
consultationSessionSchema.methods.calculateDuration = function() {
  if (this.startTime && this.endTime) {
    this.duration = Math.floor((this.endTime - this.startTime) / 1000); // seconds
  }
  return this.duration;
};

// Method to check if session is active
consultationSessionSchema.methods.isActive = function() {
  return this.status === 'active';
};

// Static method to find active sessions
consultationSessionSchema.statics.findActiveSessions = function() {
  return this.find({ status: 'active' });
};

const ConsultationSession = mongoose.model('ConsultationSession', consultationSessionSchema);

module.exports = ConsultationSession;

