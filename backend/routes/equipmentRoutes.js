const express = require('express');
const { protect, authorize } = require('../middleware/auth');
const {
  getEquipmentCatalog,
  getEquipmentDetails,
  createEquipmentRequest,
  getPatientRequests,
  getAlamgirRequests,
  updateRequestStatus,
  assignDeliveryPerson,
  updateDeliveryStatus,
  returnEquipment,
  scheduleMaintenance,
  getMaintenanceHistory,
  getAlamgirDashboard,
  doctorApproveRequest,
  getDoctorPendingRequests,
  alamgirApproveRequest,
  getAlamgirPendingRequests,
  updateDeliveryTimeline,
} = require('../controllers/equipmentController');

const router = express.Router();

// Public routes - Equipment Catalog
router.get('/catalog', getEquipmentCatalog);
router.get('/:id', getEquipmentDetails);

// Protected routes - require authentication
router.use(protect);

// Patient routes
router.post('/requests', authorize(['patient']), createEquipmentRequest);
router.get('/requests/patient', authorize(['patient']), getPatientRequests);
router.put('/requests/:id/return', authorize(['patient', 'alamgir']), returnEquipment);

// Doctor routes
router.get('/requests/doctor-pending', authorize(['doctor']), getDoctorPendingRequests);
router.put('/requests/:id/doctor-approve', authorize(['doctor']), doctorApproveRequest);

// Alamgir routes
router.get('/alamgir/dashboard', authorize(['alamgir']), getAlamgirDashboard);
router.get('/requests/alamgir', authorize(['alamgir']), getAlamgirRequests);
router.get('/requests/alamgir-pending', authorize(['alamgir']), getAlamgirPendingRequests);
router.put('/requests/:id/alamgir-approve', authorize(['alamgir']), alamgirApproveRequest);
router.put('/requests/:id/status', authorize(['alamgir']), updateRequestStatus);
router.put('/requests/:id/delivery-status', authorize(['alamgir']), updateDeliveryTimeline);
router.post('/requests/:id/assign-delivery', authorize(['alamgir']), assignDeliveryPerson);
router.put('/delivery/:requestId/status', authorize(['alamgir', 'delivery_person']), updateDeliveryStatus);

// Maintenance routes
router.post('/maintenance', authorize(['alamgir']), scheduleMaintenance);
router.get('/:equipmentId/maintenance', authorize(['alamgir']), getMaintenanceHistory);

module.exports = router;

