const dotenv = require('dotenv');
const path = require('path');

// Load environment variables
dotenv.config({ path: path.join(__dirname, '../.env') });

const config = {
  // Server configuration
  port: process.env.PORT || 5000,
  nodeEnv: process.env.NODE_ENV || 'development',
  
  // Database
  mongodbUri: process.env.MONGODB_URI || '',
  
  // JWT
  jwtSecret: process.env.JWT_SECRET || 'your-secret-key-change-in-production',
  jwtExpire: process.env.JWT_EXPIRE || '7d',
  
  // Firebase (optional for now)
  firebaseConfig: process.env.FIREBASE_CONFIG || null,
  
  // Email configuration (optional for now)
  emailHost: process.env.EMAIL_HOST || '',
  emailPort: process.env.EMAIL_PORT || 587,
  emailUser: process.env.EMAIL_USER || '',
  emailPassword: process.env.EMAIL_PASSWORD || '',
  emailFrom: process.env.EMAIL_FROM || 'noreply@mediconnect.com',
  
  // Cloudinary (optional for now)
  cloudinaryName: process.env.CLOUDINARY_NAME || '',
  cloudinaryApiKey: process.env.CLOUDINARY_API_KEY || '',
  cloudinaryApiSecret: process.env.CLOUDINARY_API_SECRET || '',
  
  // Frontend URL
  frontendUrl: process.env.FRONTEND_URL || 'http://localhost:3000',
  
  // API Configuration
  apiPrefix: '/api',
  apiVersion: 'v1'
};

// Validation function
const validateConfig = () => {
  const warnings = [];
  
  if (!config.jwtSecret || config.jwtSecret === 'your-secret-key-change-in-production') {
    warnings.push('JWT_SECRET not configured or using default value');
  }
  
  if (!config.mongodbUri) {
    warnings.push('MONGODB_URI not configured');
  }
  
  if (warnings.length > 0 && config.nodeEnv === 'production') {
    console.error('⚠️  Critical configuration issues:');
    warnings.forEach(warning => console.error(`   - ${warning}`));
    process.exit(1);
  } else if (warnings.length > 0) {
    console.warn('⚠️  Configuration warnings:');
    warnings.forEach(warning => console.warn(`   - ${warning}`));
  }
};

// Run validation
validateConfig();

module.exports = config;

