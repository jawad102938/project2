# 🧪 Frontend Testing Steps

## ✅ Prerequisites:
- ✅ Backend running on http://localhost:5000
- ✅ Doctor registered (dr.john.smith@test.com)
- ⚠️ **Doctor MUST be activated in MongoDB (status: "active", isVerified: true)**

---

## 🚀 TEST FLOW:

### **1. Open Frontend:**
```
http://localhost:3000
```

Should see: Mediconnect role selection screen with Patient, Doctor, Admin options

---

### **2. Register as Patient:**

1. Click **"PATIENT"** card
2. In dialog, click **"Register"**
3. Fill the registration form:
   - **Email:** `patient.jane@test.com`
   - **Password:** `Test123!`
   - **First Name:** `Jane`
   - **Last Name:** `Doe`
   - **Phone:** `+1987654321`
   - **Date of Birth:** Select any date (e.g., 1990-01-15)
   - **Gender:** `Female`
   - **Blood Group:** `O+` (optional)
4. Click **"Register"**

**Expected:**
- ✅ "Registration successful" message
- ✅ Automatically redirected to login screen

---

### **3. Login as Patient:**

1. Enter credentials:
   - **Email:** `patient.jane@test.com`
   - **Password:** `Test123!`
2. Click **"Login"**

**Expected:**
- ✅ "Login successful" message
- ✅ Redirected to **Patient Dashboard**

---

### **4. Verify Patient Dashboard:**

**Should see:**
- ✅ Welcome message: "Welcome back, Jane Doe"
- ✅ Patient email displayed
- ✅ Quick stats cards:
  - Upcoming: 0
  - Consultations: 0
  - Prescriptions: 0
- ✅ Quick action cards:
  - Find Doctor 🔍
  - My Appointments 📅
  - Medical Records 📁
  - Prescriptions 💊
- ✅ "No Upcoming Appointments" section with "Find Doctor" button

---

### **5. Search for Doctors:**

1. Click **"Find Doctor"** card (or button)

**Expected:**
- ✅ Doctor search screen opens
- ✅ Search bar at top
- ✅ Filter icon in app bar
- ✅ **Dr. John Smith card appears** (if activated in MongoDB!)

**Dr. John Smith Card Should Show:**
- ✅ Name: Dr. John Smith
- ✅ Specialization: Cardiology
- ✅ Rating: 0.0 (0 reviews)
- ✅ Experience: 8 years
- ✅ Fees: 
  - Online: $100
  - Home: $200
- ✅ Status badge: ACTIVE (green)
- ✅ "View Profile & Book" button

**If doctor doesn't appear:**
- ❌ Check: Doctor activated in MongoDB? (status: "active", isVerified: true)
- ❌ Test API: `Invoke-WebRequest -Uri "http://localhost:5000/api/appointments/available-doctors"`
- ❌ Check backend logs for errors

---

### **6. Test Search Filters:**

1. Click **Filter icon** (top right)
2. Set filters:
   - **Specialization:** `Cardiology`
   - **Maximum Fee:** Drag to `$150`
   - **Minimum Rating:** Leave at `0`
3. Click **"Apply"**

**Expected:**
- ✅ Dr. John Smith still shows (online fee $100 < $150)
- ✅ Active filter chips appear below search bar
- ✅ Can clear individual filters by clicking X on chip

4. Try changing max fee to $50:
   - **Expected:** No doctors found (fee too low)

5. Click **"Clear All"** to reset

---

### **7. View Doctor Profile:**

1. Click on **Dr. John Smith's card**

**Expected:**
- ✅ Doctor profile screen opens
- ✅ Header shows:
  - Doctor avatar
  - Name: Dr. John Smith
  - Specialization: Cardiology
  - Rating badge: 0.0 ⭐
  - Experience badge: 8 Years
- ✅ Three tabs: **About**, **Availability**, **Reviews**

**Check "About" Tab:**
- ✅ Bio section with doctor's description
- ✅ Qualifications:
  - MD from Harvard Medical School (2015)
- ✅ License: MD123456
- ✅ Consultation Fees cards:
  - Online: $100.00
  - Home Visit: $200.00

**Check "Availability" Tab:**
- ⚠️ Shows "No Availability" (time slots not created yet)
- This is EXPECTED - time slot management comes in Phase 4

**Check "Reviews" Tab:**
- ⚠️ Shows "No Reviews Yet"
- This is EXPECTED - review system comes later

---

### **8. Book Appointment Button:**

1. Scroll down to see **"Book Appointment"** button
2. Click it

**Expected:**
- ⚠️ **If no time slots exist:** Booking screen opens but shows "No available dates"
- ✅ **If time slots exist:** Shows booking screen with dates

**To create time slots for testing, see below ⬇️**

---

## 🕒 CREATE TIME SLOTS (FOR BOOKING TEST):

**Since doctor schedule management UI doesn't exist yet (Phase 4), manually create time slots in MongoDB:**

### **Option A: Using MongoDB Atlas (Easy):**

1. Go to https://cloud.mongodb.com
2. Browse Collections → `mediconnect` → `timeslots`
3. Click **"Insert Document"**
4. **Get Doctor ID first:**
   - Go to `users` collection
   - Find `dr.john.smith@test.com`
   - Copy the `_id` value (e.g., `67abcd1234567890efgh1234`)
5. Insert this document (replace `DOCTOR_ID_HERE`):

```json
{
  "doctor": { "$oid": "DOCTOR_ID_HERE" },
  "startTime": { "$date": "2025-01-15T09:00:00.000Z" },
  "endTime": { "$date": "2025-01-15T09:30:00.000Z" },
  "isAvailable": true,
  "isBooked": false,
  "createdAt": { "$date": "2024-12-01T00:00:00.000Z" },
  "updatedAt": { "$date": "2024-12-01T00:00:00.000Z" }
}
```

6. Click **"Insert"**
7. Repeat with different times (use dates in next 7 days):
   - 10:00 - 10:30
   - 11:00 - 11:30
   - 14:00 - 14:30
   - 15:00 - 15:30

**Important:** Use UTC times! If you want 2 PM local, calculate UTC offset.

---

### **Option B: Using PowerShell Script:**

```powershell
# Get doctor ID first
$doctors = (Invoke-WebRequest -Uri "http://localhost:5000/api/appointments/available-doctors" -UseBasicParsing).Content | ConvertFrom-Json
$doctorId = $doctors.data.doctors[0]._id

Write-Host "Doctor ID: $doctorId"

# Note: MongoDB API direct insert would require MongoDB connection string
# Easier to use MongoDB Atlas UI (Option A above)
```

---

## 🎉 AFTER TIME SLOTS ARE CREATED:

### **9. Complete Appointment Booking:**

1. Go back to Doctor Profile
2. Click **"Availability"** tab → Should now show time slots!
3. Click **"Book Appointment"** button

**Booking Screen Should Show:**
- ✅ Doctor info card at top
- ✅ Consultation type selector:
  - Online ($100)
  - Home Visit ($200)
- ✅ Date selector (horizontal scroll with available dates)
- ✅ Time slot selector
- ✅ Notes field (optional)

**Complete Booking:**
1. Select **Online** or **Home Visit**
2. Select a **date** from available dates
3. Select a **time slot**
4. (Optional) Add notes: "Experiencing chest pain"
5. Review **Booking Summary** at bottom
6. Click **"Confirm Booking"**
7. In confirmation dialog, click **"Confirm"**

**Expected:**
- ✅ Loading indicator
- ✅ Success dialog appears
- ✅ Shows appointment ID and details
- ✅ "Go to Dashboard" button

8. Click **"Go to Dashboard"**

**Expected:**
- ✅ Redirected to Patient Dashboard
- ✅ "Upcoming" count shows **1**
- ✅ Appointment card appears in "Upcoming Appointments" section showing:
  - Doctor name and specialization
  - Date and time
  - Consultation type icon
  - Fee amount
  - Status badge: PENDING (orange)

---

## ✅ SUCCESS CRITERIA:

After completing all steps, you should have:
- ✅ Patient registered and logged in
- ✅ Patient dashboard working
- ✅ Doctor visible in search
- ✅ Doctor profile showing all details
- ✅ (Optional) Appointment booked and visible in dashboard

---

## 🐛 TROUBLESHOOTING:

### **Doctor not showing in search:**
1. Check MongoDB: Is doctor `status: "active"` and `isVerified: true`?
2. Test API: `Invoke-WebRequest -Uri "http://localhost:5000/api/appointments/available-doctors"`
3. Check backend logs

### **Frontend blank screen:**
1. Press `R` in Flutter terminal (hot reload)
2. Press `Shift+R` (hot restart)
3. Check browser console (F12) for errors

### **Appointment booking fails:**
1. Check you're logged in (look for patient name in dashboard)
2. Check time slots exist in MongoDB
3. Check time slot is not already booked (`isBooked: false`)
4. Check backend logs for errors

### **Frontend not loading:**
```powershell
cd C:\Deepseek\MediConnect\frontend
flutter run -d chrome --web-port=3000
```

### **Backend not responding:**
```powershell
cd C:\Deepseek\MediConnect\backend
npm start
```

---

## 📊 VERIFICATION CHECKLIST:

- [ ] Backend running on port 5000
- [ ] Frontend running on port 3000
- [ ] MongoDB connected
- [ ] Doctor registered in database
- [ ] Doctor activated (status: "active", isVerified: true)
- [ ] Patient can register
- [ ] Patient can login
- [ ] Patient dashboard displays correctly
- [ ] Doctor appears in search
- [ ] Doctor profile shows all information
- [ ] Filters work in doctor search
- [ ] (Optional) Time slots created
- [ ] (Optional) Appointment can be booked
- [ ] (Optional) Appointment appears in dashboard

---

## 🎊 YOU'RE DONE!

**Phase 3 is complete and working!** 🎉

All core features for the patient-side appointment booking system are functional.

**Next:** Phase 4 - Doctor Dashboard & Schedule Management

---

*For detailed documentation, see:*
- `PHASE3_COMPLETE.md` - Full implementation details
- `READY_TO_TEST.md` - Alternative testing guide
- `START_TESTING_NOW.txt` - Quick reference

