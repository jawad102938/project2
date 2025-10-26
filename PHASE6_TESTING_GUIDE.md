# 🧪 PHASE 6: CONSULTATION SYSTEM - TESTING GUIDE

## 📋 **COMPREHENSIVE TESTING CHECKLIST**

---

## ✅ **PRE-TESTING SETUP**

### **1. Install Required Packages**

**Frontend - Socket.io Client:**
```bash
cd frontend
flutter pub add socket_io_client
```

After installation, uncomment Socket.io code in:
- `frontend/lib/services/socket_service.dart`

**Frontend - WebRTC (Optional for video):**
```bash
flutter pub add flutter_webrtc
```

### **2. Start Backend Server**
```bash
cd backend
npm start
```

**Expected Output:**
```
🚀 Mediconnect server running on port 5000
📍 Health check: http://localhost:5000/api/health
🌍 Environment: development
🔌 Socket.io enabled for real-time consultations
✅ MongoDB Connected: [your-cluster]
```

### **3. Start Frontend**
```bash
cd frontend
flutter run -d chrome --web-port=3000
```

---

## 🧪 **BACKEND API TESTING**

### **Test with Postman or curl**

#### **1. Health Check**
```bash
GET http://localhost:5000/api/health
```

**Expected Response:**
```json
{
  "status": "success",
  "message": "Mediconnect API is running"
}
```

#### **2. Start Consultation** (Requires JWT token)
```bash
POST http://localhost:5000/api/consultations/start
Headers: {
  "Authorization": "Bearer YOUR_JWT_TOKEN",
  "Content-Type": "application/json"
}
Body: {
  "appointmentId": "YOUR_APPOINTMENT_ID"
}
```

**Expected Response:**
```json
{
  "success": true,
  "message": "Consultation session started",
  "data": {
    "session": {
      "sessionId": "...",
      "roomId": "...",
      "status": "active",
      ...
    }
  }
}
```

#### **3. Join Consultation**
```bash
POST http://localhost:5000/api/consultations/:sessionId/join
Headers: {
  "Authorization": "Bearer YOUR_JWT_TOKEN"
}
```

#### **4. Send Message**
```bash
POST http://localhost:5000/api/consultations/:sessionId/messages
Headers: {
  "Authorization": "Bearer YOUR_JWT_TOKEN",
  "Content-Type": "application/json"
}
Body: {
  "content": "Hello, doctor!",
  "messageType": "text"
}
```

#### **5. Get Messages**
```bash
GET http://localhost:5000/api/consultations/:sessionId/messages?limit=50
Headers: {
  "Authorization": "Bearer YOUR_JWT_TOKEN"
}
```

#### **6. End Consultation**
```bash
POST http://localhost:5000/api/consultations/:sessionId/end
Headers: {
  "Authorization": "Bearer YOUR_JWT_TOKEN",
  "Content-Type": "application/json"
}
Body: {
  "notes": "Patient is improving",
  "summary": "Follow-up in 2 weeks",
  "followUpRequired": true
}
```

---

## 🔌 **SOCKET.IO TESTING**

### **Test with Socket.io Client**

Create a test file `test-socket.js`:

```javascript
const io = require('socket.io-client');

const socket = io('http://localhost:5000', {
  transports: ['websocket'],
  extraHeaders: {
    'Authorization': 'Bearer YOUR_JWT_TOKEN'
  }
});

socket.on('connect', () => {
  console.log('✅ Connected to Socket.io');
  
  // Join consultation
  socket.emit('join-consultation', {
    sessionId: 'YOUR_SESSION_ID',
    userId: 'YOUR_USER_ID',
    userRole: 'doctor'
  });
});

socket.on('joined-consultation', (data) => {
  console.log('✅ Joined consultation:', data);
});

socket.on('user-joined', (data) => {
  console.log('👤 User joined:', data);
});

socket.on('new-message', (data) => {
  console.log('💬 New message:', data);
});

socket.on('disconnect', () => {
  console.log('❌ Disconnected');
});
```

Run with:
```bash
node test-socket.js
```

---

## 🎨 **FRONTEND UI TESTING**

### **1. Navigation Test**

**Test Consultation History:**
```
1. Login as patient or doctor
2. Navigate to: http://localhost:3000/#/consultation-history
3. Verify screen loads
4. Check empty state display
```

**Expected:** Empty state with "No Consultation History" message

### **2. Consultation Lobby Screen**

**Manual Test:**
```dart
// Navigate manually in app or create test appointment
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ConsultationLobbyScreen(
      appointment: testAppointment,
    ),
  ),
);
```

**Test Checklist:**
- [ ] Appointment details display correctly
- [ ] Countdown timer shows time until appointment
- [ ] Connection test panel displays
- [ ] Guidelines checklist renders
- [ ] Join button is disabled until appointment time
- [ ] Emergency contact section displays

### **3. Video Consultation Screen**

**Navigate to:**
```
VideoConsultationScreen(sessionId: 'test-session-id')
```

**Test Checklist:**
- [ ] Full-screen video interface loads
- [ ] Local video preview (PiP) displays
- [ ] Control buttons render:
  - [ ] Mute/Unmute
  - [ ] Video on/off
  - [ ] Switch camera
  - [ ] End call
- [ ] Call duration timer increments
- [ ] Connection quality indicator displays
- [ ] End call dialog appears on button click
- [ ] Toggle buttons work (audio/video)

### **4. Chat Consultation Screen**

**Navigate to:**
```
ChatConsultationScreen(sessionId: 'test-session-id')
```

**Test Checklist:**
- [ ] Message list displays
- [ ] Empty state shows when no messages
- [ ] Message input field works
- [ ] Send button enables when text entered
- [ ] Attachment button displays
- [ ] Session info dialog opens
- [ ] End consultation dialog works
- [ ] Messages display in correct bubbles (sender/receiver)

### **5. State Management Test**

**Test ConsultationProvider:**

```dart
// In your test
final provider = ConsultationProvider();

// Test initialization
await provider.initializeConsultation(appointmentId: 'test-id');
expect(provider.activeSession, isNotNull);
expect(provider.isInSession, isTrue);

// Test sending message
await provider.sendMessage(content: 'Test message');
expect(provider.messages.length, greaterThan(0));

// Test media toggles
await provider.toggleAudio();
expect(provider.localAudioEnabled, isFalse);

await provider.toggleVideo();
expect(provider.localVideoEnabled, isFalse);

// Test ending consultation
await provider.endConsultation();
expect(provider.isInSession, isFalse);
```

---

## 🔍 **INTEGRATION TESTING**

### **End-to-End Consultation Flow**

#### **Test Scenario: Complete Video Consultation**

**Steps:**
1. **Setup:**
   - Have two browsers open (Doctor and Patient)
   - Both users logged in
   - Appointment created and confirmed

2. **Start Consultation (Doctor):**
   - [ ] Doctor navigates to appointment
   - [ ] Clicks "Start Consultation" button
   - [ ] ConsultationLobbyScreen opens
   - [ ] Join button enabled (if appointment time)
   - [ ] Click "Join Consultation"
   - [ ] VideoConsultationScreen opens
   - [ ] Local video preview appears
   - [ ] Call duration timer starts

3. **Join Consultation (Patient):**
   - [ ] Patient receives notification (future feature)
   - [ ] Patient navigates to appointment
   - [ ] Clicks "Join Consultation"
   - [ ] VideoConsultationScreen opens
   - [ ] Remote video appears for doctor
   - [ ] Local video preview appears

4. **During Consultation:**
   - [ ] Toggle audio works for both parties
   - [ ] Toggle video works for both parties
   - [ ] Connection quality updates
   - [ ] Call duration increments
   - [ ] Both parties can see each other (when WebRTC implemented)

5. **End Consultation:**
   - [ ] Doctor clicks "End Call"
   - [ ] Confirmation dialog appears
   - [ ] Click "End Call"
   - [ ] Session ends
   - [ ] Both parties redirected
   - [ ] Success message shows

6. **Verify History:**
   - [ ] Navigate to Consultation History
   - [ ] Session appears in list
   - [ ] Click session card
   - [ ] Details modal opens
   - [ ] Duration, notes, summary display

#### **Test Scenario: Chat Consultation**

**Steps:**
1. **Start Chat Session:**
   - [ ] Doctor starts consultation
   - [ ] ChatConsultationScreen opens
   - [ ] Empty state displays

2. **Send Messages:**
   - [ ] Doctor types message
   - [ ] Click send
   - [ ] Message appears in chat
   - [ ] Message bubble styled correctly
   - [ ] Timestamp displays

3. **Receive Messages:**
   - [ ] Patient sends message
   - [ ] Message received via Socket.io
   - [ ] Message appears in real-time
   - [ ] Read receipt updates

4. **End Session:**
   - [ ] Doctor ends consultation
   - [ ] Messages saved
   - [ ] History updated

---

## 🐛 **ERROR TESTING**

### **Test Error Scenarios:**

1. **Network Errors:**
   - [ ] Disconnect internet
   - [ ] Verify error messages
   - [ ] Reconnection handling

2. **Invalid Session:**
   - [ ] Try joining non-existent session
   - [ ] Verify error handling
   - [ ] User-friendly error message

3. **Unauthorized Access:**
   - [ ] Try accessing without login
   - [ ] Verify redirect to login
   - [ ] Try accessing other user's session

4. **Socket.io Disconnection:**
   - [ ] Kill Socket.io connection
   - [ ] Verify reconnection attempt
   - [ ] Status updates correctly

---

## 📊 **PERFORMANCE TESTING**

### **Load Testing:**

1. **Multiple Concurrent Sessions:**
   - Create 10 simultaneous consultations
   - Monitor server CPU/memory
   - Check response times

2. **Message Throughput:**
   - Send 100 messages rapidly
   - Verify all delivered
   - Check order maintained

3. **Connection Quality:**
   - Simulate poor network
   - Verify quality indicators update
   - Test automatic reconnection

---

## ✅ **ACCEPTANCE CRITERIA**

### **Backend:**
- [ ] All 13 API endpoints work
- [ ] Socket.io connects successfully
- [ ] Real-time events delivered
- [ ] Sessions created in database
- [ ] Messages persisted
- [ ] Audit logs created

### **Frontend:**
- [ ] All 4 screens render without errors
- [ ] State management works correctly
- [ ] API calls successful
- [ ] Socket.io events handled
- [ ] Navigation works
- [ ] Error handling functional

### **User Experience:**
- [ ] Professional medical UI
- [ ] Responsive design
- [ ] Loading states shown
- [ ] Error messages clear
- [ ] Smooth transitions
- [ ] Intuitive controls

---

## 🎯 **TESTING STATUS**

**Automated Tests:** 0% (to be implemented)  
**Manual Tests:** Ready to execute  
**Integration Tests:** Ready to execute  
**E2E Tests:** Ready to execute  

---

## 📝 **REPORTING ISSUES**

When reporting issues, include:
1. **Environment:** Browser, OS, versions
2. **Steps to Reproduce:** Exact steps taken
3. **Expected Behavior:** What should happen
4. **Actual Behavior:** What actually happened
5. **Screenshots/Logs:** Visual evidence
6. **Error Messages:** Console errors
7. **Network Logs:** API calls/responses

---

## 🚀 **NEXT AFTER TESTING**

Once testing is complete:
1. ✅ Fix any identified bugs
2. ✅ Optimize performance bottlenecks
3. ✅ Add automated tests
4. ✅ Implement WebRTC for real video
5. ✅ Add screen sharing
6. ✅ Implement recording
7. ✅ Add push notifications
8. ✅ Deploy to production

---

**Ready to test Phase 6!** 🧪

Run through this checklist systematically to ensure everything works correctly.

