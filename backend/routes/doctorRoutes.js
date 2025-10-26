const express = require('express');
const router = express.Router();
const doctorController = require('../controllers/doctorController');
const prescriptionController = require('../controllers/prescriptionController');
const { protect, authorize } = require('../middleware/auth');

// All routes require authentication and doctor role
router.use(protect);
router.use(authorize('doctor'));

// Dashboard & Stats
router.get('/dashboard-stats', doctorController.getDoctorDashboardStats);
router.get('/earnings', doctorController.getDoctorEarnings);

// Appointment Management
router.get('/appointments', doctorController.getDoctorAppointments);
router.put('/appointments/:id/status', doctorController.updateAppointmentStatus);

// Availability Management
router.post('/availability', doctorController.setDoctorAvailability);

// Patient Management
router.get('/patients/:id/medical-history', doctorController.getPatientMedicalHistory);
router.get('/patients/:patientId/prescriptions', prescriptionController.getPatientPrescriptions);

// Prescription Management
router.post('/prescriptions', prescriptionController.createPrescription);
router.get('/prescriptions', prescriptionController.getDoctorPrescriptions);
router.get('/prescriptions/:id', prescriptionController.getPrescriptionById);
router.put('/prescriptions/:id/status', prescriptionController.updatePrescriptionStatus);

module.exports = router;

