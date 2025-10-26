# 🧪 TESTING GUIDE: DOCTOR DASHBOARD SYSTEM

## ✅ BACKEND STATUS
- **Status**: Running ✅
- **URL**: http://localhost:5000
- **Health Check**: http://localhost:5000/api/health

## 🚀 START FRONTEND

Open a new terminal and run:

```bash
cd C:\Deepseek\MediConnect\frontend
flutter run -d chrome --web-port=3000
```

Wait for Flutter to compile and launch Chrome browser at `http://localhost:3000`

---

## 📋 TESTING CHECKLIST

### 1️⃣ **DOCTOR REGISTRATION (If you don't have a doctor account)**

1. Go to `http://localhost:3000`
2. Click on **"Doctor"** role card
3. Click **"Register"** button
4. Fill in the registration form:
   - First Name: `John`
   - Last Name: `Smith`
   - Email: `dr.john.smith@mediconnect.com`
   - Phone: `+1234567890`
   - Password: `Doctor123!`
   - Specialization: `Cardiologist`
   - License Number: `MD12345`
   - Qualifications: `MBBS, MD Cardiology`
   - Experience: `10`
   - Online Consultation Fee: `50`
   - Home Visit Fee: `150`
5. Click **"Register"** button
6. Should see success message

### 2️⃣ **DOCTOR LOGIN & DASHBOARD REDIRECT**

1. Go back to home page
2. Click on **"Doctor"** role card
3. Click **"Login"** button
4. Enter credentials:
   - Email: `dr.john.smith@mediconnect.com`
   - Password: `Doctor123!`
5. Click **"Login"**
6. **Expected Result**: 
   - ✅ Should redirect to Doctor Dashboard
   - ✅ Should see welcome message with doctor's name
   - ✅ Should see stats grid (appointments, patients, earnings, rating)

### 3️⃣ **DASHBOARD FEATURES TEST**

#### Stats Grid
- [ ] Today's Appointments count displays
- [ ] Total Patients count displays
- [ ] Monthly Earnings displays
- [ ] Average Rating displays

#### Today's Schedule
- [ ] If no appointments: Shows "No Appointments Today"
- [ ] If appointments exist: Shows appointment cards

#### Quick Actions
- [ ] Click **"Manage Schedule"** → Goes to Availability Screen
- [ ] Click **"Appointments"** → Goes to Appointment Management
- [ ] Click **"Earnings"** → Goes to Earnings Screen
- [ ] Click **"Prescriptions"** → Shows "Coming soon" message

### 4️⃣ **APPOINTMENT MANAGEMENT SCREEN TEST**

1. Click **"Appointments"** from Quick Actions OR navigation menu
2. **Expected Result**:
   - ✅ Should see tabs: Today, Upcoming, Completed, Cancelled
   - ✅ Should see search bar

#### Test Tabs
- [ ] Click **"Today"** tab → Shows today's appointments
- [ ] Click **"Upcoming"** tab → Shows future appointments
- [ ] Click **"Completed"** tab → Shows past completed appointments
- [ ] Click **"Cancelled"** tab → Shows cancelled appointments

#### Test Search
- [ ] Type patient name in search bar
- [ ] Should filter appointments by patient name

#### Test Actions (if appointments exist)
- [ ] **Pending Appointment**: Should show "Confirm" and "Cancel" buttons
- [ ] **Confirmed Appointment**: Should show "Start" and "View Patient" buttons
- [ ] **In Progress**: Should show "Complete Consultation" button

### 5️⃣ **EARNINGS SCREEN TEST**

1. Go back to Dashboard (click back button)
2. Click **"Earnings"** from Quick Actions
3. **Expected Result**:
   - ✅ Should see period selector (Week, Month, Year)
   - ✅ Should see stats cards

#### Test Period Selector
- [ ] Click **"Week"** → Should update earnings data
- [ ] Click **"Month"** → Should update earnings data
- [ ] Click **"Year"** → Should update earnings data

#### Earnings Display
- [ ] Total Earnings displays
- [ ] Total Consultations count displays
- [ ] Average Fee displays
- [ ] Earnings by Type section shows (Online vs Home visits)
- [ ] Recent Completed Consultations list displays

### 6️⃣ **AVAILABILITY SCREEN TEST**

1. Go back to Dashboard
2. Click **"Manage Schedule"** from Quick Actions
3. **Expected Result**:
   - ✅ Should see weekly schedule (Monday - Sunday)
   - ✅ Each day has an "Add" button

#### Test Adding Time Slots
- [ ] Click **"+"** button on Monday
- [ ] Dialog opens with Start Time and End Time pickers
- [ ] Select Start Time (e.g., 9:00 AM)
- [ ] Select End Time (e.g., 5:00 PM)
- [ ] Click **"Add"**
- [ ] Time slot appears as a chip under Monday

#### Test Removing Time Slots
- [ ] Click **"X"** on any time slot chip
- [ ] Time slot should be removed

#### Test Saving Availability
- [ ] Add time slots for multiple days
- [ ] Click **"Save"** icon in app bar
- [ ] Should see success message
- [ ] Should navigate back to dashboard

### 7️⃣ **NAVIGATION & UX TEST**

#### App Bar
- [ ] All screens show proper title
- [ ] Back button works correctly
- [ ] Profile menu button exists (top-right)
- [ ] Logout option in menu

#### Loading States
- [ ] Loading indicators show during API calls
- [ ] Screens don't freeze during data fetch

#### Error Handling
- [ ] Error messages display when API fails
- [ ] Error messages are clear and helpful

#### Responsive Design
- [ ] Layout looks good on full screen
- [ ] Try resizing browser window → Should remain usable

### 8️⃣ **LOGOUT TEST**

1. Click profile menu (top-right)
2. Click **"Logout"**
3. Confirm logout
4. **Expected Result**:
   - ✅ Should redirect to role selection screen
   - ✅ Should clear doctor session

---

## 🐛 KNOWN ISSUES

1. **No Real Appointments**: If you just registered as a doctor, you won't have any appointments yet. You'll need to:
   - Register as a patient
   - Book an appointment with your doctor
   - Then test appointment management features

2. **Earnings Show Zero**: If no completed appointments, earnings will be $0

3. **Prescriptions Not Implemented**: This is a complex feature planned for Phase 5

---

## 📊 API ENDPOINTS BEING TESTED

### Doctor Dashboard APIs
- `GET /api/doctor/dashboard-stats` → Dashboard statistics
- `GET /api/doctor/appointments` → All appointments
- `GET /api/doctor/earnings?period=month` → Earnings data
- `POST /api/doctor/availability` → Save availability
- `PUT /api/doctor/appointments/:id/status` → Update appointment status

---

## ✅ SUCCESS CRITERIA

The Doctor Dashboard is working correctly if:

1. ✅ Doctor login redirects to dashboard
2. ✅ Dashboard loads without errors
3. ✅ All navigation works (Dashboard ↔ Appointments ↔ Earnings ↔ Availability)
4. ✅ Stats display correctly (even if zero)
5. ✅ Can add/remove availability time slots
6. ✅ Can save availability settings
7. ✅ Search and filters work on appointments screen
8. ✅ Period selector works on earnings screen
9. ✅ Logout works properly

---

## 🆘 TROUBLESHOOTING

### Frontend Not Loading
```bash
# Stop Flutter
# Press 'q' in terminal

# Restart
flutter run -d chrome --web-port=3000
```

### Backend Issues
```bash
# Check backend logs
# Look at the terminal where backend is running

# Restart backend
# Kill process on port 5000
Get-NetTCPConnection -LocalPort 5000 | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }

# Start again
cd C:\Deepseek\MediConnect\backend
npm start
```

### Database Issues
- Ensure MongoDB connection string is in `.env` file
- Check MongoDB Atlas cluster is running

---

## 🎯 NEXT STEPS AFTER TESTING

Once testing is complete and everything works:

### Phase 5 Options:
1. **Prescription Management System** (High Priority)
2. **Video Consultation Integration**
3. **Real-time Notifications**
4. **Payment Integration**
5. **Admin Dashboard**

---

**Happy Testing!** 🎉

Report any issues you find and we'll fix them together!

