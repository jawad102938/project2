const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');
const dotenv = require('dotenv');
const connectDB = require('./config/database');
const { errorHandler } = require('./middleware/errorHandler');

// Load environment variables
dotenv.config();

// Initialize Express app
const app = express();
const server = http.createServer(app);

// Initialize Socket.io with CORS
const io = new Server(server, {
  cors: {
    origin: process.env.FRONTEND_URL || 'http://localhost:3000',
    methods: ['GET', 'POST'],
    credentials: true,
  },
});

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Connect to MongoDB
connectDB();

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.status(200).json({
    status: 'success',
    message: 'Mediconnect API is running',
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV || 'development'
  });
});

// Base route
app.get('/', (req, res) => {
  res.json({
    message: 'Welcome to Mediconnect API',
    version: '1.0.0',
    endpoints: {
      health: '/api/health',
      auth: {
        registerPatient: 'POST /api/auth/register/patient',
        registerDoctor: 'POST /api/auth/register/doctor',
        registerAlamgir: 'POST /api/auth/register/alamgir',
        login: 'POST /api/auth/login',
        logout: 'POST /api/auth/logout',
        me: 'GET /api/auth/me'
      },
      appointments: {
        availableDoctors: 'GET /api/appointments/available-doctors',
        doctorAvailability: 'GET /api/appointments/doctors/:id/availability',
        bookAppointment: 'POST /api/appointments/book',
        upcomingAppointments: 'GET /api/appointments/patient/upcoming',
        pastAppointments: 'GET /api/appointments/patient/past',
        cancelAppointment: 'PUT /api/appointments/:id/cancel'
      },
      doctor: {
        dashboardStats: 'GET /api/doctor/dashboard-stats',
        appointments: 'GET /api/doctor/appointments',
        updateStatus: 'PUT /api/doctor/appointments/:id/status',
        earnings: 'GET /api/doctor/earnings',
        setAvailability: 'POST /api/doctor/availability',
        patientHistory: 'GET /api/doctor/patients/:id/medical-history',
        prescriptions: 'GET /api/doctor/prescriptions',
        createPrescription: 'POST /api/doctor/prescriptions'
      },
      payments: {
        initiatePayment: 'POST /api/payments/initiate',
        uploadProof: 'POST /api/payments/upload-proof',
        getStatus: 'GET /api/payments/status/:appointmentId',
        patientHistory: 'GET /api/payments/patient/history',
        adminPending: 'GET /api/payments/admin/pending',
        verifyPayment: 'PUT /api/payments/admin/:paymentId/verify',
        processPayout: 'POST /api/payments/admin/payouts/process',
        doctorPayouts: 'GET /api/payments/doctor/payouts'
      },
      consultations: {
        startSession: 'POST /api/consultations/start',
        joinSession: 'POST /api/consultations/:sessionId/join',
        endSession: 'POST /api/consultations/:sessionId/end',
        getSession: 'GET /api/consultations/:sessionId',
        sendMessage: 'POST /api/consultations/:sessionId/messages',
        getMessages: 'GET /api/consultations/:sessionId/messages',
        webrtcOffer: 'POST /api/consultations/webrtc/offer',
        webrtcAnswer: 'POST /api/consultations/webrtc/answer',
        iceCandidate: 'POST /api/consultations/webrtc/ice-candidate'
      },
      equipment: {
        catalog: 'GET /api/equipment/catalog',
        details: 'GET /api/equipment/:id',
        createRequest: 'POST /api/equipment/requests',
        patientRequests: 'GET /api/equipment/requests/patient',
        alamgirDashboard: 'GET /api/equipment/alamgir/dashboard',
        alamgirRequests: 'GET /api/equipment/requests/alamgir',
        updateStatus: 'PUT /api/equipment/requests/:id/status',
        assignDelivery: 'POST /api/equipment/requests/:id/assign-delivery',
        deliveryStatus: 'PUT /api/equipment/delivery/:requestId/status',
        returnEquipment: 'PUT /api/equipment/requests/:id/return',
        scheduleMaintenance: 'POST /api/equipment/maintenance',
        maintenanceHistory: 'GET /api/equipment/:equipmentId/maintenance'
      }
    }
  });
});

// Routes
const authRoutes = require('./routes/authRoutes');
const appointmentRoutes = require('./routes/appointmentRoutes');
const doctorRoutes = require('./routes/doctorRoutes');
const paymentRoutes = require('./routes/paymentRoutes');
const consultationRoutes = require('./routes/consultationRoutes');
const equipmentRoutes = require('./routes/equipmentRoutes');

app.use('/api/auth', authRoutes);
app.use('/api/appointments', appointmentRoutes);
app.use('/api/doctor', doctorRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/consultations', consultationRoutes);
app.use('/api/equipment', equipmentRoutes);

// Socket.io connection handling
const ConsultationSession = require('./models/ConsultationSession');
const ChatMessage = require('./models/ChatMessage');
const SessionAudit = require('./models/SessionAudit');

// Store active connections
const activeConnections = new Map();

io.on('connection', (socket) => {
  console.log(`✅ Socket connected: ${socket.id}`);

  // Join consultation room
  socket.on('join-consultation', async ({ sessionId, userId, userRole }) => {
    try {
      const session = await ConsultationSession.findOne({ sessionId });
      
      if (!session) {
        socket.emit('error', { message: 'Session not found' });
        return;
      }

      // Join Socket.io room
      socket.join(session.roomId);
      activeConnections.set(socket.id, { sessionId, userId, userRole, roomId: session.roomId });

      console.log(`👤 User ${userId} (${userRole}) joined consultation ${sessionId}`);

      // Notify other participants
      socket.to(session.roomId).emit('user-joined', {
        userId,
        userRole,
        timestamp: new Date(),
      });

      // Create audit log
      await SessionAudit.create({
        session: session._id,
        eventType: 'user_joined',
        user: userId,
        details: { role: userRole },
      });

      socket.emit('joined-consultation', { sessionId, roomId: session.roomId });
    } catch (error) {
      console.error('Error joining consultation:', error);
      socket.emit('error', { message: 'Failed to join consultation' });
    }
  });

  // Handle WebRTC signaling
  socket.on('webrtc-offer', ({ sessionId, offer }) => {
    const connection = activeConnections.get(socket.id);
    if (connection) {
      socket.to(connection.roomId).emit('webrtc-offer', { offer, from: connection.userId });
    }
  });

  socket.on('webrtc-answer', ({ sessionId, answer }) => {
    const connection = activeConnections.get(socket.id);
    if (connection) {
      socket.to(connection.roomId).emit('webrtc-answer', { answer, from: connection.userId });
    }
  });

  socket.on('ice-candidate', ({ sessionId, candidate }) => {
    const connection = activeConnections.get(socket.id);
    if (connection) {
      socket.to(connection.roomId).emit('ice-candidate', { candidate, from: connection.userId });
    }
  });

  // Handle chat messages
  socket.on('send-message', async ({ sessionId, message }) => {
    try {
      const connection = activeConnections.get(socket.id);
      if (!connection) {
        socket.emit('error', { message: 'Not connected to consultation' });
        return;
      }

      // Broadcast message to room
      io.to(connection.roomId).emit('new-message', {
        ...message,
        timestamp: new Date(),
      });
    } catch (error) {
      console.error('Error sending message:', error);
      socket.emit('error', { message: 'Failed to send message' });
    }
  });

  // Handle typing indicators
  socket.on('typing-start', ({ sessionId }) => {
    const connection = activeConnections.get(socket.id);
    if (connection) {
      socket.to(connection.roomId).emit('user-typing', {
        userId: connection.userId,
        userRole: connection.userRole,
      });
    }
  });

  socket.on('typing-stop', ({ sessionId }) => {
    const connection = activeConnections.get(socket.id);
    if (connection) {
      socket.to(connection.roomId).emit('user-stopped-typing', {
        userId: connection.userId,
      });
    }
  });

  // Handle media toggles
  socket.on('toggle-video', ({ sessionId, enabled }) => {
    const connection = activeConnections.get(socket.id);
    if (connection) {
      socket.to(connection.roomId).emit('user-toggled-video', {
        userId: connection.userId,
        enabled,
      });
    }
  });

  socket.on('toggle-audio', ({ sessionId, enabled }) => {
    const connection = activeConnections.get(socket.id);
    if (connection) {
      socket.to(connection.roomId).emit('user-toggled-audio', {
        userId: connection.userId,
        enabled,
      });
    }
  });

  // Handle disconnection
  socket.on('disconnect', async () => {
    const connection = activeConnections.get(socket.id);
    
    if (connection) {
      console.log(`👋 User ${connection.userId} disconnected from consultation ${connection.sessionId}`);

      // Notify other participants
      socket.to(connection.roomId).emit('user-left', {
        userId: connection.userId,
        userRole: connection.userRole,
        timestamp: new Date(),
      });

      // Create audit log
      try {
        const session = await ConsultationSession.findOne({ sessionId: connection.sessionId });
        if (session) {
          await SessionAudit.create({
            session: session._id,
            eventType: 'user_left',
            user: connection.userId,
            details: { role: connection.userRole },
          });
        }
      } catch (error) {
        console.error('Error creating audit log:', error);
      }

      activeConnections.delete(socket.id);
    }

    console.log(`❌ Socket disconnected: ${socket.id}`);
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found'
  });
});

// Error handling middleware (must be last)
app.use(errorHandler);

// Start server
const PORT = process.env.PORT || 5000;
server.listen(PORT, () => {
  console.log(`🚀 Mediconnect server running on port ${PORT}`);
  console.log(`📍 Health check: http://localhost:${PORT}/api/health`);
  console.log(`🌍 Environment: ${process.env.NODE_ENV || 'development'}`);
  console.log(`🔌 Socket.io enabled for real-time consultations`);
});

module.exports = app;

