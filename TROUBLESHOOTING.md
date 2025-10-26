# 🔍 Troubleshooting Blank Screen

## Current Status
- ✅ Backend running on port 5000
- ✅ Flutter compiled successfully
- ✅ Chrome opened at http://localhost:3000
- ❌ Showing blank/loading screen

## 🎯 Quick Fixes (Try in Order)

### Fix 1: Hot Restart (Most Likely Solution)
In your Flutter PowerShell terminal, press:
```
R
```
(Capital R for hot restart)

Wait 5-10 seconds for it to reload.

---

### Fix 2: Check Browser Console
1. In Chrome, press `F12` to open DevTools
2. Click on the **Console** tab
3. Look for any **red error messages**
4. Share them with me if you see any

Common errors to look for:
- JavaScript errors
- Failed to load resources
- CORS errors
- Network errors

---

### Fix 3: Clear and Rebuild
In the Flutter terminal:
```
q
```
(to quit)

Then run:
```powershell
flutter clean
flutter pub get
flutter run -d chrome --web-port=3000
```

This takes ~1 minute but ensures a clean build.

---

### Fix 4: Check Network Tab
1. In Chrome DevTools (F12)
2. Go to **Network** tab
3. Refresh the page (Ctrl+R)
4. Check if `main.dart.js` is loading
5. Look for any failed requests (shown in red)

---

## 🧪 Diagnostic Commands

### Check if backend is responding:
```powershell
Invoke-WebRequest -Uri "http://localhost:3000" -UseBasicParsing
```

### Check backend health:
```powershell
Invoke-WebRequest -Uri "http://localhost:5000/api/health" -UseBasicParsing
```

---

## 🔍 What to Look For

### In Flutter Terminal
Should show:
```
✓ Built build\web
Launching Chrome...
```

If you see errors, share them with me.

### In Browser (F12 Console)
**Good signs** (normal messages):
```
DevTools listening on...
```

**Bad signs** (errors):
```
Error: Failed to load...
Uncaught TypeError...
CORS error...
```

---

## 💡 Most Common Causes

### 1. Build Cache Issue
**Solution**: Run `flutter clean` then restart

### 2. Browser Cache
**Solution**: Hard refresh with `Ctrl + Shift + R`

### 3. Port Conflict
**Solution**: Check if another process is using port 3000

### 4. Compilation Error
**Solution**: Check Flutter terminal for error messages

---

## 🚀 Alternative: Use Different Port

If port 3000 is causing issues:
```powershell
q  # quit current flutter
flutter run -d chrome --web-port=8080
```

Then open: http://localhost:8080

---

## 📸 What You Should See

Once working, you'll see:

1. **Blue gradient background**
2. **White hospital icon** at top
3. **"Mediconnect" title** in large white text
4. **Subtitle**: "Your Complete Telemedicine Platform"
5. **Three cards** with role options

The screen should be **colorful** and **interactive**, not blank!

---

## 🆘 Emergency Reset

If nothing works:

### Kill all processes:
```powershell
Get-Process -Name node -ErrorAction SilentlyContinue | Stop-Process -Force
Get-Process -Name chrome -ErrorAction SilentlyContinue | Stop-Process -Force
```

### Fresh start:
```powershell
# Terminal 1 - Backend
cd C:\Deepseek\MediConnect\backend
npm start

# Terminal 2 - Frontend  
cd C:\Deepseek\MediConnect\frontend
flutter clean
flutter pub get
flutter run -d chrome --web-port=3000
```

---

## 📞 What to Share If Still Stuck

Please share:
1. **Browser console errors** (F12 → Console)
2. **Flutter terminal output** (any red errors)
3. **Network tab status** (F12 → Network, any red/failed requests)
4. **Screenshot of the blank page**

---

## ⚡ Quick Test

Open this URL directly in Chrome:
```
http://localhost:5000/api/health
```

If you see JSON with "success": true, backend is fine.
If you see "Cannot GET", backend isn't running.

---

**Try Fix 1 (Hot Restart with 'R') first - it usually works!** 🎯

