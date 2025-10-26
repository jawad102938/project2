const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Patient = require('../models/Patient');
const Doctor = require('../models/Doctor');
const Admin = require('../models/Admin');
const Alamgir = require('../models/Alamgir');
const { AppError } = require('../middleware/errorHandler');
const ResponseHandler = require('../utils/responseHandler');

// Generate JWT token
const generateToken = (userId, role) => {
  return jwt.sign(
    { id: userId, role },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRE || '7d' }
  );
};

/**
 * @desc    Register a new patient
 * @route   POST /api/auth/register/patient
 * @access  Public
 */
exports.registerPatient = async (req, res, next) => {
  try {
    const {
      email,
      password,
      firstName,
      lastName,
      phone,
      dateOfBirth,
      gender,
      bloodGroup,
      address,
      emergencyContact
    } = req.body;

    // Check if user already exists
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return next(new AppError('Email already registered', 400));
    }

    // Create patient
    const patient = await Patient.create({
      email,
      password,
      role: 'patient',
      status: 'active',
      firstName,
      lastName,
      phone,
      dateOfBirth,
      gender,
      bloodGroup,
      address,
      emergencyContact
    });

    // Generate token
    const token = generateToken(patient._id, patient.role);

    // Return response
    ResponseHandler.success(res, 'Patient registered successfully', {
      user: patient.toPublicJSON(),
      token
    }, 201);

  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Register a new doctor
 * @route   POST /api/auth/register/doctor
 * @access  Public
 */
exports.registerDoctor = async (req, res, next) => {
  try {
    const {
      email,
      password,
      firstName,
      lastName,
      phone,
      specialization,
      qualifications,
      licenseNumber,
      experience,
      onlineConsultationFee,
      homeVisitFee,
      bio,
      languages
    } = req.body;

    // Check if user already exists
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return next(new AppError('Email already registered', 400));
    }

    // Check if license number already exists
    const existingLicense = await Doctor.findOne({ licenseNumber });
    if (existingLicense) {
      return next(new AppError('License number already registered', 400));
    }

    // Create doctor with pending status (needs admin approval)
    const doctor = await Doctor.create({
      email,
      password,
      role: 'doctor',
      status: 'pending', // Doctors need approval
      firstName,
      lastName,
      phone,
      specialization,
      qualifications,
      licenseNumber,
      experience,
      onlineConsultationFee,
      homeVisitFee,
      bio,
      languages,
      isVerified: false
    });

    // Generate token
    const token = generateToken(doctor._id, doctor.role);

    // Return response
    ResponseHandler.success(res, 'Doctor registration submitted. Pending admin approval.', {
      user: doctor.toPublicJSON(),
      token
    }, 201);

  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Register a new admin
 * @route   POST /api/auth/register/admin
 * @access  Private (Super Admin only)
 */
exports.registerAdmin = async (req, res, next) => {
  try {
    const {
      email,
      password,
      firstName,
      lastName,
      phone,
      department,
      permissions,
      isSuperAdmin
    } = req.body;

    // Check if user already exists
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return next(new AppError('Email already registered', 400));
    }

    // Create admin
    const admin = await Admin.create({
      email,
      password,
      role: 'admin',
      status: 'active',
      firstName,
      lastName,
      phone,
      department,
      permissions,
      isSuperAdmin: isSuperAdmin || false
    });

    // Generate token
    const token = generateToken(admin._id, admin.role);

    // Return response
    ResponseHandler.success(res, 'Admin registered successfully', {
      user: admin.toPublicJSON(),
      token
    }, 201);

  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Register a new alamgir service provider
 * @route   POST /api/auth/register/alamgir
 * @access  Public
 */
exports.registerAlamgir = async (req, res, next) => {
  try {
    const {
      email,
      password,
      firstName,
      lastName,
      phone,
      companyName,
      businessLicense,
      servicesOffered,
      address,
      operatingHours,
      serviceArea
    } = req.body;

    // Check if user already exists
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return next(new AppError('Email already registered', 400));
    }

    // Check if business license already exists
    const existingLicense = await Alamgir.findOne({ businessLicense });
    if (existingLicense) {
      return next(new AppError('Business license already registered', 400));
    }

    // Create alamgir with pending status
    const alamgir = await Alamgir.create({
      email,
      password,
      role: 'alamgir',
      status: 'pending',
      firstName,
      lastName,
      phone,
      companyName,
      businessLicense,
      servicesOffered,
      address,
      operatingHours,
      serviceArea,
      isVerified: false
    });

    // Generate token
    const token = generateToken(alamgir._id, alamgir.role);

    // Return response
    ResponseHandler.success(res, 'Service provider registration submitted. Pending admin approval.', {
      user: alamgir.toPublicJSON(),
      token
    }, 201);

  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Login user
 * @route   POST /api/auth/login
 * @access  Public
 */
exports.login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    // Validate input
    if (!email || !password) {
      return next(new AppError('Please provide email and password', 400));
    }

    // Find user and include password field
    const user = await User.findOne({ email }).select('+password');

    if (!user) {
      return next(new AppError('Invalid credentials', 401));
    }

    // Check password
    const isPasswordValid = await user.comparePassword(password);
    if (!isPasswordValid) {
      return next(new AppError('Invalid credentials', 401));
    }

    // Check if user is active
    if (user.status === 'suspended') {
      return next(new AppError('Account has been suspended', 403));
    }

    if (user.status === 'inactive') {
      return next(new AppError('Account is inactive', 403));
    }

    if (user.status === 'pending') {
      return next(new AppError('Account is pending approval', 403));
    }

    // Update last login
    user.lastLogin = new Date();
    await user.save();

    // Generate token
    const token = generateToken(user._id, user.role);

    // Get full user details based on role
    let fullUser;
    switch (user.role) {
      case 'patient':
        fullUser = await Patient.findById(user._id);
        break;
      case 'doctor':
        fullUser = await Doctor.findById(user._id);
        break;
      case 'admin':
        fullUser = await Admin.findById(user._id);
        break;
      case 'alamgir':
        fullUser = await Alamgir.findById(user._id);
        break;
      default:
        fullUser = user;
    }

    // Return response
    ResponseHandler.success(res, 'Login successful', {
      user: fullUser.toPublicJSON(),
      token
    });

  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Logout user
 * @route   POST /api/auth/logout
 * @access  Private
 */
exports.logout = async (req, res, next) => {
  try {
    // In a stateless JWT system, logout is handled client-side
    // But we can perform any cleanup here if needed
    
    ResponseHandler.success(res, 'Logout successful', null);

  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get current logged in user
 * @route   GET /api/auth/me
 * @access  Private
 */
exports.getCurrentUser = async (req, res, next) => {
  try {
    // req.user is set by the protect middleware
    const userId = req.user.id;
    const userRole = req.user.role;

    let user;
    switch (userRole) {
      case 'patient':
        user = await Patient.findById(userId);
        break;
      case 'doctor':
        user = await Doctor.findById(userId);
        break;
      case 'admin':
        user = await Admin.findById(userId);
        break;
      case 'alamgir':
        user = await Alamgir.findById(userId);
        break;
      default:
        user = await User.findById(userId);
    }

    if (!user) {
      return next(new AppError('User not found', 404));
    }

    ResponseHandler.success(res, 'User retrieved successfully', {
      user: user.toPublicJSON()
    });

  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Update user password
 * @route   PUT /api/auth/password
 * @access  Private
 */
exports.updatePassword = async (req, res, next) => {
  try {
    const { currentPassword, newPassword } = req.body;

    if (!currentPassword || !newPassword) {
      return next(new AppError('Please provide current and new password', 400));
    }

    if (newPassword.length < 8) {
      return next(new AppError('New password must be at least 8 characters', 400));
    }

    // Get user with password
    const user = await User.findById(req.user.id).select('+password');

    if (!user) {
      return next(new AppError('User not found', 404));
    }

    // Verify current password
    const isPasswordValid = await user.comparePassword(currentPassword);
    if (!isPasswordValid) {
      return next(new AppError('Current password is incorrect', 401));
    }

    // Update password
    user.password = newPassword;
    await user.save();

    ResponseHandler.success(res, 'Password updated successfully', null);

  } catch (error) {
    next(error);
  }
};

