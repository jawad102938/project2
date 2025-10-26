# Mediconnect Frontend

Flutter web application for the Mediconnect telemedicine platform.

## Quick Start

1. Install dependencies:
```bash
flutter pub get
```

2. Run the application:
```bash
flutter run -d chrome --web-port=3000
```

## Project Structure

```
frontend/lib/
├── models/          # Data models (to be added)
├── services/        # API and storage services
│   ├── api_service.dart
│   └── storage_service.dart
├── providers/       # State management (to be added)
├── screens/         # Application screens
│   └── role_selection_screen.dart
├── widgets/         # Reusable widgets (to be added)
├── utils/           # Utilities
│   ├── constants.dart
│   └── helpers.dart
└── main.dart        # Application entry point
```

## Features

### Current
- ✅ Role selection screen (Patient, Doctor, Admin)
- ✅ Responsive design (Desktop, Tablet, Mobile)
- ✅ Material Design 3 theme
- ✅ API service with HTTP client
- ✅ Local storage service
- ✅ Utility helpers

### Coming Soon
- 🔄 User authentication (login/register)
- 🔄 Patient dashboard
- 🔄 Doctor dashboard
- 🔄 Admin dashboard
- 🔄 Appointment booking
- 🔄 Video consultations
- 🔄 Payment integration
- 🔄 Real-time chat

## Dependencies

### Production
- `provider` - State management
- `http` - HTTP client for API calls
- `shared_preferences` - Local storage
- `fluttertoast` - Toast notifications
- `intl` - Internationalization and formatting

## Configuration

### API Endpoint
Update the API base URL in `lib/utils/constants.dart`:

```dart
static const String apiBaseUrl = 'http://localhost:5000/api';
```

### Theme Colors
Customize colors in `lib/utils/constants.dart`:

```dart
class AppColors {
  static const Color primary = Color(0xFF2196F3);
  static const Color secondary = Color(0xFF00BCD4);
  // ...
}
```

## Services

### API Service
```dart
final apiService = ApiService();

// GET request
final response = await apiService.get('/endpoint');

// POST request
final response = await apiService.post('/endpoint', {
  'key': 'value'
});
```

### Storage Service
```dart
final storage = StorageService();

// Save data
await storage.setString('key', 'value');

// Get data
final value = await storage.getString('key');

// Save object
await storage.setObject('user', {'name': 'John'});
```

## Helpers

### Show Toast
```dart
Helpers.showToast('Success message');
Helpers.showToast('Error message', isError: true);
```

### Format Date/Time
```dart
Helpers.formatDate(DateTime.now()); // "Oct 25, 2024"
Helpers.formatTime(DateTime.now()); // "02:30 PM"
Helpers.formatDateTime(DateTime.now()); // "Oct 25, 2024 02:30 PM"
```

### Validation
```dart
Helpers.isValidEmail('test@example.com'); // true
Helpers.isValidPhone('+1234567890'); // true
Helpers.isValidPassword('Password123'); // true
```

## Responsive Design

The app uses responsive layouts that adapt to different screen sizes:

- **Desktop** (>900px): 3-column layout
- **Tablet** (600-900px): 2-column layout
- **Mobile** (<600px): 1-column layout

## Testing

Run tests:
```bash
flutter test
```

## Building for Production

### Web Build
```bash
flutter build web --release
```

Output will be in `build/web/`

### Deploy to Firebase Hosting (Example)
```bash
firebase deploy --only hosting
```

## Code Style

This project follows Flutter's official style guide and uses `flutter_lints`.

Run linter:
```bash
flutter analyze
```

## Common Issues

### CORS Errors
Make sure the backend has CORS enabled for `http://localhost:3000`

### API Connection Failed
- Verify backend is running on `http://localhost:5000`
- Check `apiBaseUrl` in `constants.dart`
- Ensure no firewall blocking

## Available Scripts

- `flutter pub get` - Install dependencies
- `flutter run -d chrome` - Run in Chrome
- `flutter build web` - Build for production
- `flutter test` - Run tests
- `flutter analyze` - Run static analysis

## State Management

The app uses Provider for state management. Providers will be added as features are developed:

```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProvider(create: (_) => AppointmentProvider()),
    // More providers...
  ],
  child: MaterialApp(...)
)
```

## Coming Soon

- Authentication screens (Login/Register)
- User profile management
- Appointment booking flow
- Video call integration
- Payment processing
- Chat messaging
- Notifications
- Medical records viewer

