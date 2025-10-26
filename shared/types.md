# Shared Types and Utilities

This directory contains shared types, interfaces, and utilities that are used across both frontend and backend.

## Purpose
- Define common data structures
- Ensure consistency between frontend and backend
- Document API contracts and data models

## Usage

### Backend (Node.js)
```javascript
// Will reference these types in JSDoc comments
// Or use TypeScript definitions when applicable
```

### Frontend (Flutter/Dart)
```dart
// Will create corresponding Dart models
// Based on the types defined here
```

## Common Data Models

### User
```json
{
  "id": "string",
  "email": "string",
  "role": "patient | doctor | admin",
  "profile": {
    "firstName": "string",
    "lastName": "string",
    "phone": "string",
    "dateOfBirth": "date",
    "gender": "male | female | other",
    "address": {
      "street": "string",
      "city": "string",
      "state": "string",
      "zipCode": "string",
      "country": "string"
    }
  },
  "createdAt": "date",
  "updatedAt": "date"
}
```

### Appointment
```json
{
  "id": "string",
  "patientId": "string",
  "doctorId": "string",
  "type": "video | audio | chat",
  "status": "pending | confirmed | cancelled | completed | inProgress",
  "scheduledAt": "datetime",
  "duration": "number (minutes)",
  "reason": "string",
  "notes": "string",
  "createdAt": "date",
  "updatedAt": "date"
}
```

### Payment
```json
{
  "id": "string",
  "userId": "string",
  "appointmentId": "string",
  "amount": "number",
  "currency": "string",
  "status": "pending | completed | failed | refunded",
  "paymentMethod": "string",
  "transactionId": "string",
  "createdAt": "date",
  "updatedAt": "date"
}
```

### Consultation
```json
{
  "id": "string",
  "appointmentId": "string",
  "patientId": "string",
  "doctorId": "string",
  "type": "video | audio | chat",
  "status": "scheduled | active | completed | cancelled",
  "startTime": "datetime",
  "endTime": "datetime",
  "recordingUrl": "string",
  "prescription": "object",
  "diagnosis": "string",
  "notes": "string"
}
```

## API Response Format

### Success Response
```json
{
  "success": true,
  "message": "string",
  "data": "any"
}
```

### Error Response
```json
{
  "success": false,
  "error": "string",
  "statusCode": "number"
}
```

### Paginated Response
```json
{
  "success": true,
  "message": "string",
  "data": "array",
  "pagination": {
    "page": "number",
    "limit": "number",
    "total": "number",
    "pages": "number"
  }
}
```

