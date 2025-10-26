# Mediconnect Backend API

Node.js/Express backend for the Mediconnect telemedicine platform.

## Quick Start

1. Install dependencies:
```bash
npm install
```

2. Create `.env` file:
```bash
cp .env.example .env
```

3. Update environment variables in `.env`

4. Start development server:
```bash
npm run dev
```

## API Documentation

### Health Check
```
GET /api/health
```
Returns API status and health information.

**Response:**
```json
{
  "status": "success",
  "message": "Mediconnect API is running",
  "timestamp": "2024-01-01T00:00:00.000Z",
  "environment": "development"
}
```

## Project Structure

```
backend/
├── config/           # Configuration files
│   ├── database.js  # MongoDB connection
│   └── environment.js # Environment variables
├── middleware/      # Express middleware
│   ├── auth.js     # Authentication middleware
│   └── errorHandler.js # Error handling
├── utils/          # Utility functions
│   ├── responseHandler.js
│   └── validators.js
├── models/         # Mongoose models (to be added)
├── routes/         # API routes (to be added)
├── controllers/    # Route controllers (to be added)
├── services/       # Business logic (to be added)
├── tests/          # Test files (to be added)
└── server.js       # Application entry point
```

## Available Scripts

- `npm start` - Start production server
- `npm run dev` - Start development server with nodemon
- `npm test` - Run tests
- `npm run test:watch` - Run tests in watch mode

## Dependencies

### Production
- express - Web framework
- mongoose - MongoDB ODM
- cors - Cross-origin resource sharing
- dotenv - Environment variables
- bcryptjs - Password hashing
- jsonwebtoken - JWT authentication
- firebase-admin - Firebase integration
- validator - Input validation
- joi - Schema validation
- nodemailer - Email sending
- multer - File uploads
- cloudinary - Cloud storage
- socket.io - Real-time communication

### Development
- nodemon - Auto-restart server
- jest - Testing framework
- supertest - HTTP testing

## Environment Variables

See `.env.example` for all available configuration options.

### Required Variables
- `PORT` - Server port (default: 5000)
- `NODE_ENV` - Environment (development/production)
- `JWT_SECRET` - Secret key for JWT

### Optional Variables
- `MONGODB_URI` - MongoDB connection string
- `FIREBASE_CONFIG` - Firebase configuration
- `EMAIL_*` - Email service configuration
- `CLOUDINARY_*` - Cloud storage configuration

## Error Handling

The API uses centralized error handling with standard error responses:

```json
{
  "success": false,
  "error": "Error message",
  "statusCode": 400
}
```

## Authentication

JWT-based authentication will be implemented in the next phase.

Endpoints will use the following header:
```
Authorization: Bearer <token>
```

## Testing

Run tests:
```bash
npm test
```

Run tests with coverage:
```bash
npm test -- --coverage
```

## Security

- JWT for authentication
- bcrypt for password hashing
- Input validation with Joi
- Sanitization with validator
- CORS configuration
- Environment variable protection
- Error message sanitization in production

## Coming Soon

- User authentication endpoints
- Appointment management
- Payment processing
- Consultation system
- File upload handling
- Real-time messaging
- Email notifications
- Push notifications

