# 🔧 Create .env File - Step by Step

## ⚡ QUICK METHOD (Using PowerShell Script)

**Step 1:** Stop your backend server (Ctrl+C)

**Step 2:** Run this command from the project root:

```powershell
cd C:\Deepseek\MediConnect
.\CREATE_ENV_FILE.ps1
```

**Step 3:** Restart backend:
```powershell
cd backend
npm start
```

You should see: **✅ MongoDB Connected!**

---

## 📝 MANUAL METHOD (If Script Doesn't Work)

**Step 1:** Stop your backend server (Ctrl+C)

**Step 2:** Create .env file manually:

```powershell
cd C:\Deepseek\MediConnect\backend

# Create .env file with content
@"
PORT=5000
NODE_ENV=development
MONGODB_URI=mongodb+srv://22sp014se_db_user:faz5r1zKOvINIzXI@cluster0.lvwqyhq.mongodb.net/mediconnect?retryWrites=true&w=majority
JWT_SECRET=mediconnect-super-secret-jwt-key-2024-change-this-in-production-faz5r1zKOvINIzXI
JWT_EXPIRE=7d
FRONTEND_URL=http://localhost:3000
"@ | Out-File -FilePath .env -Encoding UTF8
```

**Step 3:** Verify file was created:
```powershell
Get-Content .env
```

**Step 4:** Restart backend:
```powershell
npm start
```

---

## 📋 ALTERNATIVE: Using Notepad

1. Open Notepad
2. Copy this content:

```
PORT=5000
NODE_ENV=development
MONGODB_URI=mongodb+srv://22sp014se_db_user:faz5r1zKOvINIzXI@cluster0.lvwqyhq.mongodb.net/mediconnect?retryWrites=true&w=majority
JWT_SECRET=mediconnect-super-secret-jwt-key-2024-change-this-in-production-faz5r1zKOvINIzXI
JWT_EXPIRE=7d
FRONTEND_URL=http://localhost:3000
```

3. Save As: `C:\Deepseek\MediConnect\backend\.env`
   - **Important:** Change "Save as type" to **"All Files"**
   - **Filename must be:** `.env` (with the dot!)

4. Restart backend: `npm start`

---

## ✅ How to Know It Worked

**BEFORE (without .env):**
```
⚠️  MONGODB_URI not configured. Database connection skipped.
🚀 Mediconnect server running on port 5000
```

**AFTER (with .env):**
```
✅ MongoDB Connected: cluster0.lvwqyhq.mongodb.net
📊 Database: mediconnect
🚀 Mediconnect server running on port 5000
📍 Health check: http://localhost:5000/api/health
🌍 Environment: development
```

**You should see the green checkmark: ✅ MongoDB Connected**

---

## 🧪 Test After Setup

Once MongoDB is connected, test the doctor search:

```powershell
Invoke-WebRequest -Uri "http://localhost:5000/api/appointments/available-doctors" -UseBasicParsing | Select-Object -ExpandProperty Content
```

**Expected Response:**
```json
{
  "success": true,
  "message": "Doctors retrieved successfully",
  "data": {
    "doctors": [],
    "count": 0
  }
}
```

**Note:** Doctors list will be empty until you register some doctors!

---

## 🎯 Quick Test Flow

### 1. Register a Doctor First
```powershell
$body = @{
  email = "dr.smith@test.com"
  password = "TestPass123"
  firstName = "John"
  lastName = "Smith"
  phone = "+1234567890"
  specialization = "Cardiology"
  qualifications = @(@{
    degree = "MD"
    institution = "Medical School"
    year = 2015
  })
  licenseNumber = "MD123456"
  experience = 5
  onlineConsultationFee = 100
  homeVisitFee = 200
  bio = "Experienced cardiologist"
} | ConvertTo-Json -Depth 10

Invoke-WebRequest -Uri "http://localhost:5000/api/auth/register/doctor" `
  -Method POST -Body $body -ContentType "application/json"
```

### 2. Activate the Doctor
**Important:** Doctors register with `status: "pending"`. You need to update them to `status: "active"` manually in MongoDB Atlas, OR wait for admin approval feature (Phase 4).

**Quick Fix in MongoDB Atlas:**
1. Go to https://cloud.mongodb.com
2. Browse Collections → `mediconnect` → `users`
3. Find the doctor
4. Edit: Change `status` from `"pending"` to `"active"`
5. Edit: Change `isVerified` from `false` to `true`
6. Save

### 3. Now Search Will Show Doctors!
```powershell
Invoke-WebRequest -Uri "http://localhost:5000/api/appointments/available-doctors" -UseBasicParsing | Select-Object -ExpandProperty Content
```

---

## 🆘 Troubleshooting

### Error: "MONGODB_URI not configured"
- ✅ .env file doesn't exist or in wrong location
- ✅ Make sure file is named `.env` (with the dot)
- ✅ File must be in `backend/` folder
- ✅ Restart server after creating file

### Error: "Operation users.find() buffering timed out"
- ✅ MongoDB connection string is wrong
- ✅ MongoDB Atlas cluster is paused (check Atlas dashboard)
- ✅ Network/firewall blocking connection
- ✅ Restart server after adding correct URI

### Error: "bad auth"
- ✅ MongoDB username/password incorrect
- ✅ Check your connection string
- ✅ Get fresh connection string from MongoDB Atlas

---

## 📞 Need Help?

If still having issues:
1. Share the output after running `npm start`
2. Share content of your .env file (run `Get-Content backend\.env`)
3. Check if MongoDB Atlas cluster is running

---

**Try the QUICK METHOD first - it's the easiest!** 🚀

