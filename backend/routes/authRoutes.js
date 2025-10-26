const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { protect, authorize } = require('../middleware/auth');

// Public routes
router.post('/register/patient', authController.registerPatient);
router.post('/register/doctor', authController.registerDoctor);
router.post('/register/alamgir', authController.registerAlamgir);
router.post('/login', authController.login);

// Protected routes
router.post('/logout', protect, authController.logout);
router.get('/me', protect, authController.getCurrentUser);
router.put('/password', protect, authController.updatePassword);

// Admin-only route
router.post('/register/admin', protect, authorize('admin'), authController.registerAdmin);

module.exports = router;

