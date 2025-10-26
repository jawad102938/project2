/**
 * Standard response handler for API responses
 */

class ResponseHandler {
  /**
   * Success response
   */
  static success(res, message, data = null, statusCode = 200) {
    const response = {
      success: true,
      message,
      data
    };
    return res.status(statusCode).json(response);
  }

  /**
   * Error response
   */
  static error(res, message, statusCode = 500, errors = null) {
    const response = {
      success: false,
      message,
      ...(errors && { errors })
    };
    return res.status(statusCode).json(response);
  }

  /**
   * Paginated response
   */
  static paginated(res, message, data, pagination, statusCode = 200) {
    const response = {
      success: true,
      message,
      data,
      pagination: {
        page: pagination.page,
        limit: pagination.limit,
        total: pagination.total,
        pages: Math.ceil(pagination.total / pagination.limit)
      }
    };
    return res.status(statusCode).json(response);
  }
}

module.exports = ResponseHandler;

