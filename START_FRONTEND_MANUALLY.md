# 🚀 START FLUTTER FRONTEND - MANUAL STEPS

## ⚡ QUICK START (3 SIMPLE STEPS)

### **STEP 1: Open NEW PowerShell Window**
- Press `Windows Key`
- Type `PowerShell`
- Click on **Windows PowerShell** (Run as Administrator recommended)

### **STEP 2: Navigate to Frontend Directory**
```powershell
cd C:\Deepseek\MediConnect\frontend
```

### **STEP 3: Run Flutter**
```powershell
flutter run -d chrome --web-port=3000
```

---

## ⏳ WHAT YOU'LL SEE

### 1. **Starting** (5-10 seconds):
```
Launching lib\main.dart on Chrome in debug mode...
```

### 2. **Compiling** (20-60 seconds):
```
Compiling lib\main.dart for the Web...
```

You'll see a progress percentage:
- ░░░░░░░░░░░░░░░░░░░░░░░░░ (10%)
- ████░░░░░░░░░░░░░░░░░░░░░ (25%)
- ████████████░░░░░░░░░░░░░ (50%)
- ████████████████████████░ (95%)

### 3. **Starting Server** (5 seconds):
```
√ Built build\web
Waiting for connection from debug service on Chrome...
```

### 4. **SUCCESS!** 🎉
```
This app is linked to the cloud project with ID: [...]

🔥 To hot reload changes while running, press "r" or "R".
For a more detailed help message, press "h". To quit, press "q".

An Observatory debugger and profiler on Chrome is available at: http://127.0.0.1:xxxxx/
The Flutter DevTools debugger and profiler on Chrome is available at: http://127.0.0.1:xxxxx/
```

**Chrome browser will automatically open** with `http://localhost:3000`

---

## ✅ SUCCESS INDICATORS

You know it's working when:

1. ✅ **Chrome opens automatically**
2. ✅ You see the **Mediconnect Role Selection Screen**
   - Three cards: Patient, Doctor, Admin
   - Blue and white theme
   - Hospital icon at top
3. ✅ **Terminal shows hot reload options** (r, R, h, q)
4. ✅ **No error messages** (no red text)

---

## 📸 WHAT THE SCREEN SHOULD LOOK LIKE

```
┌────────────────────────────────────────┐
│         🏥 MEDICONNECT                 │
│    Your Healthcare, Connected          │
│                                        │
│  ┌──────────┐  ┌──────────┐  ┌──────┐│
│  │ 👤       │  │ 🩺       │  │ ⚙️   ││
│  │ PATIENT  │  │ DOCTOR   │  │ ADMIN││
│  │          │  │          │  │      ││
│  └──────────┘  └──────────┘  └──────┘│
│                                        │
└────────────────────────────────────────┘
```

---

## 🐛 IF YOU SEE ERRORS

### Error: "Unable to find Chrome"
**Fix:**
```powershell
# Use a different browser or headless mode
flutter run -d web-server --web-port=3000
```
Then manually open Chrome to: `http://localhost:3000`

### Error: "Gradle/Android errors"
**Fix:** Ignore these! We're running web, not Android.

### Error: "Compilation failed" (RED TEXT)
**Fix:**
```powershell
# Stop (Press 'q' or Ctrl+C)
flutter clean
flutter pub get
flutter run -d chrome --web-port=3000
```

### Error: Port 3000 in use
**Fix:**
```powershell
# Kill process on port 3000
Get-NetTCPConnection -LocalPort 3000 | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }

# Try again
flutter run -d chrome --web-port=3000
```

---

## 🎯 CURRENT STATUS

- ✅ **Backend**: Running on `http://localhost:5000`
- ✅ **MongoDB**: Connected
- ⏳ **Frontend**: Needs to be started (follow steps above)

---

## 💡 PRO TIPS

### During Development:
- **Press 'r'**: Hot reload (refresh UI without restart)
- **Press 'R'**: Hot restart (full restart)
- **Press 'h'**: Show help
- **Press 'q'**: Quit Flutter

### Keep Terminal Open:
- Don't close the PowerShell window where Flutter is running
- You can open additional terminals for other commands
- Changes auto-reload when you save files in VSCode/editor

### Compilation Time:
- **First run**: 30-90 seconds (normal!)
- **Second run**: 10-30 seconds
- **Hot reload**: 1-5 seconds

---

## 📞 STILL NOT WORKING?

### Check Flutter Installation:
```powershell
flutter doctor
```

Should show:
```
[√] Flutter (Channel stable, version X.X.X)
[√] Chrome - develop for the web
```

### Check Chrome is installed:
- Flutter requires Google Chrome for web development
- Download from: https://www.google.com/chrome/

### Alternative: Run without Chrome:
```powershell
flutter run -d web-server --web-port=3000
```
Then open any browser to: `http://localhost:3000`

---

## 🆘 EMERGENCY: COMPLETE RESET

If nothing works:

```powershell
# 1. Stop all Flutter processes
Get-Process | Where-Object {$_.ProcessName -like "*flutter*"} | Stop-Process -Force

# 2. Clear port 3000
Get-NetTCPConnection -LocalPort 3000 -ErrorAction SilentlyContinue | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }

# 3. Clean Flutter
cd C:\Deepseek\MediConnect\frontend
flutter clean
flutter pub get

# 4. Restart
flutter run -d chrome --web-port=3000
```

---

## ✅ NEXT STEPS AFTER SUCCESS

Once the frontend loads:

1. **Test Role Selection**:
   - Click on "Doctor" card
   - Should show Login/Register dialog

2. **Register as Doctor** (if you haven't):
   - Email: `dr.john.smith@mediconnect.com`
   - Password: `Doctor123!`
   - Fill all fields

3. **Login as Doctor**:
   - Use registered credentials
   - Should redirect to Doctor Dashboard

4. **Explore Doctor Dashboard**:
   - View stats
   - Navigate to Appointments
   - Check Earnings
   - Manage Availability

---

**🚀 Ready? Open a new PowerShell window and follow STEP 1-3 above!**

The first compilation takes time - be patient! ⏳

