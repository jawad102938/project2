const Payment = require('../models/Payment');
const BankAccount = require('../models/BankAccount');
const Payout = require('../models/Payout');
const Appointment = require('../models/Appointment');
const TransactionAudit = require('../models/TransactionAudit');
const { successResponse, errorResponse } = require('../utils/responseHandler');
const AppError = require('../utils/appError');

/**
 * Initiate payment for an appointment
 * POST /api/payments/initiate
 */
exports.initiatePayment = async (req, res, next) => {
  try {
    const { appointmentId } = req.body;
    const patientId = req.user.id;

    // Fetch appointment
    const appointment = await Appointment.findById(appointmentId)
      .populate('doctor', 'firstName lastName');

    if (!appointment) {
      return next(new AppError('Appointment not found', 404));
    }

    if (appointment.patient.toString() !== patientId) {
      return next(new AppError('Unauthorized', 403));
    }

    // Check if payment already exists
    let payment = await Payment.findOne({ appointment: appointmentId });

    if (!payment) {
      // Get bank account (least used or primary)
      const bankAccount = await BankAccount.getLeastUsedAccount() || 
                          await BankAccount.getPrimaryAccount();

      if (!bankAccount) {
        return next(new AppError('No bank account available. Please contact support.', 500));
      }

      // Create new payment
      payment = await Payment.create({
        appointment: appointmentId,
        patient: patientId,
        doctor: appointment.doctor._id,
        amount: appointment.consultationFee,
        bankAccount: bankAccount._id,
        paymentMethod: 'bank_transfer'
      });

      // Generate reference number
      payment.generateReferenceNumber();
      payment.calculateEarnings();
      await payment.save();

      // Update bank account usage
      bankAccount.recordUsage(appointment.consultationFee);
      await bankAccount.save();

      // Log audit
      await TransactionAudit.logPaymentAction({
        paymentId: payment._id,
        userId: patientId,
        userRole: 'patient',
        action: 'initiate_payment',
        description: 'Payment initiated for appointment',
        amount: payment.amount,
        status: 'success'
      });
    }

    // Populate bank account details
    await payment.populate('bankAccount');

    return successResponse(res, {
      message: 'Payment details generated successfully',
      payment: payment.toPublicJSON(),
      bankAccount: payment.bankAccount.toPublicJSON()
    });

  } catch (error) {
    console.error('Initiate payment error:', error);
    next(error);
  }
};

/**
 * Upload payment proof
 * POST /api/payments/upload-proof
 */
exports.uploadPaymentProof = async (req, res, next) => {
  try {
    const { 
      paymentId, 
      transactionId, 
      transactionDate,
      bankName, 
      remarks 
    } = req.body;
    const patientId = req.user.id;

    // In production, handle file upload with multer/cloudinary
    // For now, we'll accept imageUrl from request
    const { imageUrl, fileName, fileSize } = req.body;

    const payment = await Payment.findById(paymentId);

    if (!payment) {
      return next(new AppError('Payment not found', 404));
    }

    if (payment.patient.toString() !== patientId) {
      return next(new AppError('Unauthorized', 403));
    }

    if (payment.status !== 'pending' && payment.status !== 'rejected') {
      return next(new AppError('Payment proof already uploaded', 400));
    }

    // Update payment with proof
    payment.status = 'proof_uploaded';
    payment.proofOfPayment = {
      imageUrl,
      fileName,
      fileSize,
      uploadedAt: new Date()
    };
    payment.transactionDetails = {
      transactionId,
      transactionDate: new Date(transactionDate),
      bankName,
      remarks
    };

    await payment.save();

    // Log audit
    await TransactionAudit.logPaymentAction({
      paymentId: payment._id,
      userId: patientId,
      userRole: 'patient',
      action: 'upload_proof',
      description: 'Payment proof uploaded',
      amount: payment.amount,
      status: 'success'
    });

    return successResponse(res, {
      message: 'Payment proof uploaded successfully',
      payment: payment.toPublicJSON()
    });

  } catch (error) {
    console.error('Upload proof error:', error);
    next(error);
  }
};

/**
 * Get payment status
 * GET /api/payments/status/:appointmentId
 */
exports.getPaymentStatus = async (req, res, next) => {
  try {
    const { appointmentId } = req.params;
    const userId = req.user.id;

    const payment = await Payment.findOne({ appointment: appointmentId })
      .populate('bankAccount', 'accountName bankName accountNumber')
      .populate('verificationStatus.verifiedBy', 'firstName lastName');

    if (!payment) {
      return next(new AppError('Payment not found', 404));
    }

    // Check authorization
    if (payment.patient.toString() !== userId && 
        payment.doctor.toString() !== userId && 
        req.user.role !== 'admin') {
      return next(new AppError('Unauthorized', 403));
    }

    return successResponse(res, {
      payment: payment.toPublicJSON(),
      bankAccount: payment.bankAccount?.toPublicJSON()
    });

  } catch (error) {
    console.error('Get payment status error:', error);
    next(error);
  }
};

/**
 * Get patient payment history
 * GET /api/payments/patient/history
 */
exports.getPatientPaymentHistory = async (req, res, next) => {
  try {
    const patientId = req.user.id;
    const { status, limit = 20, page = 1 } = req.query;

    const query = { patient: patientId };
    if (status) query.status = status;

    const payments = await Payment.find(query)
      .populate('appointment', 'dateTime consultationType')
      .populate('doctor', 'firstName lastName specialization')
      .sort({ createdAt: -1 })
      .limit(parseInt(limit))
      .skip((parseInt(page) - 1) * parseInt(limit));

    const total = await Payment.countDocuments(query);

    return successResponse(res, {
      payments: payments.map(p => p.toPublicJSON()),
      pagination: {
        total,
        page: parseInt(page),
        limit: parseInt(limit),
        pages: Math.ceil(total / parseInt(limit))
      }
    });

  } catch (error) {
    console.error('Get payment history error:', error);
    next(error);
  }
};

/**
 * Get pending payments (Admin)
 * GET /api/admin/payments/pending
 */
exports.getPendingPayments = async (req, res, next) => {
  try {
    const { limit = 20, page = 1 } = req.query;

    const query = { status: 'proof_uploaded' };

    const payments = await Payment.find(query)
      .populate('patient', 'firstName lastName email')
      .populate('doctor', 'firstName lastName specialization')
      .populate('appointment', 'dateTime consultationType')
      .sort({ 'proofOfPayment.uploadedAt': -1 })
      .limit(parseInt(limit))
      .skip((parseInt(page) - 1) * parseInt(limit));

    const total = await Payment.countDocuments(query);

    return successResponse(res, {
      payments: payments.map(p => p.toPublicJSON()),
      pagination: {
        total,
        page: parseInt(page),
        limit: parseInt(limit),
        pages: Math.ceil(total / parseInt(limit))
      }
    });

  } catch (error) {
    console.error('Get pending payments error:', error);
    next(error);
  }
};

/**
 * Verify payment (Admin)
 * PUT /api/admin/payments/:paymentId/verify
 */
exports.verifyPayment = async (req, res, next) => {
  try {
    const { paymentId } = req.params;
    const { status, notes, rejectionReason } = req.body;
    const adminId = req.user.id;

    if (!['verified', 'rejected'].includes(status)) {
      return next(new AppError('Invalid status', 400));
    }

    const payment = await Payment.findById(paymentId)
      .populate('appointment');

    if (!payment) {
      return next(new AppError('Payment not found', 404));
    }

    if (payment.status !== 'proof_uploaded') {
      return next(new AppError('Payment cannot be verified in current state', 400));
    }

    const previousStatus = payment.status;

    // Update payment
    payment.status = status;
    payment.verificationStatus = {
      verifiedBy: adminId,
      verifiedAt: new Date(),
      verificationNotes: notes,
      rejectionReason: status === 'rejected' ? rejectionReason : undefined
    };

    await payment.save();

    // Update appointment status if verified
    if (status === 'verified') {
      const appointment = payment.appointment;
      if (appointment && appointment.paymentStatus === 'pending') {
        appointment.paymentStatus = 'paid';
        appointment.status = 'confirmed';
        await appointment.save();
      }
    }

    // Log audit
    await TransactionAudit.logPaymentAction({
      paymentId: payment._id,
      userId: adminId,
      userRole: 'admin',
      action: status === 'verified' ? 'verify_payment' : 'reject_payment',
      description: `Payment ${status} by admin`,
      previousState: { status: previousStatus },
      newState: { status: payment.status },
      amount: payment.amount,
      status: 'success',
      notes
    });

    return successResponse(res, {
      message: `Payment ${status} successfully`,
      payment: payment.toPublicJSON()
    });

  } catch (error) {
    console.error('Verify payment error:', error);
    next(error);
  }
};

/**
 * Process payout to doctor (Admin)
 * POST /api/admin/payouts/process
 */
exports.processPayout = async (req, res, next) => {
  try {
    const { 
      doctorId, 
      amount, 
      paymentIds,
      bankDetails,
      notes 
    } = req.body;
    const adminId = req.user.id;

    // Create payout
    const payout = await Payout.create({
      doctor: doctorId,
      amount,
      payments: paymentIds,
      bankDetails,
      status: 'processing',
      processingNotes: notes
    });

    payout.calculateNetAmount();
    await payout.save();

    // Update related payments
    await Payment.updateMany(
      { _id: { $in: paymentIds } },
      { 
        payoutStatus: 'processing',
        payoutDate: new Date()
      }
    );

    // Log audit
    await TransactionAudit.logPayoutAction({
      payoutId: payout._id,
      userId: adminId,
      userRole: 'admin',
      action: 'process_payout',
      description: 'Payout initiated for doctor',
      amount: payout.amount,
      status: 'success',
      notes
    });

    return successResponse(res, {
      message: 'Payout processing initiated',
      payout: payout.toPublicJSON()
    });

  } catch (error) {
    console.error('Process payout error:', error);
    next(error);
  }
};

/**
 * Complete payout (Admin)
 * PUT /api/admin/payouts/:payoutId/complete
 */
exports.completePayout = async (req, res, next) => {
  try {
    const { payoutId } = req.params;
    const { transactionReference, notes } = req.body;
    const adminId = req.user.id;

    const payout = await Payout.findById(payoutId);

    if (!payout) {
      return next(new AppError('Payout not found', 404));
    }

    if (payout.status !== 'processing') {
      return next(new AppError('Payout cannot be completed in current state', 400));
    }

    payout.markCompleted(adminId, transactionReference);
    payout.processingNotes = notes;
    await payout.save();

    // Update related payments
    await Payment.updateMany(
      { _id: { $in: payout.payments } },
      { payoutStatus: 'completed' }
    );

    // Log audit
    await TransactionAudit.logPayoutAction({
      payoutId: payout._id,
      userId: adminId,
      userRole: 'admin',
      action: 'complete_payout',
      description: 'Payout completed',
      amount: payout.amount,
      status: 'success',
      notes
    });

    return successResponse(res, {
      message: 'Payout completed successfully',
      payout: payout.toPublicJSON()
    });

  } catch (error) {
    console.error('Complete payout error:', error);
    next(error);
  }
};

/**
 * Get doctor payouts
 * GET /api/doctor/payouts
 */
exports.getDoctorPayouts = async (req, res, next) => {
  try {
    const doctorId = req.user.id;
    const { status, limit = 20, page = 1 } = req.query;

    const query = { doctor: doctorId };
    if (status) query.status = status;

    const payouts = await Payout.find(query)
      .populate('processedBy', 'firstName lastName')
      .sort({ createdAt: -1 })
      .limit(parseInt(limit))
      .skip((parseInt(page) - 1) * parseInt(limit));

    const total = await Payout.countDocuments(query);

    // Calculate summary
    const summary = await Payout.aggregate([
      { $match: { doctor: doctorId } },
      { 
        $group: {
          _id: '$status',
          total: { $sum: '$amount' },
          count: { $sum: 1 }
        }
      }
    ]);

    return successResponse(res, {
      payouts: payouts.map(p => p.toPublicJSON()),
      summary,
      pagination: {
        total,
        page: parseInt(page),
        limit: parseInt(limit),
        pages: Math.ceil(total / parseInt(limit))
      }
    });

  } catch (error) {
    console.error('Get doctor payouts error:', error);
    next(error);
  }
};

module.exports = exports;

