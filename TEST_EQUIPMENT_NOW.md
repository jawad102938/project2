# 🧪 TEST EQUIPMENT SYSTEM - QUICK REFERENCE

## ✅ STATUS: READY TO TEST!

### 🎉 What's Working:
- ✅ Backend running on port 5000
- ✅ MongoDB connected successfully
- ✅ 6 test equipment items seeded
- ✅ All compilation errors fixed
- ✅ Frontend launching...

---

## 🚀 QUICK TEST FLOW (5 minutes)

### 1. Login as Patient
```
Email: (your patient account)
Password: (your password)
```

### 2. From Dashboard → Click "Medical Equipment"
Look for the green equipment card on the dashboard

### 3. Browse Equipment Catalog
**You should see 6 items:**
- Standard Manual Wheelchair ($10/day)
- Portable Oxygen Concentrator ($25/day)
- Digital Blood Pressure Monitor ($5/day)
- Adjustable Hospital Bed ($30/day)
- Adjustable Aluminum Crutches ($3/day)
- Compressor Nebulizer Machine ($8/day)

### 4. Test Search
- Type "wheelchair" → See 1 result
- Clear search → See all 6 items

### 5. Test Category Filter
- Click "Mobility" → See 2 items (Wheelchair, Crutches)
- Click "Respiratory" → See 2 items (Oxygen, Nebulizer)
- Click "Monitoring" → See 1 item (Blood Pressure Monitor)
- Click "Daily_Living" → See 1 item (Hospital Bed)
- Click "All" → See all 6 items

### 6. View Equipment Details
- Click on "Standard Manual Wheelchair"
- Should see:
  - ✅ Image
  - ✅ Name and category badges
  - ✅ Rating (4.5 stars from 12 reviews)
  - ✅ Description
  - ✅ Specifications table
  - ✅ Rental Terms card:
    - Daily: $10/day
    - Weekly: $60/week
    - Monthly: $200/month
    - Security Deposit: $50
  - ✅ Availability: "8 of 10 units available"
  - ✅ "Request Equipment" button

### 7. Request Equipment
**Click "Request Equipment" button:**

**Fill the form:**
- Quantity: 1
- Start Date: Tomorrow
- End Date: 7 days from tomorrow
- **Watch pricing update to $160 total!** ⚡

**Pricing breakdown should show:**
- Rental Fee (7 days): $60 (weekly rate applied)
- Security Deposit: $50
- Delivery Fee: $50
- Setup Fee: $0
- **Total: $160**

**Fill Delivery Address:**
- Street: "123 Main Street"
- City: "Lahore"
- State: "Punjab"
- ZIP: "54000"
- Phone: "+923001234567"
- Landmark: "Near City Hospital"

**Notes:** "Please deliver in the morning"

**Click "Submit Request"**

### 8. Track Request
- Go back to Dashboard
- Click "Equipment Requests" (orange card)
- Should see your request:
  - Request #: EQR-000001
  - Status: "Pending Review" (orange badge)
  - Equipment: Standard Manual Wheelchair
  - Duration: 7 days
  - Total: $160.00
  - Progress bar showing first step

---

## 🎯 KEY THINGS TO VERIFY

### ✅ Equipment Catalog:
- [ ] All 6 items display
- [ ] Images show (or placeholders)
- [ ] Prices are correct
- [ ] Availability badges show
- [ ] Rating stars display

### ✅ Search & Filter:
- [ ] Search filters by name
- [ ] Category chips work
- [ ] Sort changes order
- [ ] Clear filters works

### ✅ Equipment Details:
- [ ] Full description shows
- [ ] Specifications table displays
- [ ] Rental terms card shows all rates
- [ ] Availability displays correctly
- [ ] Request button navigates

### ✅ Request Form:
- [ ] Quantity selector works (+/- buttons)
- [ ] Date pickers open calendar
- [ ] **Pricing updates in real-time** ⚡
- [ ] Weekly rate applied for 7 days
- [ ] Form validates required fields
- [ ] Submit works

### ✅ Request Tracking:
- [ ] Requests list displays
- [ ] Request cards show all info
- [ ] Status badges colored correctly
- [ ] Progress indicators work
- [ ] Tap for details works
- [ ] Filter dropdown works

---

## 🧮 PRICING CALCULATIONS TO VERIFY

### Test Case 1: Wheelchair (7 days)
- Daily rate: $10/day
- Weekly rate: $60/week
- **Expected:** Uses weekly rate = $60
- Security deposit: $50
- Delivery: $50
- Setup: $0
- **Total: $160** ✅

### Test Case 2: Wheelchair (3 days)
- **Expected:** Uses daily rate = $30 (3 × $10)
- Security deposit: $50
- Delivery: $50
- **Total: $130** ✅

### Test Case 3: Oxygen Concentrator (30 days)
- Daily rate: $25/day
- Monthly rate: $500/month
- **Expected:** Uses monthly rate = $500
- Security deposit: $200
- Delivery: $50
- Setup: $30 (requires setup)
- **Total: $780** ✅

### Test Case 4: Hospital Bed (60 days)
- Daily rate: $30/day
- Monthly rate: $600/month
- **Expected:** Uses monthly rate × 2 = $1,200
- Security deposit: $300
- Delivery: $50
- Setup: $30 (requires setup)
- **Total: $1,580** ✅

---

## 🌐 TEST BACKEND APIs (Optional)

Open browser and visit:

### Health Check:
```
http://localhost:5000/api/health
```
**Expected:** `{ success: true, message: "Server is healthy!" }`

### Equipment Catalog:
```
http://localhost:5000/api/equipment/catalog
```
**Expected:** JSON with 6 equipment items

### Filter by Mobility:
```
http://localhost:5000/api/equipment/catalog?category=Mobility
```
**Expected:** 2 items (Wheelchair, Crutches)

---

## 🐛 COMMON ISSUES

### Issue: Equipment not showing
**Check:**
- Did seed script run successfully?
- Backend showing MongoDB connected?
- Check browser console for errors

### Issue: Pricing not updating
**Check:**
- Are dates selected?
- Is quantity > 0?
- Check browser console for JavaScript errors

### Issue: Can't submit request
**Check:**
- Are all required fields filled?
- Are dates valid (start < end)?
- Is quantity ≤ available units?
- Are you logged in as patient?

---

## 📊 EXPECTED TEST RESULTS

After testing, you should have:
- ✅ Seen all 6 equipment items
- ✅ Tested search and filters
- ✅ Viewed equipment details
- ✅ Created at least 1 equipment request
- ✅ Verified pricing calculations
- ✅ Seen request in tracking screen
- ✅ Tested all navigation flows

---

## 🎉 SUCCESS!

If you can complete the flow above, **Phase 7 Equipment System is working!** 🏥💪

**What's Working:**
- ✅ Equipment catalog browsing
- ✅ Search and filtering
- ✅ Equipment details viewing
- ✅ Real-time pricing calculations
- ✅ Equipment request creation
- ✅ Request tracking
- ✅ Status management
- ✅ Complete patient flow

**Remaining (Optional):**
- ⏳ Alamgir dashboard UI (management side)
- ⏳ Delivery tracking map
- ⏳ Maintenance scheduling UI

---

## 📞 NEED HELP?

**Documentation:**
- `PHASE7_TESTING_GUIDE.md` - Full detailed testing guide
- `PHASE7_QUICK_START.md` - Quick reference
- `PHASE7_README.md` - Complete overview

**Check These:**
1. Backend terminal - any errors?
2. Frontend terminal - compilation successful?
3. Browser console - JavaScript errors?
4. MongoDB - connected?

---

**Happy Testing! The equipment rental system is ready! 🧪🏥**

