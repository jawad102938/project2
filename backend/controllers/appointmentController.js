const Appointment = require('../models/Appointment');
const TimeSlot = require('../models/TimeSlot');
const AppointmentAudit = require('../models/AppointmentAudit');
const Doctor = require('../models/Doctor');
const Patient = require('../models/Patient');
const { AppError } = require('../middleware/errorHandler');
const ResponseHandler = require('../utils/responseHandler');

/**
 * @desc    Get available doctors with filters
 * @route   GET /api/appointments/available-doctors
 * @access  Private
 */
exports.getAvailableDoctors = async (req, res, next) => {
  try {
    const { specialization, minFee, maxFee, sortBy = 'rating' } = req.query;
    
    const query = {
      role: 'doctor',
      status: 'active',
      isVerified: true
    };
    
    if (specialization) {
      query.specialization = new RegExp(specialization, 'i');
    }
    
    // Build fee filter based on appointment type
    if (minFee || maxFee) {
      query.$or = [];
      if (minFee) {
        query.$or.push(
          { onlineConsultationFee: { $gte: parseFloat(minFee) } },
          { homeVisitFee: { $gte: parseFloat(minFee) } }
        );
      }
      if (maxFee) {
        query.$or.push(
          { onlineConsultationFee: { $lte: parseFloat(maxFee) } },
          { homeVisitFee: { $lte: parseFloat(maxFee) } }
        );
      }
    }
    
    let sortOptions = {};
    switch (sortBy) {
      case 'fee_low':
        sortOptions = { onlineConsultationFee: 1 };
        break;
      case 'fee_high':
        sortOptions = { onlineConsultationFee: -1 };
        break;
      case 'experience':
        sortOptions = { experience: -1 };
        break;
      case 'rating':
      default:
        sortOptions = { 'rating.average': -1 };
    }
    
    const doctors = await Doctor.find(query)
      .select('-password')
      .sort(sortOptions)
      .limit(50);
    
    const doctorsWithPublicData = doctors.map(doc => doc.toPublicJSON());
    
    ResponseHandler.success(res, 'Doctors retrieved successfully', {
      doctors: doctorsWithPublicData,
      count: doctorsWithPublicData.length
    });
    
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get doctor availability for specific dates
 * @route   GET /api/appointments/doctors/:id/availability
 * @access  Private
 */
exports.getDoctorAvailability = async (req, res, next) => {
  try {
    const { id: doctorId } = req.params;
    const { startDate, endDate } = req.query;
    
    // Validate doctor exists
    const doctor = await Doctor.findById(doctorId);
    if (!doctor) {
      return next(new AppError('Doctor not found', 404));
    }
    
    const start = startDate ? new Date(startDate) : new Date();
    const end = endDate ? new Date(endDate) : new Date(Date.now() + 7 * 24 * 60 * 60 * 1000); // 7 days from now
    
    // Get or create time slots for the date range
    const slots = [];
    for (let date = new Date(start); date <= end; date.setDate(date.getDate() + 1)) {
      let timeSlot = await TimeSlot.findOne({
        doctor: doctorId,
        date: new Date(date.setHours(0, 0, 0, 0))
      });
      
      if (!timeSlot) {
        // Generate slots based on doctor's availability
        const slotData = TimeSlot.generateSlotsForDay(doctorId, new Date(date), doctor.availability);
        if (slotData) {
          timeSlot = await TimeSlot.create(slotData);
        }
      }
      
      if (timeSlot && timeSlot.isAvailable) {
        slots.push({
          date: timeSlot.date,
          dayOfWeek: timeSlot.dayOfWeek,
          availableSlots: timeSlot.getAvailableSlots()
        });
      }
    }
    
    ResponseHandler.success(res, 'Doctor availability retrieved successfully', {
      doctor: doctor.toPublicJSON(),
      availability: slots
    });
    
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Book an appointment
 * @route   POST /api/appointments/book
 * @access  Private (Patient)
 */
exports.bookAppointment = async (req, res, next) => {
  try {
    const patientId = req.user.id;
    const {
      doctorId,
      appointmentType,
      appointmentDate,
      timeSlot,
      reason,
      symptoms
    } = req.body;
    
    // Validate required fields
    if (!doctorId || !appointmentType || !appointmentDate || !timeSlot || !reason) {
      return next(new AppError('Missing required fields', 400));
    }
    
    // Validate doctor exists and is active
    const doctor = await Doctor.findById(doctorId);
    if (!doctor || doctor.status !== 'active' || !doctor.isVerified) {
      return next(new AppError('Doctor not available', 404));
    }
    
    // Get patient details
    const patient = await Patient.findById(patientId);
    if (!patient) {
      return next(new AppError('Patient not found', 404));
    }
    
    // Check for conflicts
    const hasConflict = await Appointment.hasConflict(doctorId, appointmentDate, timeSlot);
    if (hasConflict) {
      return next(new AppError('This time slot is no longer available', 409));
    }
    
    // Determine fee based on appointment type
    const fee = appointmentType === 'online' 
      ? doctor.onlineConsultationFee 
      : doctor.homeVisitFee;
    
    // Create appointment
    const appointment = await Appointment.create({
      patient: patientId,
      doctor: doctorId,
      appointmentType,
      appointmentDate: new Date(appointmentDate),
      timeSlot,
      status: 'pending',
      fee,
      paymentStatus: 'unpaid',
      reason,
      symptoms: symptoms || []
    });
    
    // Update time slot
    const date = new Date(appointmentDate);
    let timeSlotDoc = await TimeSlot.findOne({
      doctor: doctorId,
      date: new Date(date.setHours(0, 0, 0, 0))
    });
    
    if (timeSlotDoc) {
      timeSlotDoc.bookSlot(timeSlot.startTime, timeSlot.endTime, appointment._id);
      await timeSlotDoc.save();
    }
    
    // Create audit log
    await AppointmentAudit.logAction(
      appointment._id,
      'created',
      patientId,
      'patient',
      { newData: appointment.toObject() }
    );
    
    // Populate appointment data
    const populatedAppointment = await Appointment.findById(appointment._id)
      .populate('patient', 'firstName lastName email phone')
      .populate('doctor', 'firstName lastName specialization onlineConsultationFee homeVisitFee');
    
    ResponseHandler.success(res, 'Appointment booked successfully', {
      appointment: populatedAppointment
    }, 201);
    
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get patient's upcoming appointments
 * @route   GET /api/appointments/patient/upcoming
 * @access  Private (Patient)
 */
exports.getPatientUpcomingAppointments = async (req, res, next) => {
  try {
    const patientId = req.user.id;
    
    const appointments = await Appointment.find({
      patient: patientId,
      appointmentDate: { $gte: new Date() },
      status: { $in: ['pending', 'confirmed'] }
    })
      .populate('doctor', 'firstName lastName specialization profileImage onlineConsultationFee homeVisitFee rating')
      .sort({ appointmentDate: 1 });
    
    ResponseHandler.success(res, 'Upcoming appointments retrieved successfully', {
      appointments,
      count: appointments.length
    });
    
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get patient's past appointments
 * @route   GET /api/appointments/patient/past
 * @access  Private (Patient)
 */
exports.getPatientPastAppointments = async (req, res, next) => {
  try {
    const patientId = req.user.id;
    const { page = 1, limit = 10 } = req.query;
    
    const skip = (page - 1) * limit;
    
    const appointments = await Appointment.find({
      patient: patientId,
      $or: [
        { appointmentDate: { $lt: new Date() } },
        { status: { $in: ['completed', 'cancelled', 'no_show'] } }
      ]
    })
      .populate('doctor', 'firstName lastName specialization profileImage')
      .sort({ appointmentDate: -1 })
      .skip(skip)
      .limit(parseInt(limit));
    
    const total = await Appointment.countDocuments({
      patient: patientId,
      $or: [
        { appointmentDate: { $lt: new Date() } },
        { status: { $in: ['completed', 'cancelled', 'no_show'] } }
      ]
    });
    
    ResponseHandler.paginated(res, 'Past appointments retrieved successfully', appointments, {
      page: parseInt(page),
      limit: parseInt(limit),
      total
    });
    
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get all patient appointments
 * @route   GET /api/appointments/patient
 * @access  Private (Patient)
 */
exports.getAllPatientAppointments = async (req, res, next) => {
  try {
    const patientId = req.user.id;
    const { status, page = 1, limit = 10 } = req.query;
    
    const query = { patient: patientId };
    if (status) {
      query.status = status;
    }
    
    const skip = (page - 1) * limit;
    
    const appointments = await Appointment.find(query)
      .populate('doctor', 'firstName lastName specialization profileImage onlineConsultationFee homeVisitFee')
      .sort({ appointmentDate: -1 })
      .skip(skip)
      .limit(parseInt(limit));
    
    const total = await Appointment.countDocuments(query);
    
    ResponseHandler.paginated(res, 'Appointments retrieved successfully', appointments, {
      page: parseInt(page),
      limit: parseInt(limit),
      total
    });
    
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Cancel an appointment
 * @route   PUT /api/appointments/:id/cancel
 * @access  Private
 */
exports.cancelAppointment = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { reason } = req.body;
    const userId = req.user.id;
    const userRole = req.user.role;
    
    const appointment = await Appointment.findById(id);
    if (!appointment) {
      return next(new AppError('Appointment not found', 404));
    }
    
    // Check if user has permission to cancel
    if (userRole === 'patient' && appointment.patient.toString() !== userId) {
      return next(new AppError('Not authorized to cancel this appointment', 403));
    }
    
    if (userRole === 'doctor' && appointment.doctor.toString() !== userId) {
      return next(new AppError('Not authorized to cancel this appointment', 403));
    }
    
    // Check if appointment can be cancelled
    if (!appointment.canBeCancelled()) {
      return next(new AppError('Appointment cannot be cancelled at this time', 400));
    }
    
    // Store previous data for audit
    const previousData = appointment.toObject();
    
    // Update appointment
    appointment.status = 'cancelled';
    appointment.cancelledBy = userId;
    appointment.cancellationReason = reason || 'No reason provided';
    appointment.cancelledAt = new Date();
    await appointment.save();
    
    // Release time slot
    const date = new Date(appointment.appointmentDate);
    const timeSlotDoc = await TimeSlot.findOne({
      doctor: appointment.doctor,
      date: new Date(date.setHours(0, 0, 0, 0))
    });
    
    if (timeSlotDoc) {
      timeSlotDoc.releaseSlot(appointment.timeSlot.startTime, appointment.timeSlot.endTime);
      await timeSlotDoc.save();
    }
    
    // Create audit log
    await AppointmentAudit.logAction(
      appointment._id,
      'cancelled',
      userId,
      userRole,
      {
        previousData,
        newData: appointment.toObject(),
        reason
      }
    );
    
    const populatedAppointment = await Appointment.findById(appointment._id)
      .populate('patient', 'firstName lastName email')
      .populate('doctor', 'firstName lastName specialization');
    
    ResponseHandler.success(res, 'Appointment cancelled successfully', {
      appointment: populatedAppointment
    });
    
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get appointment details
 * @route   GET /api/appointments/:id
 * @access  Private
 */
exports.getAppointmentDetails = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;
    const userRole = req.user.role;
    
    const appointment = await Appointment.findById(id)
      .populate('patient', 'firstName lastName email phone profileImage dateOfBirth gender')
      .populate('doctor', 'firstName lastName specialization profileImage onlineConsultationFee homeVisitFee rating experience qualifications');
    
    if (!appointment) {
      return next(new AppError('Appointment not found', 404));
    }
    
    // Check authorization
    if (userRole === 'patient' && appointment.patient._id.toString() !== userId) {
      return next(new AppError('Not authorized to view this appointment', 403));
    }
    
    if (userRole === 'doctor' && appointment.doctor._id.toString() !== userId) {
      return next(new AppError('Not authorized to view this appointment', 403));
    }
    
    ResponseHandler.success(res, 'Appointment details retrieved successfully', {
      appointment
    });
    
  } catch (error) {
    next(error);
  }
};

