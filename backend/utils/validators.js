const validator = require('validator');

/**
 * Common validation utilities
 */

const validateEmail = (email) => {
  return validator.isEmail(email);
};

const validatePhone = (phone) => {
  // Basic phone validation - can be enhanced based on requirements
  return validator.isMobilePhone(phone, 'any', { strictMode: false });
};

const validatePassword = (password) => {
  // Password must be at least 8 characters with at least one uppercase, lowercase, number
  const minLength = 8;
  const hasUpperCase = /[A-Z]/.test(password);
  const hasLowerCase = /[a-z]/.test(password);
  const hasNumber = /\d/.test(password);
  
  return {
    isValid: password.length >= minLength && hasUpperCase && hasLowerCase && hasNumber,
    message: 'Password must be at least 8 characters with uppercase, lowercase, and number'
  };
};

const sanitizeInput = (input) => {
  if (typeof input === 'string') {
    return validator.escape(input.trim());
  }
  return input;
};

module.exports = {
  validateEmail,
  validatePhone,
  validatePassword,
  sanitizeInput
};

