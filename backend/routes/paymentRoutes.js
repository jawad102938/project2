const express = require('express');
const router = express.Router();
const paymentController = require('../controllers/paymentController');
const { protect, authorize } = require('../middleware/auth');

// Patient routes
router.post(
  '/initiate',
  protect,
  authorize('patient'),
  paymentController.initiatePayment
);

router.post(
  '/upload-proof',
  protect,
  authorize('patient'),
  paymentController.uploadPaymentProof
);

router.get(
  '/patient/history',
  protect,
  authorize('patient'),
  paymentController.getPatientPaymentHistory
);

// Shared routes (patient, doctor, admin)
router.get(
  '/status/:appointmentId',
  protect,
  paymentController.getPaymentStatus
);

// Admin routes
router.get(
  '/admin/pending',
  protect,
  authorize('admin'),
  paymentController.getPendingPayments
);

router.put(
  '/admin/:paymentId/verify',
  protect,
  authorize('admin'),
  paymentController.verifyPayment
);

router.post(
  '/admin/payouts/process',
  protect,
  authorize('admin'),
  paymentController.processPayout
);

router.put(
  '/admin/payouts/:payoutId/complete',
  protect,
  authorize('admin'),
  paymentController.completePayout
);

// Doctor routes
router.get(
  '/doctor/payouts',
  protect,
  authorize('doctor'),
  paymentController.getDoctorPayouts
);

module.exports = router;

