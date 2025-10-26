const ConsultationSession = require('../models/ConsultationSession');
const ChatMessage = require('../models/ChatMessage');
const SessionAudit = require('../models/SessionAudit');
const Appointment = require('../models/Appointment');
const { v4: uuidv4 } = require('uuid');
const AppError = require('../utils/appError');
const successResponse = require('../utils/responseHandler');

// @desc    Start a new consultation session
// @route   POST /api/consultations/start
// @access  Private (Doctor/Patient)
exports.startConsultation = async (req, res, next) => {
  try {
    const { appointmentId } = req.body;

    // Verify appointment exists
    const appointment = await Appointment.findById(appointmentId);
    if (!appointment) {
      return next(new AppError('Appointment not found', 404));
    }

    // Verify user is part of the appointment
    const isDoctor = appointment.doctor.toString() === req.user.id;
    const isPatient = appointment.patient.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized to start this consultation', 403));
    }

    // Check if session already exists
    let session = await ConsultationSession.findOne({ appointment: appointmentId });

    if (session && session.status === 'active') {
      return res.status(200).json(
        successResponse('Consultation session already active', { session })
      );
    }

    // Create new session if it doesn't exist
    if (!session) {
      const sessionId = uuidv4();
      const roomId = `room_${sessionId}`;

      session = await ConsultationSession.create({
        appointment: appointmentId,
        doctor: appointment.doctor,
        patient: appointment.patient,
        sessionType: appointment.consultationType === 'home_visit' ? 'chat' : 'video',
        sessionId,
        roomId,
        connectionDetails: {
          iceServers: [
            {
              urls: ['stun:stun.l.google.com:19302', 'stun:stun1.l.google.com:19302'],
            },
          ],
        },
      });

      // Create audit log
      await SessionAudit.create({
        session: session._id,
        eventType: 'session_created',
        user: req.user.id,
        details: {
          appointmentId,
          createdBy: req.user.role,
        },
      });
    }

    // Update session to active and set start time
    session.status = 'active';
    session.startTime = new Date();
    
    // Add user to participants
    const existingParticipant = session.participants.find(
      p => p.userId.toString() === req.user.id
    );

    if (!existingParticipant) {
      session.participants.push({
        userId: req.user.id,
        role: req.user.role,
        joinedAt: new Date(),
      });
    }

    await session.save();

    // Update appointment status
    appointment.status = 'in_progress';
    await appointment.save();

    // Create audit log for session start
    await SessionAudit.create({
      session: session._id,
      eventType: 'session_started',
      user: req.user.id,
      details: {
        startedBy: req.user.role,
      },
    });

    res.status(200).json(
      successResponse('Consultation session started', { session })
    );
  } catch (error) {
    console.error('Error starting consultation:', error);
    next(error);
  }
};

// @desc    Join an existing consultation session
// @route   POST /api/consultations/:sessionId/join
// @access  Private (Doctor/Patient)
exports.joinConsultation = async (req, res, next) => {
  try {
    const { sessionId } = req.params;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized to join this consultation', 403));
    }

    // Add user to participants if not already there
    const existingParticipant = session.participants.find(
      p => p.userId.toString() === req.user.id
    );

    if (!existingParticipant) {
      session.participants.push({
        userId: req.user.id,
        role: req.user.role,
        joinedAt: new Date(),
      });
      await session.save();
    }

    // Create audit log
    await SessionAudit.create({
      session: session._id,
      eventType: 'user_joined',
      user: req.user.id,
      details: {
        role: req.user.role,
      },
    });

    res.status(200).json(
      successResponse('Joined consultation session', { session })
    );
  } catch (error) {
    console.error('Error joining consultation:', error);
    next(error);
  }
};

// @desc    End consultation session
// @route   POST /api/consultations/:sessionId/end
// @access  Private (Doctor)
exports.endConsultation = async (req, res, next) => {
  try {
    const { sessionId } = req.params;
    const { notes, summary, followUpRequired } = req.body;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Only doctor can end the session
    if (session.doctor._id.toString() !== req.user.id) {
      return next(new AppError('Only the doctor can end the consultation', 403));
    }

    // Update session
    session.status = 'ended';
    session.endTime = new Date();
    session.notes = notes;
    session.summary = summary;
    session.followUpRequired = followUpRequired || false;
    
    // Calculate duration
    session.calculateDuration();

    // Update participant left time
    session.participants.forEach(p => {
      if (!p.leftAt) {
        p.leftAt = new Date();
      }
    });

    await session.save();

    // Update appointment status
    const appointment = await Appointment.findById(session.appointment);
    if (appointment) {
      appointment.status = 'completed';
      appointment.completedAt = new Date();
      await appointment.save();
    }

    // Create audit log
    await SessionAudit.create({
      session: session._id,
      eventType: 'session_ended',
      user: req.user.id,
      details: {
        duration: session.duration,
        endedBy: req.user.role,
      },
    });

    res.status(200).json(
      successResponse('Consultation session ended', { session })
    );
  } catch (error) {
    console.error('Error ending consultation:', error);
    next(error);
  }
};

// @desc    Send message in consultation
// @route   POST /api/consultations/:sessionId/messages
// @access  Private (Doctor/Patient)
exports.sendMessage = async (req, res, next) => {
  try {
    const { sessionId } = req.params;
    const { content, messageType, attachments } = req.body;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized to send messages in this consultation', 403));
    }

    // Create message
    const message = await ChatMessage.create({
      session: session._id,
      sender: req.user.id,
      senderRole: req.user.role,
      messageType: messageType || 'text',
      content,
      attachments: attachments || [],
      metadata: {
        clientTimestamp: req.body.clientTimestamp || new Date(),
        serverTimestamp: new Date(),
        ipAddress: req.ip,
        userAgent: req.headers['user-agent'],
      },
    });

    // Create audit log
    await SessionAudit.create({
      session: session._id,
      eventType: 'message_sent',
      user: req.user.id,
      details: {
        messageType: messageType || 'text',
        hasAttachments: (attachments && attachments.length > 0),
      },
    });

    res.status(201).json(
      successResponse('Message sent', { message })
    );
  } catch (error) {
    console.error('Error sending message:', error);
    next(error);
  }
};

// @desc    Get session messages
// @route   GET /api/consultations/:sessionId/messages
// @access  Private (Doctor/Patient)
exports.getSessionMessages = async (req, res, next) => {
  try {
    const { sessionId } = req.params;
    const { limit = 50, before } = req.query;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized to view messages in this consultation', 403));
    }

    // Build query
    const query = { session: session._id };
    if (before) {
      query.createdAt = { $lt: new Date(before) };
    }

    const messages = await ChatMessage.find(query)
      .sort({ createdAt: -1 })
      .limit(parseInt(limit));

    // Mark messages as read
    await ChatMessage.markAllAsRead(session._id, req.user.id);

    res.status(200).json(
      successResponse('Messages retrieved', {
        messages: messages.reverse(), // Return in chronological order
        count: messages.length,
      })
    );
  } catch (error) {
    console.error('Error getting messages:', error);
    next(error);
  }
};

// @desc    Get session details
// @route   GET /api/consultations/:sessionId
// @access  Private (Doctor/Patient)
exports.getSessionDetails = async (req, res, next) => {
  try {
    const { sessionId } = req.params;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized to view this consultation', 403));
    }

    // Get session statistics
    const stats = await SessionAudit.getSessionStats(session._id);

    res.status(200).json(
      successResponse('Session details retrieved', {
        session,
        stats,
      })
    );
  } catch (error) {
    console.error('Error getting session details:', error);
    next(error);
  }
};

// @desc    Update media settings
// @route   PUT /api/consultations/:sessionId/media
// @access  Private (Doctor/Patient)
exports.updateMediaSettings = async (req, res, next) => {
  try {
    const { sessionId } = req.params;
    const { videoEnabled, audioEnabled, screenShareEnabled } = req.body;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized to update media settings', 403));
    }

    // Update media settings
    if (typeof videoEnabled !== 'undefined') {
      session.mediaSettings.videoEnabled = videoEnabled;
      await SessionAudit.create({
        session: session._id,
        eventType: videoEnabled ? 'video_enabled' : 'video_disabled',
        user: req.user.id,
      });
    }

    if (typeof audioEnabled !== 'undefined') {
      session.mediaSettings.audioEnabled = audioEnabled;
      await SessionAudit.create({
        session: session._id,
        eventType: audioEnabled ? 'audio_enabled' : 'audio_disabled',
        user: req.user.id,
      });
    }

    if (typeof screenShareEnabled !== 'undefined') {
      session.mediaSettings.screenShareEnabled = screenShareEnabled;
      await SessionAudit.create({
        session: session._id,
        eventType: screenShareEnabled ? 'screen_share_started' : 'screen_share_stopped',
        user: req.user.id,
      });
    }

    await session.save();

    res.status(200).json(
      successResponse('Media settings updated', { session })
    );
  } catch (error) {
    console.error('Error updating media settings:', error);
    next(error);
  }
};

