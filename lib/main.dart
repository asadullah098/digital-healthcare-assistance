import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// ─── Utils ───────────────────────────────────────────────────────────────────
import 'utils/app_theme.dart';
import 'utils/constants.dart';

// ─── Screens: Auth ───────────────────────────────────────────────────────────
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';

// ─── Screens: Patient ────────────────────────────────────────────────────────
import 'screens/patient/patient_dashboard_screen.dart';
import 'screens/patient/symptom_entry_screen.dart';
import 'screens/patient/analysis_result_screen.dart';
import 'screens/patient/hospital_search_screen.dart';
import 'screens/patient/hospital_detail_screen.dart';
import 'screens/patient/book_appointment_screen.dart';
import 'screens/patient/book_bed_screen.dart';
import 'screens/patient/emergency_screen.dart';
import 'screens/patient/my_bookings_screen.dart';

// ─── Screens: Staff ──────────────────────────────────────────────────────────
import 'screens/staff/staff_dashboard_screen.dart';
import 'screens/staff/update_beds_screen.dart';
import 'screens/staff/update_hospital_info_screen.dart';

// ─── Screens: Admin ──────────────────────────────────────────────────────────
import 'screens/admin/admin_dashboard_screen.dart';

/// ════════════════════════════════════════════════════════════════════════════
/// DIGITAL HEALTHCARE ASSISTANCE SYSTEM
/// ════════════════════════════════════════════════════════════════════════════
/// An AI-powered mobile healthcare application that uses Gemini AI for
/// symptom analysis, disease prediction, and hospital/doctor recommendations.
///
/// Architecture:
///   - State Management: Riverpod v3 (Notifier)
///   - AI Layer: Google Gemini (FREE) via OpenAI-compatible endpoint
///   - Auth: Firebase Authentication
///   - Database: Cloud Firestore
///   - Navigation: Named routes with role-based routing
///   - Design: Material 3 with custom medical-grade theme
/// ════════════════════════════════════════════════════════════════════════════
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase.
  // NOTE: You must run `flutterfire configure` first to generate
  // firebase_options.dart. Until then, use DefaultFirebaseOptions or
  // skip initialization for development.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  // Lock orientation to portrait for consistent medical UI layout.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style to match the app theme.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    const ProviderScope(
      child: DigitalHealthcareApp(),
    ),
  );
}

/// Root application widget.
class DigitalHealthcareApp extends StatelessWidget {
  const DigitalHealthcareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppConstants.routeLogin,

      routes: {
        // Auth
        AppConstants.routeLogin: (_) => const LoginScreen(),
        AppConstants.routeRegister: (_) => const RegisterScreen(),

        // Patient Flow
        AppConstants.routePatientDashboard: (_) =>
            const PatientDashboardScreen(),
        AppConstants.routeSymptomEntry: (_) => const SymptomEntryScreen(),
        AppConstants.routeAnalysisResult: (_) => const AnalysisResultScreen(),
        AppConstants.routeHospitalSearch: (_) => const HospitalSearchScreen(),
        AppConstants.routeHospitalDetail: (_) => const HospitalDetailScreen(),
        AppConstants.routeBookAppointment: (_) =>
            const BookAppointmentScreen(),
        AppConstants.routeBookBed: (_) => const BookBedScreen(),
        AppConstants.routeEmergency: (_) => const EmergencyScreen(),
        AppConstants.routeMyBookings: (_) => const MyBookingsScreen(),

        // Hospital Staff Flow
        AppConstants.routeStaffDashboard: (_) => const StaffDashboardScreen(),
        AppConstants.routeUpdateBeds: (_) => const UpdateBedsScreen(),
        AppConstants.routeUpdateHospitalInfo: (_) =>
            const UpdateHospitalInfoScreen(),

        // Admin Flow
        AppConstants.routeAdminDashboard: (_) => const AdminDashboardScreen(),
      },

      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (ctx) => Scaffold(
            appBar: AppBar(title: const Text('Page Not Found')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '404 — Route not found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The route "${settings.name}" does not exist.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacementNamed(
                        ctx, AppConstants.routeLogin),
                    child: const Text('Go to Login'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
