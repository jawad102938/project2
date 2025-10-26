const ConsultationSession = require('../models/ConsultationSession');
const SessionAudit = require('../models/SessionAudit');
const AppError = require('../utils/appError');
const successResponse = require('../utils/responseHandler');

// @desc    Handle WebRTC offer
// @route   POST /api/webrtc/offer
// @access  Private
exports.handleOffer = async (req, res, next) => {
  try {
    const { sessionId, offer, connectionQuality } = req.body;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized for this session', 403));
    }

    // Store offer (in production, you'd typically use Redis or Socket.io)
    // For now, we'll just log it and return success
    
    // Create audit log
    await SessionAudit.create({
      session: session._id,
      eventType: 'connection_established',
      user: req.user.id,
      details: {
        action: 'offer_sent',
        offerType: offer?.type,
      },
      connectionQuality: connectionQuality || null,
    });

    res.status(200).json(
      successResponse('WebRTC offer received', {
        sessionId,
        timestamp: new Date(),
      })
    );
  } catch (error) {
    console.error('Error handling WebRTC offer:', error);
    next(error);
  }
};

// @desc    Handle WebRTC answer
// @route   POST /api/webrtc/answer
// @access  Private
exports.handleAnswer = async (req, res, next) => {
  try {
    const { sessionId, answer, connectionQuality } = req.body;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized for this session', 403));
    }

    // Store answer (in production, you'd typically use Redis or Socket.io)
    
    // Create audit log
    await SessionAudit.create({
      session: session._id,
      eventType: 'connection_established',
      user: req.user.id,
      details: {
        action: 'answer_sent',
        answerType: answer?.type,
      },
      connectionQuality: connectionQuality || null,
    });

    res.status(200).json(
      successResponse('WebRTC answer received', {
        sessionId,
        timestamp: new Date(),
      })
    );
  } catch (error) {
    console.error('Error handling WebRTC answer:', error);
    next(error);
  }
};

// @desc    Handle ICE candidate
// @route   POST /api/webrtc/ice-candidate
// @access  Private
exports.handleIceCandidate = async (req, res, next) => {
  try {
    const { sessionId, candidate } = req.body;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized for this session', 403));
    }

    // Store ICE candidate (in production, you'd typically use Redis or Socket.io)
    // The candidate would be forwarded to the other peer via Socket.io
    
    res.status(200).json(
      successResponse('ICE candidate received', {
        sessionId,
        timestamp: new Date(),
      })
    );
  } catch (error) {
    console.error('Error handling ICE candidate:', error);
    next(error);
  }
};

// @desc    Report connection quality
// @route   POST /api/webrtc/connection-quality
// @access  Private
exports.reportConnectionQuality = async (req, res, next) => {
  try {
    const { sessionId, quality } = req.body;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized for this session', 403));
    }

    // Update participant connection quality
    const participant = session.participants.find(
      p => p.userId.toString() === req.user.id
    );

    if (participant) {
      participant.connectionQuality = quality.level; // 'excellent', 'good', 'fair', 'poor'
    }

    await session.save();

    // Create audit log if connection quality is poor
    if (quality.level === 'poor' || quality.level === 'fair') {
      await SessionAudit.create({
        session: session._id,
        eventType: 'technical_issue',
        user: req.user.id,
        severity: quality.level === 'poor' ? 'warning' : 'info',
        details: {
          issue: 'Poor connection quality',
          quality: quality.level,
        },
        connectionQuality: {
          bandwidth: quality.bandwidth,
          latency: quality.latency,
          packetLoss: quality.packetLoss,
          jitter: quality.jitter,
        },
      });
    }

    res.status(200).json(
      successResponse('Connection quality reported', {
        sessionId,
        quality: quality.level,
      })
    );
  } catch (error) {
    console.error('Error reporting connection quality:', error);
    next(error);
  }
};

// @desc    Report technical issue
// @route   POST /api/webrtc/technical-issue
// @access  Private
exports.reportTechnicalIssue = async (req, res, next) => {
  try {
    const { sessionId, issue, severity } = req.body;

    const session = await ConsultationSession.findOne({ sessionId });

    if (!session) {
      return next(new AppError('Consultation session not found', 404));
    }

    // Verify user is part of the session
    const isDoctor = session.doctor._id.toString() === req.user.id;
    const isPatient = session.patient._id.toString() === req.user.id;

    if (!isDoctor && !isPatient) {
      return next(new AppError('Not authorized for this session', 403));
    }

    // Add technical issue to session
    session.technicalIssues.push({
      timestamp: new Date(),
      issue,
      severity: severity || 'medium',
      resolved: false,
    });

    await session.save();

    // Create audit log
    await SessionAudit.create({
      session: session._id,
      eventType: 'technical_issue',
      user: req.user.id,
      severity: severity || 'warning',
      details: {
        issue,
        reportedBy: req.user.role,
      },
    });

    res.status(200).json(
      successResponse('Technical issue reported', {
        sessionId,
        issue,
      })
    );
  } catch (error) {
    console.error('Error reporting technical issue:', error);
    next(error);
  }
};

