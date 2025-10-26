# Mediconnect - Quick Reference Card

## 🚀 Quick Start Commands

### Start Both Servers

**Terminal 1 - Backend:**
```powershell
cd C:\Deepseek\MediConnect\backend
npm start
# Runs on http://localhost:5000
```

**Terminal 2 - Frontend:**
```powershell
cd C:\Deepseek\MediConnect\frontend
flutter run -d chrome --web-port=3000
# Runs on http://localhost:3000
```

---

## 📡 API Endpoints

| Method | Endpoint | Description | Status |
|--------|----------|-------------|--------|
| GET | `/` | Welcome message | ✅ Working |
| GET | `/api/health` | Health check | ✅ Working |

---

## 🔧 Common Commands

### Backend Commands
```powershell
# Install dependencies
npm install

# Start server (production)
npm start

# Start server (development with auto-reload)
npm run dev

# Run tests
npm test

# Run tests with coverage
npm test -- --coverage

# Check for vulnerabilities
npm audit
```

### Frontend Commands
```powershell
# Install dependencies
flutter pub get

# Run in Chrome
flutter run -d chrome --web-port=3000

# Run in Edge
flutter run -d edge --web-port=3000

# Run tests
flutter test

# Build for production
flutter build web --release

# Check for updates
flutter pub outdated

# Upgrade packages
flutter pub upgrade

# Run analyzer
flutter analyze

# Clean build
flutter clean
```

---

## 🎮 Flutter Hot Reload Commands

While Flutter is running:
- `r` - Hot reload
- `R` - Hot restart
- `h` - Help
- `q` - Quit
- `d` - Detach

---

## 📂 Important File Paths

### Backend
```
C:\Deepseek\MediConnect\backend\
├── server.js          # Main entry point
├── package.json       # Dependencies
├── .env.example       # Environment template
├── config\
│   ├── database.js    # MongoDB config
│   └── environment.js # Environment vars
└── middleware\
    ├── auth.js        # Authentication
    └── errorHandler.js # Error handling
```

### Frontend
```
C:\Deepseek\MediConnect\frontend\
├── lib\
│   ├── main.dart      # App entry point
│   ├── screens\       # UI screens
│   ├── services\      # API & storage
│   └── utils\         # Constants & helpers
├── web\
│   └── index.html     # Web entry point
└── pubspec.yaml       # Dependencies
```

---

## 🔗 Important URLs

| Service | URL | Description |
|---------|-----|-------------|
| Backend API | http://localhost:5000 | Main API server |
| Health Check | http://localhost:5000/api/health | Server health |
| Frontend Web | http://localhost:3000 | Flutter web app |

---

## 📝 Environment Variables

### Backend (.env)
```env
PORT=5000
NODE_ENV=development
JWT_SECRET=your-secret-key
MONGODB_URI=mongodb://localhost:27017/mediconnect
FRONTEND_URL=http://localhost:3000
```

### Frontend (constants.dart)
```dart
apiBaseUrl = 'http://localhost:5000/api'
```

---

## 🐛 Troubleshooting

### Backend Issues

**Port 5000 already in use:**
```powershell
# Find process using port 5000
netstat -ano | findstr :5000

# Kill process (replace PID)
taskkill /PID <PID> /F

# Or change port in .env
PORT=5001
```

**Cannot connect to MongoDB:**
- Comment out MONGODB_URI in .env
- Server will run without database

### Frontend Issues

**Flutter not found:**
```powershell
# Check Flutter installation
flutter doctor

# Update Flutter
flutter upgrade
```

**Chrome not launching:**
```powershell
# Use Edge instead
flutter run -d edge --web-port=3000

# List available devices
flutter devices
```

**Port 3000 already in use:**
```powershell
# Use different port
flutter run -d chrome --web-port=3001
```

---

## 🧪 Testing Commands

### Test Backend Health
```powershell
# PowerShell
Invoke-WebRequest -Uri "http://localhost:5000/api/health"

# Or curl (if installed)
curl http://localhost:5000/api/health

# Or open in browser
start http://localhost:5000/api/health
```

### Test Frontend
```powershell
# Open in browser
start http://localhost:3000
```

---

## 📦 Package Management

### Backend - NPM
```powershell
# Install package
npm install <package-name>

# Install dev package
npm install --save-dev <package-name>

# Remove package
npm uninstall <package-name>

# Update all packages
npm update

# List installed packages
npm list --depth=0
```

### Frontend - Flutter
```powershell
# Add package (edit pubspec.yaml, then:)
flutter pub get

# Remove package (edit pubspec.yaml, then:)
flutter pub get

# Update packages
flutter pub upgrade

# List outdated packages
flutter pub outdated
```

---

## 🔐 Security Checklist

- [ ] Change JWT_SECRET in production
- [ ] Configure MONGODB_URI securely
- [ ] Set NODE_ENV=production
- [ ] Enable HTTPS in production
- [ ] Configure CORS properly
- [ ] Keep dependencies updated
- [ ] Don't commit .env files

---

## 📊 Development Workflow

### 1. Morning Startup
```powershell
# Terminal 1
cd C:\Deepseek\MediConnect\backend
npm start

# Terminal 2
cd C:\Deepseek\MediConnect\frontend
flutter run -d chrome --web-port=3000
```

### 2. During Development
- Edit code in your IDE
- Press 'r' in Flutter terminal for hot reload
- Backend restarts automatically with nodemon (if using npm run dev)
- Check browser console for errors (F12)
- Check terminal logs for server errors

### 3. Before Committing
```powershell
# Backend
npm test
npm audit

# Frontend
flutter analyze
flutter test
```

---

## 🎨 Code Snippets

### Create New API Endpoint (Backend)
```javascript
// routes/exampleRoutes.js
router.get('/example', (req, res) => {
  ResponseHandler.success(res, 'Success', { data: 'value' });
});
```

### API Call (Frontend)
```dart
final response = await ApiService().get('/example');
if (response['success']) {
  final data = response['data'];
}
```

### Show Toast (Frontend)
```dart
Helpers.showToast('Operation successful');
Helpers.showToast('Error occurred', isError: true);
```

---

## 📚 Documentation Files

| File | Description |
|------|-------------|
| `README.md` | Main project overview |
| `SETUP_GUIDE.md` | Detailed setup instructions |
| `TEST_RESULTS.md` | Test results summary |
| `QUICK_REFERENCE.md` | This file |
| `backend/README.md` | Backend documentation |
| `frontend/README.md` | Frontend documentation |
| `shared/types.md` | Shared data types |

---

## 🎯 Next Development Phase

### Phase 2: User Authentication
**Files to Create:**
1. `backend/models/User.js`
2. `backend/controllers/authController.js`
3. `backend/routes/authRoutes.js`
4. `frontend/lib/models/user_model.dart`
5. `frontend/lib/providers/auth_provider.dart`
6. `frontend/lib/screens/auth/login_screen.dart`
7. `frontend/lib/screens/auth/register_screen.dart`

**Endpoints to Implement:**
- POST `/api/auth/register`
- POST `/api/auth/login`
- POST `/api/auth/logout`
- GET `/api/auth/me`

---

## 💡 Tips & Tricks

1. **Use two monitors**: Backend terminal on one, frontend on another
2. **Browser DevTools**: F12 for debugging (Network, Console)
3. **Flutter DevTools**: Rich debugging experience
4. **Git commits**: Commit after each feature
5. **Read logs**: Both terminals show helpful error messages
6. **Hot reload**: Much faster than full restart
7. **Postman**: Test API endpoints easily
8. **VS Code extensions**: Flutter, Dart, ESLint recommended

---

## 🆘 Getting Help

1. Check `SETUP_GUIDE.md` for detailed instructions
2. Check `TEST_RESULTS.md` for what's working
3. Check terminal logs for error messages
4. Check browser console for frontend errors
5. Verify both servers are running
6. Check network connectivity
7. Review documentation in each README.md

---

**Keep this file handy for quick reference! 📌**

