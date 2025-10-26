# ⚡ PHASE 7 - QUICK START & TEST GUIDE

## 🎯 What's Ready to Test: PATIENT EQUIPMENT RENTAL FLOW

### ✅ Completed Features (75%)
- ✅ Browse equipment catalog
- ✅ Search and filter equipment
- ✅ View equipment details
- ✅ Request equipment rental
- ✅ Track rental requests
- ✅ Cancel pending requests
- ✅ Backend APIs (100% complete)

### ⏳ Pending Features (25%)
- ⏳ Alamgir management dashboards (5 screens)
- ⏳ Integration with main app navigation
- ⏳ Delivery map widget (optional)

---

## 🚀 IMMEDIATE TESTING (Option 1: Backend Only)

### Step 1: Start Backend Server
```bash
cd C:\Deepseek\MediConnect\backend
npm start
```

Expected output:
```
🚀 Mediconnect server running on port 5000
📍 Health check: http://localhost:5000/api/health
🌍 Environment: development
✅ MongoDB connected: ...
🔌 Socket.io enabled for real-time consultations
```

### Step 2: Test Equipment API with Postman

#### Test 1: Browse Equipment Catalog (Public - No Auth)
```
GET http://localhost:5000/api/equipment/catalog

Query Params (optional):
- category: Mobility | Respiratory | Monitoring | Daily_Living
- search: wheelchair
- minPrice: 10
- maxPrice: 100
- available: true
- sortBy: name | price_low | price_high | rating | popular
- page: 1
- limit: 20

Expected Response:
{
  "success": true,
  "message": "Equipment catalog retrieved successfully",
  "data": {
    "equipment": [ {...}, {...} ],
    "pagination": {
      "total": 10,
      "page": 1,
      "pages": 1,
      "limit": 20
    }
  }
}
```

#### Test 2: Get Equipment Details (Public - No Auth)
```
GET http://localhost:5000/api/equipment/{equipmentId}

Expected Response:
{
  "success": true,
  "message": "Equipment details retrieved successfully",
  "data": {
    "equipment": {
      "name": "Standard Wheelchair",
      "category": "Mobility",
      "rentalTerms": { ... },
      "inventory": { ... }
    }
  }
}
```

#### Test 3: Create Equipment Request (Requires Patient Auth)
```
POST http://localhost:5000/api/equipment/requests

Headers:
Authorization: Bearer {PATIENT_JWT_TOKEN}

Body:
{
  "equipmentId": "{EQUIPMENT_ID}",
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

Expected Response:
{
  "success": true,
  "message": "Equipment request created successfully",
  "data": {
    "equipmentRequest": {
      "requestNumber": "EQR-000001",
      "status": "pending",
      "pricing": {
        "rentalFee": 70,
        "securityDeposit": 50,
        "deliveryFee": 50,
        "totalAmount": 170
      }
    }
  }
}
```

#### Test 4: Get Patient Requests (Requires Patient Auth)
```
GET http://localhost:5000/api/equipment/requests/patient

Headers:
Authorization: Bearer {PATIENT_JWT_TOKEN}

Query Params (optional):
- status: pending | approved | rejected | in_transit | delivered
- page: 1
- limit: 10

Expected Response:
{
  "success": true,
  "message": "Patient equipment requests retrieved successfully",
  "data": {
    "requests": [ {...}, {...} ],
    "pagination": { ... }
  }
}
```

#### Test 5: Alamgir Dashboard (Requires Alamgir Auth)
```
GET http://localhost:5000/api/equipment/alamgir/dashboard

Headers:
Authorization: Bearer {ALAMGIR_JWT_TOKEN}

Expected Response:
{
  "success": true,
  "message": "Alamgir dashboard statistics retrieved successfully",
  "data": {
    "stats": {
      "pendingRequests": 5,
      "activeDeliveries": 3,
      "totalEquipment": 25,
      "lowStockCount": 2,
      "upcomingMaintenanceCount": 4,
      "overdueMaintenanceCount": 1,
      "revenue": {
        "totalRevenue": 15000,
        "totalRequests": 50
      }
    },
    "lowStockEquipment": [ ... ],
    "upcomingMaintenance": [ ... ],
    "overdueMaintenance": [ ... ]
  }
}
```

---

## 🎨 FRONTEND TESTING (Option 2: Patient UI)

### Prerequisites
The equipment screens exist but need integration into main app.

### Quick Integration (Required)

#### Step 1: Add Provider to main.dart
```dart
// In frontend/lib/main.dart

import 'providers/equipment_provider.dart'; // Add this import

// In MultiProvider, add:
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider()..initializeAuth()),
    ChangeNotifierProvider(create: (_) => AppointmentProvider()),
    ChangeNotifierProvider(create: (_) => DoctorProvider()),
    ChangeNotifierProvider(create: (_) => PaymentProvider()),
    ChangeNotifierProvider(create: (_) => EquipmentProvider()), // Add this
  ],
  // ...
)
```

#### Step 2: Add Routes
```dart
// In frontend/lib/main.dart, add these routes:

import 'screens/equipment/equipment_catalog_screen.dart';
import 'screens/equipment/request_tracking_screen.dart';

// In routes:
'/equipment-catalog': (context) => const EquipmentCatalogScreen(),
'/equipment-requests': (context) => const RequestTrackingScreen(),
```

#### Step 3: Add Navigation
```dart
// In patient dashboard, add equipment access button:

Card(
  child: ListTile(
    leading: const Icon(Icons.medical_services),
    title: const Text('Medical Equipment'),
    subtitle: const Text('Rent medical equipment'),
    trailing: const Icon(Icons.arrow_forward_ios),
    onTap: () {
      Navigator.pushNamed(context, '/equipment-catalog');
    },
  ),
)
```

### Testing Patient Flow

#### Test 1: Browse Equipment
```bash
cd C:\Deepseek\MediConnect\frontend
flutter run -d chrome --web-port=3000
```

1. Login as a patient
2. Navigate to Equipment Catalog (after integration)
3. **Expected:**
   - See equipment cards
   - Search bar at top
   - Category chips below search
   - Sort/filter options

#### Test 2: View Equipment Details
1. Click on any equipment card
2. **Expected:**
   - See image gallery
   - Equipment description
   - Specifications
   - Rental terms
   - Delivery info
   - Availability status
   - "Request Equipment" button

#### Test 3: Request Equipment
1. Click "Request Equipment" button
2. Fill in the form:
   - Select quantity (1-max available)
   - Pick start date (future date)
   - Pick end date (after start date)
   - **Watch pricing update automatically**
   - Fill in delivery address
   - Add optional notes
3. Click "Submit Request"
4. **Expected:**
   - Loading indicator
   - Success toast
   - Navigate back to catalog
   - Request appears in database

#### Test 4: Track Requests
1. Navigate to Request Tracking screen
2. **Expected:**
   - List of all your requests
   - Status badges with colors
   - Progress indicators
   - Rental period display
   - Pricing summary
   - Filter by status dropdown
3. Click on a request
4. **Expected:**
   - Detailed view in bottom sheet
   - Full request information
   - Can cancel if pending

---

## 📊 TESTING CHECKLIST

### Backend API Tests
- [ ] GET catalog returns equipment list
- [ ] Catalog filters work (category, price, availability)
- [ ] Catalog sorting works (name, price, rating)
- [ ] Catalog pagination works
- [ ] GET equipment details returns full info
- [ ] POST create request calculates pricing correctly
- [ ] POST create request reserves inventory
- [ ] GET patient requests returns only patient's requests
- [ ] GET alamgir dashboard returns statistics
- [ ] PUT update request status changes status
- [ ] Equipment inventory updates correctly
- [ ] Late fees calculated correctly
- [ ] Damage fees applied correctly

### Frontend UI Tests
- [ ] Equipment catalog loads and displays
- [ ] Search filters equipment
- [ ] Category chips filter correctly
- [ ] Sort options work
- [ ] Equipment details screen displays correctly
- [ ] Image gallery swipes (if multiple images)
- [ ] Request form validates inputs
- [ ] Date pickers show calendar
- [ ] Quantity selector respects limits
- [ ] Pricing updates in real-time
- [ ] Form submission shows loading
- [ ] Success/error toasts display
- [ ] Request tracking loads requests
- [ ] Status badges display correctly
- [ ] Progress indicators show
- [ ] Filter dropdown works
- [ ] Request details modal opens
- [ ] Cancel request works

---

## 🔧 SAMPLE TEST DATA

### Creating Test Equipment (MongoDB)

```javascript
// Use MongoDB Compass or CLI to insert test equipment

{
  "name": "Standard Wheelchair",
  "category": "Mobility",
  "subcategory": "Manual Wheelchair",
  "description": "Comfortable manual wheelchair with adjustable armrests and footrests. Suitable for indoor and outdoor use.",
  "specifications": {
    "weight": "15 kg",
    "capacity": "120 kg",
    "material": "Steel frame",
    "foldable": true
  },
  "images": [
    {
      "url": "https://via.placeholder.com/400x400?text=Wheelchair",
      "caption": "Standard Wheelchair"
    }
  ],
  "rentalTerms": {
    "dailyRate": 10,
    "weeklyRate": 60,
    "monthlyRate": 200,
    "securityDeposit": 50,
    "minRentalDays": 1,
    "maxRentalDays": 90
  },
  "inventory": {
    "totalUnits": 10,
    "availableUnits": 8,
    "inUseUnits": 2,
    "maintenanceUnits": 0
  },
  "condition": "Good",
  "requiresDoctorRecommendation": false,
  "deliveryInformation": {
    "requiresSetup": false,
    "setupTime": 0,
    "requiresTraining": false,
    "weight": 15,
    "dimensions": {
      "length": 100,
      "width": 60,
      "height": 90
    }
  },
  "isActive": true,
  "lowStockAlert": 2,
  "totalRentals": 0,
  "rating": {
    "average": 4.5,
    "count": 10
  },
  "createdAt": new Date(),
  "updatedAt": new Date()
}
```

### More Test Equipment

```javascript
// Oxygen Concentrator
{
  "name": "Portable Oxygen Concentrator",
  "category": "Respiratory",
  "description": "Lightweight portable oxygen concentrator for home use. Provides continuous oxygen flow.",
  "rentalTerms": {
    "dailyRate": 25,
    "weeklyRate": 150,
    "monthlyRate": 500,
    "securityDeposit": 200
  },
  "inventory": {
    "totalUnits": 5,
    "availableUnits": 3
  },
  "condition": "Excellent",
  "requiresDoctorRecommendation": true,
  // ... other fields
}

// Blood Pressure Monitor
{
  "name": "Digital Blood Pressure Monitor",
  "category": "Monitoring",
  "description": "Automatic digital blood pressure monitor with large display. Easy to use.",
  "rentalTerms": {
    "dailyRate": 5,
    "weeklyRate": 30,
    "monthlyRate": 100,
    "securityDeposit": 30
  },
  "inventory": {
    "totalUnits": 15,
    "availableUnits": 12
  },
  // ... other fields
}

// Hospital Bed
{
  "name": "Adjustable Hospital Bed",
  "category": "Daily_Living",
  "description": "Electrically adjustable hospital bed with side rails. Comfortable and safe.",
  "rentalTerms": {
    "dailyRate": 30,
    "weeklyRate": 180,
    "monthlyRate": 600,
    "securityDeposit": 300
  },
  "deliveryInformation": {
    "requiresSetup": true,
    "setupTime": 60,
    "requiresTraining": true
  },
  // ... other fields
}
```

---

## 🎯 SUCCESS CRITERIA

### Backend Tests Pass If:
✅ All 13 API endpoints return correct responses
✅ Equipment catalog returns filtered/sorted results
✅ Requests create successfully with correct pricing
✅ Inventory updates when requests are created/returned
✅ Status changes are tracked in status history
✅ Alamgir dashboard shows correct statistics

### Frontend Tests Pass If:
✅ Equipment catalog displays with search/filter
✅ Equipment details show all information
✅ Request form validates and submits
✅ Pricing calculates correctly in real-time
✅ Requests appear in tracking screen
✅ Status updates reflect in UI
✅ User feedback (toasts, loading) works
✅ Navigation between screens works

---

## 🐛 COMMON ISSUES & SOLUTIONS

### Issue: "MongoDB connection failed"
**Solution:** Check `.env` file has correct `MONGODB_URI`

### Issue: "JWT token required"
**Solution:** Login first, copy token from response, add to Authorization header

### Issue: "Equipment not found"
**Solution:** Create test equipment in MongoDB first (use sample data above)

### Issue: "Equipment Provider not found"
**Solution:** Complete integration steps (add provider to main.dart)

### Issue: "Navigation route not found"
**Solution:** Add routes to MaterialApp in main.dart

---

## 📞 NEXT STEPS AFTER TESTING

### If Backend Tests Pass:
✅ Backend is production-ready!
→ Continue with frontend integration

### If Frontend Tests Pass:
✅ Patient flow is complete!
→ Build Alamgir management screens (5 screens remaining)
→ OR deploy current version and add Alamgir later

### If Both Pass:
✅ Equipment rental system is 75% functional!
→ Option 1: Deploy MVP (patients can rent, Alamgir uses API/Postman)
→ Option 2: Complete Alamgir UI for 100% completion

---

## 🎉 YOU'RE READY TO TEST!

1. **Start Backend:** `npm start`
2. **Test APIs:** Use Postman with sample requests above
3. **Integrate Frontend:** Follow integration steps
4. **Test Patient Flow:** Browse → View → Request → Track
5. **Celebrate:** 75% of Phase 7 is complete! 🎊

Good luck with testing! 🚀

