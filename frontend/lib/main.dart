import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/appointment_provider.dart';
import 'providers/doctor_provider.dart';
import 'providers/payment_provider.dart';
import 'providers/consultation_provider.dart';
import 'providers/equipment_provider.dart';
import 'screens/role_selection_screen.dart';
import 'screens/doctor/dashboard_screen.dart';
import 'screens/doctor/appointment_management_screen.dart';
import 'screens/doctor/earnings_screen.dart';
import 'screens/doctor/availability_screen.dart';
import 'screens/doctor/doctor_payouts_screen.dart';
import 'screens/patient/dashboard_screen.dart';
import 'screens/payment/payment_history_screen.dart';
import 'screens/admin/admin_payment_verification_screen.dart';
import 'screens/consultation/video_consultation_screen.dart';
import 'screens/consultation/chat_consultation_screen.dart';
import 'screens/consultation/consultation_history_screen.dart';
import 'screens/equipment/equipment_catalog_screen.dart';
import 'screens/equipment/request_tracking_screen.dart';
import 'screens/alamgir/alamgir_dashboard_screen.dart';
import 'screens/alamgir/alamgir_requests_screen.dart';
import 'screens/alamgir/alamgir_inventory_screen.dart';
import 'screens/doctor/doctor_equipment_approval_screen.dart';
import 'utils/constants.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MediconnectApp());
}

class MediconnectApp extends StatefulWidget {
  const MediconnectApp({super.key});

  @override
  State<MediconnectApp> createState() => _MediconnectAppState();
}

class _MediconnectAppState extends State<MediconnectApp> {
  final AuthProvider _authProvider = AuthProvider();
  final AppointmentProvider _appointmentProvider = AppointmentProvider();
  final DoctorProvider _doctorProvider = DoctorProvider();
  final PaymentProvider _paymentProvider = PaymentProvider();
  final ConsultationProvider _consultationProvider = ConsultationProvider();
  final EquipmentProvider _equipmentProvider = EquipmentProvider();

  @override
  void initState() {
    super.initState();
    // Initialize auth provider asynchronously without blocking
    _authProvider.init().catchError((error) {
      // Silently catch initialization errors (user not logged in is normal)
      debugPrint('Auth init: $error');
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider.value(value: _appointmentProvider),
        ChangeNotifierProvider.value(value: _doctorProvider),
        ChangeNotifierProvider.value(value: _paymentProvider),
        ChangeNotifierProvider.value(value: _consultationProvider),
        ChangeNotifierProvider.value(value: _equipmentProvider),
      ],
      child: MaterialApp(
        title: 'Mediconnect',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.background,
          fontFamily: 'Poppins',
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            secondary: AppColors.secondary,
          ),
          useMaterial3: true,
          appBarTheme: AppBarTheme(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          cardTheme: CardTheme(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        home: const RoleSelectionScreen(),
        routes: {
          '/doctor-dashboard': (context) => const DoctorDashboardScreen(),
          '/doctor-appointments': (context) => const AppointmentManagementScreen(),
          '/doctor-earnings': (context) => const EarningsScreen(),
          '/doctor-availability': (context) => const AvailabilityScreen(),
          '/doctor-payouts': (context) => const DoctorPayoutsScreen(),
          '/patient-dashboard': (context) => const PatientDashboardScreen(),
          '/payment-history': (context) => const PaymentHistoryScreen(),
          '/admin-payment-verification': (context) => const AdminPaymentVerificationScreen(),
          '/consultation-history': (context) => const ConsultationHistoryScreen(),
          '/equipment-catalog': (context) => const EquipmentCatalogScreen(),
          '/equipment-requests': (context) => const RequestTrackingScreen(),
          '/alamgir-dashboard': (context) => const AlamgirDashboardScreen(),
          '/alamgir-requests': (context) => const AlamgirRequestsScreen(),
          '/alamgir-inventory': (context) => const AlamgirInventoryScreen(),
          '/doctor-equipment-approval': (context) => const DoctorEquipmentApprovalScreen(),
        },
      ),
    );
  }
}


