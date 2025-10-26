const Equipment = require('../models/Equipment');
const EquipmentRequest = require('../models/EquipmentRequest');
const DeliveryTracking = require('../models/DeliveryTracking');
const MaintenanceLog = require('../models/MaintenanceLog');
const AppError = require('../utils/appError');
const { catchAsync } = require('../utils/catchAsync');
const ResponseHandler = require('../utils/responseHandler');

// @desc    Get equipment catalog with filters
// @route   GET /api/equipment/catalog
// @access  Public
exports.getEquipmentCatalog = catchAsync(async (req, res, next) => {
  const {
    category,
    search,
    minPrice,
    maxPrice,
    available,
    sortBy = 'name',
    page = 1,
    limit = 20,
  } = req.query;

  // Build query
  const query = { isActive: true };

  if (category) {
    query.category = category;
  }

  if (available === 'true') {
    query['inventory.availableUnits'] = { $gt: 0 };
  }

  if (minPrice || maxPrice) {
    query['rentalTerms.dailyRate'] = {};
    if (minPrice) query['rentalTerms.dailyRate'].$gte = Number(minPrice);
    if (maxPrice) query['rentalTerms.dailyRate'].$lte = Number(maxPrice);
  }

  if (search) {
    query.$text = { $search: search };
  }

  // Sorting
  let sort = {};
  switch (sortBy) {
    case 'price_low':
      sort = { 'rentalTerms.dailyRate': 1 };
      break;
    case 'price_high':
      sort = { 'rentalTerms.dailyRate': -1 };
      break;
    case 'rating':
      sort = { 'rating.average': -1 };
      break;
    case 'popular':
      sort = { totalRentals: -1 };
      break;
    default:
      sort = { name: 1 };
  }

  // Pagination
  const skip = (Number(page) - 1) * Number(limit);

  const equipment = await Equipment.find(query)
    .sort(sort)
    .skip(skip)
    .limit(Number(limit));

  const total = await Equipment.countDocuments(query);

  ResponseHandler.success(res, 'Equipment catalog retrieved successfully', {
    equipment,
    pagination: {
      total,
      page: Number(page),
      pages: Math.ceil(total / Number(limit)),
      limit: Number(limit),
    },
  });
});

// @desc    Get single equipment details
// @route   GET /api/equipment/:id
// @access  Public
exports.getEquipmentDetails = catchAsync(async (req, res, next) => {
  const equipment = await Equipment.findById(req.params.id);

  if (!equipment) {
    return next(new AppError('Equipment not found', 404));
  }

  ResponseHandler.success(res, 'Equipment details retrieved successfully', { equipment });
});

// @desc    Create equipment request
// @route   POST /api/equipment/requests
// @access  Private (Patient)
exports.createEquipmentRequest = catchAsync(async (req, res, next) => {
  const {
    equipmentId,
    quantity,
    startDate,
    endDate,
    deliveryAddress,
    doctorRecommendation,
    notes,
  } = req.body;

  const patientId = req.user.id;

  // Validate equipment exists and is available
  const equipment = await Equipment.findById(equipmentId);

  if (!equipment) {
    return next(new AppError('Equipment not found', 404));
  }

  if (!equipment.isAvailable()) {
    return next(new AppError('Equipment is not available', 400));
  }

  if (equipment.inventory.availableUnits < quantity) {
    return next(new AppError(`Only ${equipment.inventory.availableUnits} units available`, 400));
  }

  // Check doctor recommendation requirement
  if (equipment.requiresDoctorRecommendation && !doctorRecommendation) {
    return next(new AppError('Doctor recommendation is required for this equipment', 400));
  }

  // Calculate rental duration and pricing
  const start = new Date(startDate);
  const end = new Date(endDate);
  const duration = Math.ceil((end - start) / (1000 * 60 * 60 * 24));

  if (duration < equipment.rentalTerms.minRentalDays) {
    return next(new AppError(`Minimum rental period is ${equipment.rentalTerms.minRentalDays} days`, 400));
  }

  if (duration > equipment.rentalTerms.maxRentalDays) {
    return next(new AppError(`Maximum rental period is ${equipment.rentalTerms.maxRentalDays} days`, 400));
  }

  // Calculate rental fee (use weekly/monthly rates if applicable)
  let rentalFee;
  if (duration >= 30 && equipment.rentalTerms.monthlyRate) {
    const months = Math.ceil(duration / 30);
    rentalFee = equipment.rentalTerms.monthlyRate * months * quantity;
  } else if (duration >= 7 && equipment.rentalTerms.weeklyRate) {
    const weeks = Math.ceil(duration / 7);
    rentalFee = equipment.rentalTerms.weeklyRate * weeks * quantity;
  } else {
    rentalFee = equipment.rentalTerms.dailyRate * duration * quantity;
  }

  const securityDeposit = equipment.rentalTerms.securityDeposit * quantity;
  const deliveryFee = 50; // Fixed for now, can be calculated based on distance
  const setupFee = equipment.deliveryInformation.requiresSetup ? 30 * quantity : 0;
  const totalAmount = rentalFee + securityDeposit + deliveryFee + setupFee;

  // Generate request number
  const requestNumber = await EquipmentRequest.generateRequestNumber();

  // Create equipment request
  const equipmentRequest = await EquipmentRequest.create({
    requestNumber,
    patient: patientId,
    equipment: equipmentId,
    quantity,
    rentalPeriod: {
      startDate: start,
      endDate: end,
      duration,
    },
    deliveryAddress,
    doctorRecommendation: doctorRecommendation || {},
    pricing: {
      rentalFee,
      securityDeposit,
      deliveryFee,
      setupFee,
      totalAmount,
    },
    notes,
    status: equipment.requiresDoctorRecommendation ? 'pending_doctor_approval' : 'pending_alamgir',
  });

  // Update equipment inventory (reserve the units)
  equipment.inventory.availableUnits -= quantity;
  await equipment.save();

  ResponseHandler.success(res, 'Equipment request created successfully', { equipmentRequest });
});

// @desc    Get patient's equipment requests
// @route   GET /api/equipment/requests/patient
// @access  Private (Patient)
exports.getPatientRequests = catchAsync(async (req, res, next) => {
  const patientId = req.user.id;
  const { status, page = 1, limit = 10 } = req.query;

  const query = { patient: patientId };
  if (status) {
    query.status = status;
  }

  const skip = (Number(page) - 1) * Number(limit);

  const requests = await EquipmentRequest.find(query)
    .sort({ createdAt: -1 })
    .skip(skip)
    .limit(Number(limit));

  const total = await EquipmentRequest.countDocuments(query);

  ResponseHandler.success(res, 'Patient equipment requests retrieved successfully', {
    requests,
    pagination: {
      total,
      page: Number(page),
      pages: Math.ceil(total / Number(limit)),
      limit: Number(limit),
    },
  });
});

// @desc    Get Alamgir equipment requests (all requests for management)
// @route   GET /api/equipment/requests/alamgir
// @access  Private (Alamgir)
exports.getAlamgirRequests = catchAsync(async (req, res, next) => {
  const { status, priority, search, page = 1, limit = 20 } = req.query;

  const query = {};
  if (status) {
    query.status = status;
  }

  if (search) {
    query.requestNumber = { $regex: search, $options: 'i' };
  }

  const skip = (Number(page) - 1) * Number(limit);

  const requests = await EquipmentRequest.find(query)
    .sort({ createdAt: -1 })
    .skip(skip)
    .limit(Number(limit));

  const total = await EquipmentRequest.countDocuments(query);

  // Get stats
  const stats = await EquipmentRequest.aggregate([
    {
      $group: {
        _id: '$status',
        count: { $sum: 1 },
      },
    },
  ]);

  ResponseHandler.success(res, 'Alamgir equipment requests retrieved successfully', {
    requests,
    stats,
    pagination: {
      total,
      page: Number(page),
      pages: Math.ceil(total / Number(limit)),
      limit: Number(limit),
    },
  });
});

// @desc    Update equipment request status (Alamgir approval workflow)
// @route   PUT /api/equipment/requests/:id/status
// @access  Private (Alamgir)
exports.updateRequestStatus = catchAsync(async (req, res, next) => {
  const { status, notes, rejectionReason } = req.body;
  const alamgirUserId = req.user.id;

  const equipmentRequest = await EquipmentRequest.findById(req.params.id);

  if (!equipmentRequest) {
    return next(new AppError('Equipment request not found', 404));
  }

  // Update status
  equipmentRequest.updateStatus(status, alamgirUserId, notes);

  // Handle approval/rejection
  if (status === 'approved') {
    equipmentRequest.alamgirReview = {
      reviewedBy: alamgirUserId,
      reviewedAt: new Date(),
      approved: true,
      notes,
    };
  } else if (status === 'rejected') {
    equipmentRequest.alamgirReview = {
      reviewedBy: alamgirUserId,
      reviewedAt: new Date(),
      approved: false,
      notes,
      rejectionReason,
    };

    // Release reserved inventory
    const equipment = await Equipment.findById(equipmentRequest.equipment);
    if (equipment) {
      equipment.inventory.availableUnits += equipmentRequest.quantity;
      await equipment.save();
    }
  }

  await equipmentRequest.save();

  ResponseHandler.success(res, 'Equipment request status updated successfully', { equipmentRequest });
});

// @desc    Assign delivery person to equipment request
// @route   POST /api/equipment/requests/:id/assign-delivery
// @access  Private (Alamgir)
exports.assignDeliveryPerson = catchAsync(async (req, res, next) => {
  const { deliveryPersonId, scheduledDeliveryTime, specialInstructions } = req.body;

  const equipmentRequest = await EquipmentRequest.findById(req.params.id);

  if (!equipmentRequest) {
    return next(new AppError('Equipment request not found', 404));
  }

  if (equipmentRequest.status !== 'approved') {
    return next(new AppError('Request must be approved before assigning delivery', 400));
  }

  // Update equipment request
  equipmentRequest.deliveryPerson = deliveryPersonId;
  equipmentRequest.delivery.scheduledDate = scheduledDeliveryTime;
  equipmentRequest.updateStatus('preparing', req.user.id, 'Delivery person assigned');
  await equipmentRequest.save();

  // Create delivery tracking
  const deliveryTracking = await DeliveryTracking.create({
    equipmentRequest: equipmentRequest._id,
    deliveryPerson: deliveryPersonId,
    scheduledDeliveryTime: new Date(scheduledDeliveryTime),
    status: 'assigned',
    specialInstructions,
    route: {
      destination: {
        address: `${equipmentRequest.deliveryAddress.street}, ${equipmentRequest.deliveryAddress.city}`,
        coordinates: equipmentRequest.deliveryAddress.coordinates || {},
      },
    },
  });

  ResponseHandler.success(res, 'Delivery person assigned successfully', {
    equipmentRequest,
    deliveryTracking,
  });
});

// @desc    Update delivery status and tracking
// @route   PUT /api/equipment/delivery/:requestId/status
// @access  Private (Alamgir/Delivery Person)
exports.updateDeliveryStatus = catchAsync(async (req, res, next) => {
  const { status, location, notes } = req.body;
  const requestId = req.params.requestId;

  const deliveryTracking = await DeliveryTracking.findOne({ equipmentRequest: requestId });

  if (!deliveryTracking) {
    return next(new AppError('Delivery tracking not found', 404));
  }

  // Update delivery status
  deliveryTracking.updateDeliveryStatus(status, notes, location);

  if (location && location.latitude && location.longitude) {
    deliveryTracking.updateLocation(location.latitude, location.longitude, location.address);
  }

  // Update actual times based on status
  if (status === 'picked_up' && !deliveryTracking.actualPickupTime) {
    deliveryTracking.actualPickupTime = new Date();
  }

  if (status === 'delivered' && !deliveryTracking.actualDeliveryTime) {
    deliveryTracking.actualDeliveryTime = new Date();

    // Update equipment request status
    const equipmentRequest = await EquipmentRequest.findById(requestId);
    if (equipmentRequest) {
      equipmentRequest.delivery.actualDeliveryDate = new Date();
      equipmentRequest.updateStatus('delivered', req.user.id, 'Equipment delivered successfully');
      await equipmentRequest.save();

      // Update equipment inventory
      const equipment = await Equipment.findById(equipmentRequest.equipment);
      if (equipment) {
        equipment.inventory.inUseUnits += equipmentRequest.quantity;
        equipment.totalRentals += equipmentRequest.quantity;
        await equipment.save();
      }
    }
  }

  await deliveryTracking.save();

  ResponseHandler.success(res, 'Delivery status updated successfully', { deliveryTracking });
});

// @desc    Process equipment return
// @route   PUT /api/equipment/requests/:id/return
// @access  Private (Patient/Alamgir)
exports.returnEquipment = catchAsync(async (req, res, next) => {
  const { condition, notes, photos, actualReturnDate } = req.body;

  const equipmentRequest = await EquipmentRequest.findById(req.params.id);

  if (!equipmentRequest) {
    return next(new AppError('Equipment request not found', 404));
  }

  if (equipmentRequest.status !== 'delivered' && equipmentRequest.status !== 'in_use') {
    return next(new AppError('Equipment must be delivered before it can be returned', 400));
  }

  // Update return information
  equipmentRequest.return = {
    actualReturnDate: actualReturnDate || new Date(),
    condition,
    notes,
    photos: photos || [],
  };

  // Calculate late fee if applicable
  const returnDate = new Date(actualReturnDate || new Date());
  const expectedEndDate = new Date(equipmentRequest.rentalPeriod.endDate);

  if (returnDate > expectedEndDate) {
    const daysLate = Math.ceil((returnDate - expectedEndDate) / (1000 * 60 * 60 * 24));
    const equipment = await Equipment.findById(equipmentRequest.equipment);
    const dailyRate = equipment.rentalTerms.dailyRate;
    equipmentRequest.pricing.lateFee = daysLate * dailyRate * equipmentRequest.quantity * 1.5; // 1.5x daily rate for late fee
    equipmentRequest.pricing.totalAmount += equipmentRequest.pricing.lateFee;
  }

  // Calculate damage fee if applicable
  if (condition === 'Damaged') {
    equipmentRequest.pricing.damageFee = 100; // Fixed damage assessment fee, can be adjusted
    equipmentRequest.pricing.totalAmount += equipmentRequest.pricing.damageFee;
  }

  equipmentRequest.updateStatus('returned', req.user.id, 'Equipment returned');
  await equipmentRequest.save();

  // Update equipment inventory
  const equipment = await Equipment.findById(equipmentRequest.equipment);
  if (equipment) {
    equipment.inventory.inUseUnits -= equipmentRequest.quantity;

    if (condition === 'Excellent' || condition === 'Good') {
      equipment.inventory.availableUnits += equipmentRequest.quantity;
    } else if (condition === 'Fair' || condition === 'Damaged') {
      equipment.inventory.maintenanceUnits += equipmentRequest.quantity;
    }

    // Update equipment condition if needed
    if (condition === 'Damaged') {
      equipment.condition = 'Needs Maintenance';
    }

    await equipment.save();
  }

  ResponseHandler.success(res, 'Equipment return processed successfully', { equipmentRequest });
});

// @desc    Schedule equipment maintenance
// @route   POST /api/equipment/maintenance
// @access  Private (Alamgir)
exports.scheduleMaintenance = catchAsync(async (req, res, next) => {
  const {
    equipmentId,
    maintenanceType,
    scheduledDate,
    description,
    priority,
    isRecurring,
    recurrencePattern,
  } = req.body;

  const equipment = await Equipment.findById(equipmentId);

  if (!equipment) {
    return next(new AppError('Equipment not found', 404));
  }

  const maintenanceLog = await MaintenanceLog.create({
    equipment: equipmentId,
    maintenanceType,
    scheduledDate: new Date(scheduledDate),
    description,
    priority: priority || 'Medium',
    isRecurring: isRecurring || false,
    recurrencePattern: recurrencePattern || {},
    status: 'scheduled',
  });

  ResponseHandler.success(res, 'Maintenance scheduled successfully', { maintenanceLog });
});

// @desc    Get equipment maintenance history
// @route   GET /api/equipment/:equipmentId/maintenance
// @access  Private (Alamgir)
exports.getMaintenanceHistory = catchAsync(async (req, res, next) => {
  const { equipmentId } = req.params;

  const maintenanceLogs = await MaintenanceLog.find({ equipment: equipmentId })
    .sort({ scheduledDate: -1 });

  ResponseHandler.success(res, 'Maintenance history retrieved successfully', { maintenanceLogs });
});

// @desc    Doctor approves equipment request
// @route   PUT /api/equipment/requests/:id/doctor-approve
// @access  Private (Doctor)
exports.doctorApproveRequest = catchAsync(async (req, res, next) => {
  const { id } = req.params;
  const { approved, notes, rejectionReason } = req.body;
  const doctorId = req.user.id;

  const request = await EquipmentRequest.findById(id);

  if (!request) {
    return next(new AppError('Equipment request not found', 404));
  }

  if (request.status !== 'pending_doctor_approval') {
    return next(new AppError('Request is not pending doctor approval', 400));
  }

  // Update doctor approval
  request.doctorApproval = {
    approvedBy: doctorId,
    approvedAt: new Date(),
    notes,
    rejected: !approved,
    rejectionReason: approved ? null : rejectionReason,
  };

  // Update status
  const newStatus = approved ? 'pending_alamgir' : 'doctor_rejected';
  request.updateStatus(newStatus, doctorId, notes);

  // Add to delivery timeline
  request.deliveryTimeline.push({
    status: newStatus,
    timestamp: new Date(),
    notes: approved ? `Doctor approved request` : `Doctor rejected: ${rejectionReason}`,
    updatedBy: doctorId,
  });

  await request.save();

  ResponseHandler.success(res, approved ? 'Request approved by doctor' : 'Request rejected by doctor', { request });
});

// @desc    Get doctor's pending equipment approval requests
// @route   GET /api/equipment/requests/doctor-pending
// @access  Private (Doctor)
exports.getDoctorPendingRequests = catchAsync(async (req, res, next) => {
  const doctorId = req.user.id;

  const requests = await EquipmentRequest.findDoctorPendingRequests(doctorId);

  ResponseHandler.success(res, 'Doctor pending requests retrieved successfully', { requests });
});

// @desc    Alamgir approves/rejects equipment request
// @route   PUT /api/equipment/requests/:id/alamgir-approve
// @access  Private (Alamgir)
exports.alamgirApproveRequest = catchAsync(async (req, res, next) => {
  const { id } = req.params;
  const { approved, notes, rejectionReason } = req.body;
  const alamgirId = req.user.id;

  const request = await EquipmentRequest.findById(id);

  if (!request) {
    return next(new AppError('Equipment request not found', 404));
  }

  if (request.status !== 'pending_alamgir') {
    return next(new AppError('Request is not pending Alamgir approval', 400));
  }

  // Update Alamgir approval
  request.alamgirApproval = {
    approvedBy: alamgirId,
    approvedAt: new Date(),
    notes,
    rejected: !approved,
    rejectionReason: approved ? null : rejectionReason,
  };

  // Update status
  const newStatus = approved ? 'in_process' : 'alamgir_rejected';
  request.updateStatus(newStatus, alamgirId, notes);

  // Add to delivery timeline
  request.deliveryTimeline.push({
    status: newStatus,
    timestamp: new Date(),
    notes: approved ? `Alamgir approved request` : `Alamgir rejected: ${rejectionReason}`,
    updatedBy: alamgirId,
  });

  // If rejected, restore equipment inventory
  if (!approved) {
    const equipment = await Equipment.findById(request.equipment);
    if (equipment) {
      equipment.inventory.availableUnits += request.quantity;
      await equipment.save();
    }
  }

  await request.save();

  ResponseHandler.success(res, approved ? 'Request approved by Alamgir' : 'Request rejected by Alamgir', { request });
});

// @desc    Get Alamgir's pending equipment approval requests
// @route   GET /api/equipment/requests/alamgir-pending
// @access  Private (Alamgir)
exports.getAlamgirPendingRequests = catchAsync(async (req, res, next) => {
  const requests = await EquipmentRequest.findAlamgirPendingRequests();

  ResponseHandler.success(res, 'Alamgir pending requests retrieved successfully', { requests });
});

// @desc    Update delivery status
// @route   PUT /api/equipment/requests/:id/delivery-status
// @access  Private (Alamgir)
exports.updateDeliveryTimeline = catchAsync(async (req, res, next) => {
  const { id } = req.params;
  const { status, notes } = req.body;
  const userId = req.user.id;

  const request = await EquipmentRequest.findById(id);

  if (!request) {
    return next(new AppError('Equipment request not found', 404));
  }

  // Update status
  request.updateStatus(status, userId, notes);

  // Add to delivery timeline
  request.deliveryTimeline.push({
    status,
    timestamp: new Date(),
    notes,
    updatedBy: userId,
  });

  // If status is delivered, update delivery info
  if (status === 'delivered') {
    request.delivery.actualDeliveryDate = new Date();
  }

  await request.save();

  ResponseHandler.success(res, 'Delivery status updated successfully', { request });
});

// @desc    Get Alamgir dashboard statistics
// @route   GET /api/equipment/alamgir/dashboard
// @access  Private (Alamgir)
exports.getAlamgirDashboard = catchAsync(async (req, res, next) => {
  // Pending requests count - requests pending Alamgir approval
  const pendingRequests = await EquipmentRequest.countDocuments({ 
    status: 'pending_alamgir' 
  });

  // Active deliveries count - requests in process or dispatched
  const activeDeliveries = await EquipmentRequest.countDocuments({
    status: { $in: ['in_process', 'dispatched'] },
  });

  // Total equipment
  const totalEquipment = await Equipment.countDocuments({ isActive: true });
  
  // Available equipment - total available units
  const availableEquipment = await Equipment.aggregate([
    { $match: { isActive: true } },
    { $group: { _id: null, totalAvailable: { $sum: '$inventory.availableUnits' } } }
  ]);
  const availableUnits = availableEquipment[0]?.totalAvailable || 0;

  // Low stock equipment
  const lowStockEquipment = await Equipment.find({
    isActive: true,
    $expr: { $lte: ['$inventory.availableUnits', '$lowStockAlert'] },
  }).select('name category inventory lowStockAlert');

  // Upcoming maintenance
  const upcomingMaintenance = await MaintenanceLog.findUpcomingMaintenance(7);

  // Overdue maintenance
  const overdueMaintenance = await MaintenanceLog.findOverdueMaintenance();

  // Revenue statistics (from completed requests)
  const revenueStats = await EquipmentRequest.aggregate([
    { $match: { status: { $in: ['delivered', 'in_use', 'returned'] } } },
    {
      $group: {
        _id: null,
        totalRevenue: { $sum: '$pricing.totalAmount' },
        totalRequests: { $sum: 1 },
      },
    },
  ]);

  ResponseHandler.success(res, 'Alamgir dashboard statistics retrieved successfully', {
    stats: {
      pendingRequests,
      activeDeliveries,
      totalEquipment,
      availableEquipment: availableUnits,
      lowStockCount: lowStockEquipment.length,
      lowStockItems: lowStockEquipment.length, // Add this field
      upcomingMaintenanceCount: upcomingMaintenance.length,
      overdueMaintenanceCount: overdueMaintenance.length,
      revenue: revenueStats[0] || { totalRevenue: 0, totalRequests: 0 },
    },
    lowStockEquipment,
    upcomingMaintenance: upcomingMaintenance.slice(0, 5), // Top 5
    overdueMaintenance: overdueMaintenance.slice(0, 5), // Top 5
  });
});

