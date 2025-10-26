const express = require('express');
const router = express.Router();
const appointmentController = require('../controllers/appointmentController');
const { protect, authorize } = require('../middleware/auth');

// Public routes (no authentication required for browsing)
router.get('/available-doctors', appointmentController.getAvailableDoctors);
router.get('/doctors/:id/availability', appointmentController.getDoctorAvailability);

// Protected routes - require authentication
// Patient-specific routes
router.post('/book', protect, authorize('patient'), appointmentController.bookAppointment);
router.get('/patient/upcoming', protect, authorize('patient'), appointmentController.getPatientUpcomingAppointments);
router.get('/patient/past', protect, authorize('patient'), appointmentController.getPatientPastAppointments);
router.get('/patient', protect, authorize('patient'), appointmentController.getAllPatientAppointments);

// Shared routes (patient, doctor, or admin can access)
router.get('/:id', protect, appointmentController.getAppointmentDetails);
router.put('/:id/cancel', protect, appointmentController.cancelAppointment);

module.exports = router;

