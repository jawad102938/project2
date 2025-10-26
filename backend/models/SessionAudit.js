const mongoose = require('mongoose');

const sessionAuditSchema = new mongoose.Schema({
  session: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'ConsultationSession',
    required: true,
    index: true,
  },
  eventType: {
    type: String,
    enum: [
      'session_created',
      'session_started',
      'session_ended',
      'user_joined',
      'user_left',
      'connection_established',
      'connection_lost',
      'connection_restored',
      'video_enabled',
      'video_disabled',
      'audio_enabled',
      'audio_disabled',
      'screen_share_started',
      'screen_share_stopped',
      'recording_started',
      'recording_stopped',
      'message_sent',
      'file_shared',
      'technical_issue',
      'error_occurred',
    ],
    required: true,
  },
  user: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
  },
  details: {
    type: mongoose.Schema.Types.Mixed,
  },
  timestamp: {
    type: Date,
    default: Date.now,
    index: true,
  },
  severity: {
    type: String,
    enum: ['info', 'warning', 'error', 'critical'],
    default: 'info',
  },
  ipAddress: String,
  userAgent: String,
  connectionQuality: {
    bandwidth: Number, // in kbps
    latency: Number, // in ms
    packetLoss: Number, // percentage
    jitter: Number, // in ms
  },
  deviceInfo: {
    os: String,
    browser: String,
    browserVersion: String,
    isMobile: Boolean,
  },
}, {
  timestamps: true,
});

// Index for efficient querying
sessionAuditSchema.index({ session: 1, timestamp: -1 });
sessionAuditSchema.index({ eventType: 1, timestamp: -1 });

// Pre-find middleware to populate user
sessionAuditSchema.pre(/^find/, function(next) {
  this.populate('user', 'firstName lastName role');
  next();
});

// Static method to get session timeline
sessionAuditSchema.statics.getSessionTimeline = function(sessionId) {
  return this.find({ session: sessionId }).sort({ timestamp: 1 });
};

// Static method to get session statistics
sessionAuditSchema.statics.getSessionStats = async function(sessionId) {
  const events = await this.find({ session: sessionId });
  
  const stats = {
    totalEvents: events.length,
    connectionIssues: events.filter(e => 
      ['connection_lost', 'technical_issue', 'error_occurred'].includes(e.eventType)
    ).length,
    averageConnectionQuality: null,
    messageCount: events.filter(e => e.eventType === 'message_sent').length,
    videoToggleCount: events.filter(e => 
      ['video_enabled', 'video_disabled'].includes(e.eventType)
    ).length,
  };

  // Calculate average connection quality
  const qualityEvents = events.filter(e => e.connectionQuality);
  if (qualityEvents.length > 0) {
    const avgLatency = qualityEvents.reduce((sum, e) => sum + (e.connectionQuality.latency || 0), 0) / qualityEvents.length;
    const avgPacketLoss = qualityEvents.reduce((sum, e) => sum + (e.connectionQuality.packetLoss || 0), 0) / qualityEvents.length;
    
    stats.averageConnectionQuality = {
      latency: Math.round(avgLatency),
      packetLoss: avgPacketLoss.toFixed(2),
    };
  }

  return stats;
};

const SessionAudit = mongoose.model('SessionAudit', sessionAuditSchema);

module.exports = SessionAudit;

