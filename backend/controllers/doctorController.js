const mongoose = require('mongoose');
const Doctor = require('../models/Doctor');
const Appointment = require('../models/Appointment');
const Prescription = require('../models/Prescription');
const TimeSlot = require('../models/TimeSlot');
const { successResponse, errorResponse } = require('../utils/responseHandler');
const AppError = require('../utils/appError');

/**
 * Get doctor dashboard statistics
 * GET /api/doctor/dashboard-stats
 */
exports.getDoctorDashboardStats = async (req, res, next) => {
  try {
    const doctorId = req.user.id;
    
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);
    
    const startOfMonth = new Date(today.getFullYear(), today.getMonth(), 1);
    
    // Today's appointments
    const todayAppointments = await Appointment.find({
      doctor: doctorId,
      dateTime: { $gte: today, $lt: tomorrow }
    }).populate('patient', 'firstName lastName phone profileImage');
    
    // Total patients (unique)
    const totalPatients = await Appointment.distinct('patient', {
      doctor: doctorId,
      status: { $in: ['confirmed', 'completed'] }
    });
    
    // Monthly earnings
    const monthlyAppointments = await Appointment.find({
      doctor: doctorId,
      dateTime: { $gte: startOfMonth },
      status: 'completed'
    });
    
    const monthlyEarnings = monthlyAppointments.reduce((sum, apt) => sum + apt.fee, 0);
    
    // Get doctor rating
    const doctor = await Doctor.findById(doctorId);
    
    // Upcoming appointments count
    const upcomingCount = await Appointment.countDocuments({
      doctor: doctorId,
      dateTime: { $gte: new Date() },
      status: { $in: ['pending', 'confirmed'] }
    });
    
    // Pending appointments (today)
    const pendingToday = todayAppointments.filter(apt => 
      apt.status === 'pending' || apt.status === 'confirmed'
    ).length;
    
    successResponse(res, {
      stats: {
        todayAppointments: todayAppointments.length,
        pendingToday,
        totalPatients: totalPatients.length,
        monthlyEarnings,
        rating: doctor?.rating?.average || 0,
        totalReviews: doctor?.rating?.count || 0,
        upcomingAppointments: upcomingCount
      },
      todaySchedule: todayAppointments
    }, 'Dashboard stats retrieved successfully');
    
  } catch (error) {
    next(error);
  }
};

/**
 * Get doctor appointments with filters
 * GET /api/doctor/appointments
 */
exports.getDoctorAppointments = async (req, res, next) => {
  try {
    const doctorId = req.user.id;
    const { status, date, type } = req.query;
    
    const query = { doctor: doctorId };
    
    // Filter by status
    if (status) {
      query.status = status;
    }
    
    // Filter by date
    if (date) {
      const startDate = new Date(date);
      startDate.setHours(0, 0, 0, 0);
      const endDate = new Date(startDate);
      endDate.setDate(endDate.getDate() + 1);
      
      query.dateTime = { $gte: startDate, $lt: endDate };
    }
    
    // Filter by type
    if (type) {
      query.consultationType = type;
    }
    
    const appointments = await Appointment.find(query)
      .populate('patient', 'firstName lastName phone email profileImage dateOfBirth gender bloodGroup')
      .sort({ dateTime: -1 })
      .limit(100);
    
    successResponse(res, { appointments }, 'Appointments retrieved successfully');
    
  } catch (error) {
    next(error);
  }
};

/**
 * Update appointment status
 * PUT /api/doctor/appointments/:id/status
 */
exports.updateAppointmentStatus = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { status, notes } = req.body;
    const doctorId = req.user.id;
    
    const appointment = await Appointment.findOne({
      _id: id,
      doctor: doctorId
    });
    
    if (!appointment) {
      throw new AppError('Appointment not found', 404);
    }
    
    // Validate status transition
    const validTransitions = {
      'pending': ['confirmed', 'cancelled'],
      'confirmed': ['in_progress', 'cancelled', 'no_show'],
      'in_progress': ['completed', 'cancelled'],
    };
    
    if (!validTransitions[appointment.status]?.includes(status)) {
      throw new AppError(`Cannot change status from ${appointment.status} to ${status}`, 400);
    }
    
    appointment.status = status;
    
    if (status === 'in_progress') {
      appointment.startedAt = new Date();
    } else if (status === 'completed') {
      appointment.completedAt = new Date();
    } else if (status === 'cancelled') {
      appointment.cancelledBy = doctorId;
      appointment.cancellationReason = notes || 'Cancelled by doctor';
      appointment.cancelledAt = new Date();
    }
    
    if (notes) {
      appointment.doctorNotes = notes;
    }
    
    await appointment.save();
    
    // Populate patient info for response
    await appointment.populate('patient', 'firstName lastName phone email');
    
    successResponse(res, { appointment }, 'Appointment status updated successfully');
    
  } catch (error) {
    next(error);
  }
};

/**
 * Get doctor earnings
 * GET /api/doctor/earnings
 */
exports.getDoctorEarnings = async (req, res, next) => {
  try {
    const doctorId = req.user.id;
    const { period = 'month' } = req.query;
    
    let startDate = new Date();
    
    switch (period) {
      case 'today':
        startDate.setHours(0, 0, 0, 0);
        break;
      case 'week':
        startDate.setDate(startDate.getDate() - 7);
        break;
      case 'month':
        startDate.setMonth(startDate.getMonth() - 1);
        break;
      case 'year':
        startDate.setFullYear(startDate.getFullYear() - 1);
        break;
    }
    
    const appointments = await Appointment.find({
      doctor: doctorId,
      status: 'completed',
      completedAt: { $gte: startDate }
    }).sort({ completedAt: -1 });
    
    const totalEarnings = appointments.reduce((sum, apt) => sum + apt.fee, 0);
    const totalConsultations = appointments.length;
    
    // Group by consultation type
    const byType = appointments.reduce((acc, apt) => {
      const type = apt.consultationType;
      if (!acc[type]) {
        acc[type] = { count: 0, earnings: 0 };
      }
      acc[type].count++;
      acc[type].earnings += apt.fee;
      return acc;
    }, {});
    
    // Daily breakdown for charts
    const dailyBreakdown = appointments.reduce((acc, apt) => {
      const date = apt.completedAt.toISOString().split('T')[0];
      if (!acc[date]) {
        acc[date] = { count: 0, earnings: 0 };
      }
      acc[date].count++;
      acc[date].earnings += apt.fee;
      return acc;
    }, {});
    
    successResponse(res, {
      totalEarnings,
      totalConsultations,
      period,
      byType,
      dailyBreakdown,
      appointments: appointments.slice(0, 10) // Recent 10
    }, 'Earnings retrieved successfully');
    
  } catch (error) {
    next(error);
  }
};

/**
 * Set doctor availability
 * POST /api/doctor/availability
 */
exports.setDoctorAvailability = async (req, res, next) => {
  try {
    const doctorId = req.user.id;
    const { date, slots, action } = req.body; // action: 'create' or 'delete'
    
    if (action === 'delete') {
      // Delete time slots
      await TimeSlot.deleteMany({
        doctor: doctorId,
        startTime: { $gte: new Date(date) }
      });
      
      return successResponse(res, {}, 'Time slots deleted successfully');
    }
    
    // Create time slots
    if (!slots || !Array.isArray(slots)) {
      throw new AppError('Slots array is required', 400);
    }
    
    const timeSlots = slots.map(slot => ({
      doctor: doctorId,
      startTime: new Date(slot.startTime),
      endTime: new Date(slot.endTime),
      isAvailable: true,
      isBooked: false
    }));
    
    await TimeSlot.insertMany(timeSlots);
    
    successResponse(res, { 
      count: timeSlots.length,
      slots: timeSlots 
    }, 'Availability set successfully');
    
  } catch (error) {
    next(error);
  }
};

/**
 * Get patient medical history
 * GET /api/doctor/patients/:id/medical-history
 */
exports.getPatientMedicalHistory = async (req, res, next) => {
  try {
    const { id: patientId } = req.params;
    const doctorId = req.user.id;
    
    // Verify doctor has had appointments with this patient
    const hasAppointment = await Appointment.findOne({
      doctor: doctorId,
      patient: patientId
    });
    
    if (!hasAppointment) {
      throw new AppError('No appointment history with this patient', 403);
    }
    
    // Get patient details with medical history
    const patient = await mongoose.model('User').findById(patientId)
      .select('firstName lastName email phone dateOfBirth gender bloodGroup medicalHistory emergencyContact');
    
    if (!patient) {
      throw new AppError('Patient not found', 404);
    }
    
    // Get appointment history
    const appointments = await Appointment.find({
      patient: patientId,
      doctor: doctorId,
      status: 'completed'
    }).sort({ completedAt: -1 });
    
    // Get prescriptions
    const prescriptions = await Prescription.find({
      patient: patientId,
      doctor: doctorId
    }).sort({ createdAt: -1 });
    
    successResponse(res, {
      patient,
      appointments,
      prescriptions
    }, 'Patient medical history retrieved successfully');
    
  } catch (error) {
    next(error);
  }
};

