const express = require('express');
const router = express.Router();
const { protect } = require('../middleware/auth');
const consultationController = require('../controllers/consultationController');
const webrtcController = require('../controllers/webrtcController');

// Consultation session routes
router.post('/start', protect, consultationController.startConsultation);
router.post('/:sessionId/join', protect, consultationController.joinConsultation);
router.post('/:sessionId/end', protect, consultationController.endConsultation);
router.get('/:sessionId', protect, consultationController.getSessionDetails);
router.put('/:sessionId/media', protect, consultationController.updateMediaSettings);

// Chat message routes
router.post('/:sessionId/messages', protect, consultationController.sendMessage);
router.get('/:sessionId/messages', protect, consultationController.getSessionMessages);

// WebRTC signaling routes
router.post('/webrtc/offer', protect, webrtcController.handleOffer);
router.post('/webrtc/answer', protect, webrtcController.handleAnswer);
router.post('/webrtc/ice-candidate', protect, webrtcController.handleIceCandidate);
router.post('/webrtc/connection-quality', protect, webrtcController.reportConnectionQuality);
router.post('/webrtc/technical-issue', protect, webrtcController.reportTechnicalIssue);

module.exports = router;

