# 🧪 PHASE 7 TESTING GUIDE - Equipment Rental System

## 🎯 PRE-TESTING CHECKLIST

Before starting, ensure:
- [ ] Backend dependencies installed (`npm install` in backend folder)
- [ ] Frontend dependencies installed (`flutter pub get` in frontend folder)
- [ ] MongoDB connection configured in `.env` file
- [ ] Patient account created for login

---

## 🚀 STEP 1: SETUP TEST ENVIRONMENT (5 minutes)

### 1.1 Fix Missing Utilities (If Needed)
The `catchAsync` utility has been created. If you see any module errors, the files are now in place.

### 1.2 Setup MongoDB Connection
Ensure your `.env` file has the correct MongoDB URI:
```env
MONGODB_URI=your_mongodb_connection_string
PORT=5000
NODE_ENV=development
JWT_SECRET=your_jwt_secret_here
```

### 1.3 Seed Test Equipment Data
```bash
# Navigate to backend directory
cd C:\Deepseek\MediConnect\backend

# Run the seed script
node test-data/equipment-seed.js
```

**Expected Output:**
```
🔌 Connecting to MongoDB...
✅ MongoDB Connected!
🗑️  Clearing existing equipment...
📦 Inserting test equipment...
✅ Successfully inserted 6 equipment items!

📋 Equipment Summary:
  1. Standard Manual Wheelchair (Mobility) - $10/day
  2. Portable Oxygen Concentrator (Respiratory) - $25/day
  3. Digital Blood Pressure Monitor (Monitoring) - $5/day
  4. Adjustable Hospital Bed (Daily_Living) - $30/day
  5. Adjustable Aluminum Crutches (Pair) (Mobility) - $3/day
  6. Compressor Nebulizer Machine (Respiratory) - $8/day

🎉 Test data seeded successfully!
```

---

## 🔧 STEP 2: START BACKEND SERVER (2 minutes)

```bash
cd C:\Deepseek\MediConnect\backend
npm start
```

**Expected Output:**
```
🚀 Mediconnect server running on port 5000
📍 Health check: http://localhost:5000/api/health
🌍 Environment: development
✅ MongoDB connected: ...
🔌 Socket.io enabled for real-time consultations
```

**If you see MongoDB connection error:**
1. Check your MongoDB URI in `.env`
2. Ensure your IP is whitelisted in MongoDB Atlas
3. Verify internet connection

**Keep this terminal running!**

---

## 🧪 STEP 3: TEST BACKEND APIs (10 minutes)

### 3.1 Test Equipment Catalog (No Auth Required)

**Request:**
```
GET http://localhost:5000/api/equipment/catalog
```

**Expected Response:**
```json
{
  "success": true,
  "message": "Equipment catalog retrieved successfully",
  "data": {
    "equipment": [
      {
        "_id": "...",
        "name": "Standard Manual Wheelchair",
        "category": "Mobility",
        "rentalTerms": {
          "dailyRate": 10,
          "weeklyRate": 60,
          "monthlyRate": 200,
          "securityDeposit": 50
        },
        "inventory": {
          "availableUnits": 8,
          "totalUnits": 10
        },
        "rating": {
          "average": 4.5,
          "count": 12
        },
        "isActive": true
      }
      // ... more equipment
    ],
    "pagination": {
      "total": 6,
      "page": 1,
      "pages": 1,
      "limit": 20
    }
  }
}
```

### 3.2 Test Filter by Category

**Request:**
```
GET http://localhost:5000/api/equipment/catalog?category=Mobility
```

**Expected:** Should return only Wheelchair and Crutches (2 items)

### 3.3 Test Sort by Price

**Request:**
```
GET http://localhost:5000/api/equipment/catalog?sortBy=price_low
```

**Expected:** Equipment sorted from cheapest ($3/day) to most expensive ($30/day)

### 3.4 Test Equipment Details

**Request:**
```
GET http://localhost:5000/api/equipment/{EQUIPMENT_ID}
```
*(Copy an equipment ID from the catalog response)*

**Expected Response:**
```json
{
  "success": true,
  "message": "Equipment details retrieved successfully",
  "data": {
    "equipment": {
      "name": "Standard Manual Wheelchair",
      "description": "Lightweight aluminum wheelchair...",
      "specifications": {
        "weight": "15 kg",
        "maxCapacity": "120 kg",
        ...
      },
      "rentalTerms": { ... },
      "deliveryInformation": { ... }
    }
  }
}
```

### 3.5 Test Create Equipment Request (Requires Patient Auth)

**First, login as patient to get JWT token:**
```
POST http://localhost:5000/api/auth/login
Content-Type: application/json

{
  "email": "patient@example.com",
  "password": "your_password"
}
```

**Copy the token from response, then:**

**Request:**
```
POST http://localhost:5000/api/equipment/requests
Authorization: Bearer {YOUR_JWT_TOKEN}
Content-Type: application/json

{
  "equipmentId": "{WHEELCHAIR_ID}",
  "quantity": 1,
  "startDate": "2025-10-30T00:00:00.000Z",
  "endDate": "2025-11-06T00:00:00.000Z",
  "deliveryAddress": {
    "street": "123 Main Street",
    "city": "Lahore",
    "state": "Punjab",
    "zipCode": "54000",
    "contactPhone": "+923001234567",
    "landmark": "Near City Hospital"
  },
  "notes": "Please deliver in the morning"
}
```

**Expected Response:**
```json
{
  "success": true,
  "message": "Equipment request created successfully",
  "data": {
    "equipmentRequest": {
      "requestNumber": "EQR-000001",
      "status": "pending",
      "rentalPeriod": {
        "startDate": "2025-10-30",
        "endDate": "2025-11-06",
        "duration": 7
      },
      "pricing": {
        "rentalFee": 60,
        "securityDeposit": 50,
        "deliveryFee": 50,
        "setupFee": 0,
        "totalAmount": 160
      }
    }
  }
}
```

**Key things to verify:**
- ✅ Rental fee: 7 days × $10/day = $70 (or weekly rate $60)
- ✅ Security deposit: $50
- ✅ Delivery fee: $50
- ✅ Total: $160
- ✅ Status: "pending"
- ✅ Request number generated: "EQR-000001"

### 3.6 Test Get Patient Requests

**Request:**
```
GET http://localhost:5000/api/equipment/requests/patient
Authorization: Bearer {YOUR_JWT_TOKEN}
```

**Expected:** Should return the request you just created

---

## 📱 STEP 4: START FRONTEND (5 minutes)

### 4.1 Clean Build (If Compilation Errors)
```bash
cd C:\Deepseek\MediConnect\frontend
flutter clean
flutter pub get
```

### 4.2 Start Flutter App
```bash
flutter run -d chrome --web-port=3000
```

**Expected:**
- Chrome opens automatically
- App loads without errors
- Shows role selection or login screen

**If you see DoctorProvider errors:**
The methods exist, try:
```bash
flutter clean
flutter pub get
flutter run -d chrome --web-port=3000
```

---

## 🎯 STEP 5: TEST PATIENT EQUIPMENT FLOW (15 minutes)

### 5.1 Login as Patient
1. Login with your patient credentials
2. Should land on Patient Dashboard

### 5.2 Navigate to Equipment Catalog
**From Patient Dashboard:**
- Look for the **"Medical Equipment"** card (green icon)
- Click the card
- Should navigate to Equipment Catalog Screen

**What you should see:**
- Search bar at top
- Category chips below search (All, Mobility, Respiratory, Monitoring, Daily Living)
- 6 equipment cards
- Each card shows:
  - Equipment image (or placeholder)
  - Equipment name
  - Category
  - Brief description
  - Rating (stars)
  - Daily rate price
  - Availability status (green badge)

### 5.3 Test Search
1. Click in search bar
2. Type "wheelchair"
3. Press Enter or click search icon
4. **Expected:** Should show only wheelchair

### 5.4 Test Category Filter
1. Click "Mobility" chip
2. **Expected:** Shows only Wheelchair and Crutches (2 items)
3. Click "Respiratory" chip
4. **Expected:** Shows only Oxygen Concentrator and Nebulizer (2 items)
5. Click "All" chip
6. **Expected:** Shows all 6 items

### 5.5 Test Sort
1. Click filter icon (top right)
2. Change sort to "Price: Low to High"
3. Click "Apply"
4. **Expected:** Crutches ($3) first, Hospital Bed ($30) last

### 5.6 View Equipment Details
1. Click on "Standard Manual Wheelchair" card
2. **Expected Equipment Details Screen:**
   - Image at top (swipeable if multiple)
   - Equipment name and category badges
   - Rating display
   - Full description
   - Specifications table
   - Rental Terms card:
     - Daily Rate: $10/day
     - Weekly Rate: $60/week
     - Monthly Rate: $200/month
     - Security Deposit: $50
     - Min Rental: 1 days
     - Max Rental: 90 days
   - Delivery Information card
   - Availability card (green, "8 of 10 units available")
   - "Request Equipment" button at bottom

### 5.7 Request Equipment
1. Click "Request Equipment" button
2. **Expected Equipment Request Screen:**

#### Quantity Section:
- Shows equipment summary at top (image, name, price)
- Quantity selector (- and + buttons)
- Default: 1
- Click + to increase to 2
- **Expected:** Can increase up to 8 (available units)
- Set back to 1

#### Rental Period Section:
- Start Date field (click to open calendar)
- Select tomorrow's date
- End Date field (click to open calendar)
- Select 7 days after start date
- **Expected:** "Rental Duration: 7 days" displays
- **Expected:** Pricing summary updates automatically

#### Pricing Summary (Watch This Update!):
- Should show:
  - Rental Fee (7 days × 1): $60 (weekly rate)
  - Security Deposit: $50
  - Delivery Fee: $50
  - Setup Fee: $0 (wheelchair doesn't need setup)
  - **Estimated Total: $160**

#### Delivery Address:
- Fill in:
  - Street Address: "123 Main Street"
  - City: "Lahore"
  - State/Province: "Punjab"
  - ZIP Code: "54000"
  - Landmark: "Near City Hospital" (optional)
  - Contact Phone: "+923001234567"

#### Additional Notes:
- Type: "Please deliver in the morning"

#### Submit:
3. Click "Submit Request" button
4. **Expected:**
   - Loading indicator appears
   - Success toast: "Equipment request submitted successfully!"
   - Navigates back to catalog
   - Then auto-navigates back again to dashboard

### 5.8 Track Equipment Requests
**From Patient Dashboard:**
1. Click "Equipment Requests" card (orange icon)
2. **Expected Request Tracking Screen:**

**Your Request Card Should Show:**
- Request number: "EQR-000001"
- Status badge: "Pending Review" (orange)
- Equipment name: "Standard Manual Wheelchair"
- Rental period: "Oct 30, 2025 - Nov 06, 2025"
- Duration: "7 days"
- Quantity: 1
- Total: $160.00
- Progress bar showing first step (pending)
- Progress text: "Awaiting approval..."

**Test Interactions:**
3. Tap on the request card
4. **Expected:** Bottom sheet opens with detailed view
   - Full request information
   - Equipment details
   - Rental period
   - Delivery address
   - Complete pricing breakdown
5. Close detail view

**Test Filter:**
6. Click filter icon (top right)
7. Select "Pending Review"
8. **Expected:** Shows only pending requests
9. Select "All Requests" to see everything

**Test Cancel:**
10. On your pending request, click "Cancel" button
11. **Expected:** Confirmation dialog appears
12. Click "Yes, Cancel"
13. **Expected:** Request status changes to "Cancelled"

### 5.9 Test Another Request (Different Equipment)
1. Go back to dashboard
2. Click "Medical Equipment" card
3. Select "Portable Oxygen Concentrator" ($25/day)
4. Click "Request Equipment"
5. Notice:
   - Doctor recommendation warning (yellow badge at bottom)
   - "Doctor recommendation required for this equipment"
6. Select quantity: 1
7. Select dates: Tomorrow → 30 days later
8. **Expected Pricing:**
   - Rental Fee (30 days × 1): $500 (monthly rate)
   - Security Deposit: $200
   - Delivery Fee: $50
   - Setup Fee: $30 (requires setup)
   - **Total: $780**
9. Fill address and submit
10. Check tracking screen - should see both requests

---

## ✅ STEP 6: VERIFY BACKEND CHANGES (5 minutes)

### 6.1 Check Equipment Inventory Updated
**Request:**
```
GET http://localhost:5000/api/equipment/catalog
```

**For Wheelchair, verify:**
- `inventory.availableUnits`: Should be 7 (was 8, now reserved 1)
- `inventory.inUseUnits`: Still 2 (not in use until delivered)

### 6.2 Check Request in Database
**Request:**
```
GET http://localhost:5000/api/equipment/requests/patient
Authorization: Bearer {YOUR_JWT_TOKEN}
```

**Verify your requests appear with correct:**
- Pricing calculations
- Status: "pending"
- Rental duration
- Delivery address

---

## 🎯 STEP 7: TEST ALAMGIR ENDPOINTS (Optional)

Since Alamgir UI isn't built yet, test via Postman:

### 7.1 Alamgir Dashboard
**Request:**
```
GET http://localhost:5000/api/equipment/alamgir/dashboard
Authorization: Bearer {ALAMGIR_JWT_TOKEN}
```
*(You'll need to create an Alamgir user first)*

**Expected:**
```json
{
  "success": true,
  "data": {
    "stats": {
      "pendingRequests": 2,
      "activeDeliveries": 0,
      "totalEquipment": 6,
      "lowStockCount": 0,
      "revenue": {
        "totalRevenue": 0,
        "totalRequests": 2
      }
    },
    "lowStockEquipment": [],
    "upcomingMaintenance": [],
    "overdueMaintenance": []
  }
}
```

### 7.2 View All Requests
```
GET http://localhost:5000/api/equipment/requests/alamgir
Authorization: Bearer {ALAMGIR_JWT_TOKEN}
```

### 7.3 Approve Request
```
PUT http://localhost:5000/api/equipment/requests/{REQUEST_ID}/status
Authorization: Bearer {ALAMGIR_JWT_TOKEN}
Content-Type: application/json

{
  "status": "approved",
  "notes": "Request approved - will prepare equipment"
}
```

---

## ✅ TESTING CHECKLIST

### Backend API Tests:
- [ ] Equipment catalog returns data
- [ ] Catalog filter by category works
- [ ] Catalog sorting works
- [ ] Equipment details returns full info
- [ ] Can create equipment request
- [ ] Pricing calculates correctly (daily/weekly/monthly)
- [ ] Request validates dates (start < end)
- [ ] Request validates quantity (≤ available)
- [ ] Inventory updates when request created
- [ ] Patient can view their requests
- [ ] Alamgir dashboard shows statistics
- [ ] Request status can be updated

### Frontend Patient Flow:
- [ ] Equipment catalog loads and displays 6 items
- [ ] Search filters equipment correctly
- [ ] Category chips filter correctly
- [ ] Sort options work
- [ ] Equipment cards show all information
- [ ] Can click card to view details
- [ ] Details screen displays correctly
- [ ] Image gallery works (if multiple images)
- [ ] "Request Equipment" button navigates
- [ ] Quantity selector works (min 1, max available)
- [ ] Date pickers open calendar
- [ ] **Pricing updates in real-time** ⚡
- [ ] Weekly/monthly rates apply automatically
- [ ] Form validation works (required fields)
- [ ] Can submit request successfully
- [ ] Success toast displays
- [ ] Navigation back to dashboard works
- [ ] Request tracking loads requests
- [ ] Request cards display correctly
- [ ] Status badges show with correct colors
- [ ] Progress indicators display
- [ ] Can tap card for details
- [ ] Bottom sheet opens with full info
- [ ] Filter dropdown works
- [ ] Can cancel pending request
- [ ] Both navigation cards on dashboard work

---

## 🐛 TROUBLESHOOTING

### Issue: MongoDB Connection Failed
**Solution:**
1. Check `.env` file has correct `MONGODB_URI`
2. Ensure IP is whitelisted in MongoDB Atlas
3. Test connection string in MongoDB Compass

### Issue: Equipment Not Showing in Catalog
**Solution:**
1. Verify seed script ran successfully
2. Check MongoDB has `equipments` collection with data
3. Verify equipment `isActive: true`

### Issue: Module Not Found (catchAsync)
**Solution:**
Already fixed! File created at `backend/utils/catchAsync.js`

### Issue: DoctorProvider Methods Not Found
**Solution:**
Methods exist in the file. Try:
```bash
flutter clean
flutter pub get
flutter run -d chrome --web-port=3000
```

### Issue: Request Submission Fails
**Solution:**
1. Check you're logged in (valid JWT token)
2. Verify equipment ID is correct
3. Check dates are valid (future dates, start < end)
4. Ensure quantity ≤ available units

### Issue: Pricing Not Updating
**Solution:**
1. Verify dates are selected
2. Check browser console for errors
3. Ensure quantity > 0

---

## 🎉 SUCCESS CRITERIA

You've successfully tested Phase 7 if:

✅ **Backend:**
- All 13 API endpoints respond correctly
- Equipment catalog returns 6 items
- Filtering and sorting works
- Request creation works with correct pricing
- Inventory updates appropriately
- Alamgir dashboard shows statistics

✅ **Frontend:**
- Equipment catalog displays with search/filter/sort
- Equipment details show complete information
- Request form validates and submits
- **Pricing calculates in real-time** ⚡
- Requests appear in tracking screen
- Status badges and progress indicators display
- Navigation works throughout the flow
- User feedback (toasts, loading) works

✅ **Integration:**
- Patient dashboard has equipment cards
- Navigation from dashboard works
- Equipment Provider integrated
- Routes configured correctly
- End-to-end flow works

---

## 📊 EXPECTED RESULTS

After testing, you should have:
- **6 equipment items** in MongoDB
- **2-3 test requests** created
- **Verified pricing calculations:**
  - Wheelchair: $160 for 7 days
  - Oxygen Concentrator: $780 for 30 days
- **Confirmed inventory updates**
- **Tested all UI screens**
- **Verified backend APIs**

---

## 🚀 NEXT STEPS AFTER TESTING

Once testing is complete:

### If All Tests Pass:
1. ✅ Mark Phase 7 as tested
2. ✅ Document any bugs found
3. ✅ Consider deploying as MVP
4. ⏳ Build Alamgir UI (optional, ~10 hours)

### If Issues Found:
1. 📝 Document specific issues
2. 🔧 Fix bugs
3. 🧪 Retest affected areas

---

## 📞 TESTING SUPPORT

If you encounter issues:
1. Check this guide's troubleshooting section
2. Review `PHASE7_QUICK_START.md`
3. Check `PHASE7_EXECUTIVE_SUMMARY.md`
4. Verify all prerequisites are met

---

**Happy Testing! 🧪 The equipment rental system awaits! 🏥💪**

