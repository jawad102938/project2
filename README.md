# Mediconnect - Comprehensive Telemedicine Platform

A full-stack telemedicine platform built with Flutter Web (frontend) and Node.js/Express (backend), providing seamless healthcare services including video consultations, appointment booking, medical equipment services, and more.

## 🚀 Features

### For Patients
- 👤 User registration and authentication
- 📅 Book appointments with doctors
- 💬 Video/audio/chat consultations
- 💊 View prescriptions and medical history
- 💳 Secure payment processing
- 🏥 Medical equipment rental/purchase services

### For Doctors
- 👨‍⚕️ Professional profile management
- 📆 Appointment management
- 🩺 Conduct online consultations
- 📝 Create and manage prescriptions
- 📊 Patient medical records access
- 💰 Track earnings and payments

### For Admins
- 🔧 Platform management
- 👥 User management (patients, doctors)
- 🏥 Medical equipment inventory management
- 📈 Analytics and reporting
- ⚙️ System configuration

## 📁 Project Structure

```
mediconnect-project/
├── backend/                 # Node.js + Express API
│   ├── config/             # Configuration files
│   ├── models/             # Database models
│   ├── routes/             # API routes
│   ├── controllers/        # Route controllers
│   ├── middleware/         # Custom middleware
│   ├── services/           # Business logic
│   ├── utils/              # Utility functions
│   ├── tests/              # Test files
│   └── server.js           # Entry point
├── frontend/               # Flutter web application
│   ├── lib/
│   │   ├── models/         # Data models
│   │   ├── services/       # API services
│   │   ├── providers/      # State management
│   │   ├── screens/        # UI screens
│   │   ├── widgets/        # Reusable widgets
│   │   ├── utils/          # Utilities
│   │   └── main.dart       # Entry point
│   ├── web/                # Web-specific files
│   └── pubspec.yaml        # Dependencies
├── shared/                 # Shared types and utilities
└── README.md
```

## 🛠️ Technology Stack

### Backend
- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: MongoDB with Mongoose ODM
- **Authentication**: JWT (JSON Web Tokens) + bcrypt
- **File Upload**: Multer + Cloudinary
- **Email**: Nodemailer
- **Real-time**: Socket.io
- **Validation**: Joi
- **Testing**: Jest + Supertest

### Frontend
- **Framework**: Flutter Web
- **State Management**: Provider
- **HTTP Client**: http package
- **Local Storage**: shared_preferences
- **UI Notifications**: fluttertoast
- **Date/Time**: intl

## 📦 Installation

### Prerequisites
- Node.js (v16 or higher)
- npm or yarn
- Flutter SDK (v3.0 or higher)
- MongoDB (local or Atlas)

### Backend Setup

1. Navigate to the backend directory:
```bash
cd backend
```

2. Install dependencies:
```bash
npm install
```

3. Create a `.env` file (copy from `.env.example`):
```bash
cp .env.example .env
```

4. Update the `.env` file with your configuration:
```env
PORT=5000
NODE_ENV=development
MONGODB_URI=your_mongodb_connection_string
JWT_SECRET=your_super_secret_key
```

5. Start the development server:
```bash
npm run dev
```

The backend will run on `http://localhost:5000`

### Frontend Setup

1. Navigate to the frontend directory:
```bash
cd frontend
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the web application:
```bash
flutter run -d chrome --web-port=3000
```

The frontend will run on `http://localhost:3000`

## 🧪 Testing

### Backend Tests
```bash
cd backend
npm test
```

### Frontend Tests
```bash
cd frontend
flutter test
```

## 📡 API Endpoints

### Health Check
- `GET /api/health` - Check API status

### Authentication (Coming Soon)
- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User login
- `POST /api/auth/logout` - User logout
- `GET /api/auth/me` - Get current user

### Appointments (Coming Soon)
- `GET /api/appointments` - Get all appointments
- `POST /api/appointments` - Create appointment
- `GET /api/appointments/:id` - Get appointment by ID
- `PUT /api/appointments/:id` - Update appointment
- `DELETE /api/appointments/:id` - Cancel appointment

## 🔐 Environment Variables

### Backend
```env
PORT=5000
NODE_ENV=development
MONGODB_URI=mongodb://localhost:27017/mediconnect
JWT_SECRET=your-secret-key
JWT_EXPIRE=7d
FRONTEND_URL=http://localhost:3000
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USER=your-email@gmail.com
EMAIL_PASSWORD=your-password
CLOUDINARY_NAME=your-cloudinary-name
CLOUDINARY_API_KEY=your-api-key
CLOUDINARY_API_SECRET=your-api-secret
```

## 🚦 Development Roadmap

### Phase 1: Foundation ✅
- [x] Project structure setup
- [x] Backend API initialization
- [x] Flutter web setup
- [x] Basic routing and navigation
- [x] Role selection screen

### Phase 2: Authentication (Next)
- [ ] User registration
- [ ] User login/logout
- [ ] JWT authentication
- [ ] Password reset
- [ ] Email verification

### Phase 3: User Dashboards
- [ ] Patient dashboard
- [ ] Doctor dashboard
- [ ] Admin dashboard

### Phase 4: Appointment System
- [ ] Doctor availability management
- [ ] Appointment booking
- [ ] Appointment notifications
- [ ] Calendar integration

### Phase 5: Consultation System
- [ ] Video call integration
- [ ] Audio call integration
- [ ] Chat messaging
- [ ] Screen sharing

### Phase 6: Payment System
- [ ] Payment gateway integration
- [ ] Payment processing
- [ ] Invoice generation
- [ ] Payment history

### Phase 7: Medical Equipment Services
- [ ] Equipment catalog
- [ ] Equipment rental/purchase
- [ ] Delivery tracking
- [ ] Equipment management

### Phase 8: Additional Features
- [ ] Prescription management
- [ ] Medical records
- [ ] Analytics and reporting
- [ ] Notifications system

## 👥 Contributing

This is a private project. Contributions are welcome by authorized team members only.

## 📄 License

MIT License - See LICENSE file for details

## 📞 Support

For support and queries, contact the development team.

---

**Built with ❤️ by the Mediconnect Team**

