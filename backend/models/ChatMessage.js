const mongoose = require('mongoose');

const chatMessageSchema = new mongoose.Schema({
  session: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'ConsultationSession',
    required: true,
    index: true,
  },
  sender: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  senderRole: {
    type: String,
    enum: ['doctor', 'patient'],
    required: true,
  },
  messageType: {
    type: String,
    enum: ['text', 'image', 'file', 'system'],
    default: 'text',
  },
  content: {
    type: String,
    required: true,
  },
  attachments: [{
    filename: String,
    url: String,
    mimeType: String,
    size: Number, // in bytes
  }],
  readBy: [{
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
    readAt: Date,
  }],
  metadata: {
    clientTimestamp: Date,
    serverTimestamp: Date,
    ipAddress: String,
    userAgent: String,
  },
  isEdited: {
    type: Boolean,
    default: false,
  },
  editedAt: Date,
  isDeleted: {
    type: Boolean,
    default: false,
  },
  deletedAt: Date,
}, {
  timestamps: true,
});

// Index for efficient querying
chatMessageSchema.index({ session: 1, createdAt: -1 });

// Pre-find middleware to populate sender
chatMessageSchema.pre(/^find/, function(next) {
  this.populate('sender', 'firstName lastName profileImage role');
  next();
});

// Method to mark message as read
chatMessageSchema.methods.markAsRead = function(userId) {
  const alreadyRead = this.readBy.some(
    (read) => read.user.toString() === userId.toString()
  );

  if (!alreadyRead) {
    this.readBy.push({
      user: userId,
      readAt: new Date(),
    });
  }
  
  return this.save();
};

// Static method to get unread count for a user in a session
chatMessageSchema.statics.getUnreadCount = async function(sessionId, userId) {
  return this.countDocuments({
    session: sessionId,
    'readBy.user': { $ne: userId },
    sender: { $ne: userId },
  });
};

// Static method to mark all messages as read for a user
chatMessageSchema.statics.markAllAsRead = async function(sessionId, userId) {
  return this.updateMany(
    {
      session: sessionId,
      sender: { $ne: userId },
      'readBy.user': { $ne: userId },
    },
    {
      $push: {
        readBy: {
          user: userId,
          readAt: new Date(),
        },
      },
    }
  );
};

const ChatMessage = mongoose.model('ChatMessage', chatMessageSchema);

module.exports = ChatMessage;

