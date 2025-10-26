const Prescription = require('../models/Prescription');
const Appointment = require('../models/Appointment');
const { successResponse, errorResponse } = require('../utils/responseHandler');
const AppError = require('../utils/appError');

/**
 * Create prescription
 * POST /api/doctor/prescriptions
 */
exports.createPrescription = async (req, res, next) => {
  try {
    const doctorId = req.user.id;
    const {
      patientId,
      appointmentId,
      diagnosis,
      medications,
      labTests,
      notes,
      followUpDate,
      digitalSignature
    } = req.body;
    
    // Validate required fields
    if (!patientId || !diagnosis || !medications || medications.length === 0) {
      throw new AppError('Patient, diagnosis, and at least one medication are required', 400);
    }
    
    // Verify appointment if provided
    if (appointmentId) {
      const appointment = await Appointment.findOne({
        _id: appointmentId,
        doctor: doctorId,
        patient: patientId
      });
      
      if (!appointment) {
        throw new AppError('Appointment not found or unauthorized', 404);
      }
    }
    
    // Create prescription
    const prescription = await Prescription.create({
      patient: patientId,
      doctor: doctorId,
      appointment: appointmentId,
      diagnosis,
      medications,
      labTests,
      notes,
      followUpDate,
      digitalSignature,
      status: 'active'
    });
    
    // Populate patient and doctor info
    await prescription.populate([
      { path: 'patient', select: 'firstName lastName email phone dateOfBirth gender bloodGroup' },
      { path: 'doctor', select: 'firstName lastName specialization licenseNumber' }
    ]);
    
    successResponse(res, { prescription }, 'Prescription created successfully', 201);
    
  } catch (error) {
    next(error);
  }
};

/**
 * Get patient prescriptions
 * GET /api/doctor/patients/:patientId/prescriptions
 */
exports.getPatientPrescriptions = async (req, res, next) => {
  try {
    const { patientId } = req.params;
    const doctorId = req.user.id;
    
    // Verify doctor has permission
    const hasAppointment = await Appointment.findOne({
      doctor: doctorId,
      patient: patientId
    });
    
    if (!hasAppointment) {
      throw new AppError('No appointment history with this patient', 403);
    }
    
    const prescriptions = await Prescription.find({
      patient: patientId,
      doctor: doctorId
    }).sort({ createdAt: -1 });
    
    successResponse(res, { prescriptions }, 'Prescriptions retrieved successfully');
    
  } catch (error) {
    next(error);
  }
};

/**
 * Get doctor prescriptions
 * GET /api/doctor/prescriptions
 */
exports.getDoctorPrescriptions = async (req, res, next) => {
  try {
    const doctorId = req.user.id;
    const { status, limit = 50 } = req.query;
    
    const query = { doctor: doctorId };
    
    if (status) {
      query.status = status;
    }
    
    const prescriptions = await Prescription.find(query)
      .sort({ createdAt: -1 })
      .limit(parseInt(limit));
    
    successResponse(res, { 
      prescriptions,
      count: prescriptions.length 
    }, 'Prescriptions retrieved successfully');
    
  } catch (error) {
    next(error);
  }
};

/**
 * Get prescription by ID
 * GET /api/doctor/prescriptions/:id
 */
exports.getPrescriptionById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const doctorId = req.user.id;
    
    const prescription = await Prescription.findOne({
      _id: id,
      doctor: doctorId
    });
    
    if (!prescription) {
      throw new AppError('Prescription not found', 404);
    }
    
    successResponse(res, { prescription }, 'Prescription retrieved successfully');
    
  } catch (error) {
    next(error);
  }
};

/**
 * Update prescription status
 * PUT /api/doctor/prescriptions/:id/status
 */
exports.updatePrescriptionStatus = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { status } = req.body;
    const doctorId = req.user.id;
    
    if (!['active', 'completed', 'cancelled'].includes(status)) {
      throw new AppError('Invalid status', 400);
    }
    
    const prescription = await Prescription.findOneAndUpdate(
      { _id: id, doctor: doctorId },
      { status },
      { new: true }
    );
    
    if (!prescription) {
      throw new AppError('Prescription not found', 404);
    }
    
    successResponse(res, { prescription }, 'Prescription status updated successfully');
    
  } catch (error) {
    next(error);
  }
};

