/// Application-wide constant values.
class AppConstants {
  AppConstants._();

  // ─── App Info ──────────────────────────────────────────────────────────────
  static const String appName = 'Digital Healthcare Assistance';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'AI-Powered Healthcare at Your Fingertips';

  // ─── AI API Configuration (Groq — FREE TIER) ────────────────────────────────
  //
  // Using Groq API with Llama 3.3 70B model.
  // FREE tier: 30 requests/min, 14,400 requests/day — no credit card needed!
  //
  // HOW TO GET YOUR FREE KEY:
  //   1. Go to https://console.groq.com/keys
  //   2. Sign up / Log in (Google, GitHub, or email)
  //   3. Click "Create API Key"
  //   4. For local development: Create a .env file and add GROQ_API_KEY=your_key
  //   5. Load it using flutter_dotenv package
  //
  // IMPORTANT: Never commit your API key to version control!
  // Use environment variables or secure storage instead.
  static String grokApiKey = String.fromEnvironment('GROQ_API_KEY', defaultValue: '');
  static const String grokBaseUrl = 'https://api.groq.com/openai/v1';
  // Llama 3.3 70B: Fast, accurate, excellent at structured JSON.
  static const String grokModel = 'llama-3.3-70b-versatile';

  // ─── Route Names ───────────────────────────────────────────────────────────
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routePatientDashboard = '/patient/dashboard';
  static const String routeSymptomEntry = '/patient/symptoms';
  static const String routeAnalysisResult = '/patient/analysis-result';
  static const String routeHospitalSearch = '/patient/hospital-search';
  static const String routeHospitalDetail = '/patient/hospital-detail';
  static const String routeBookAppointment = '/patient/book-appointment';
  static const String routeBookBed = '/patient/book-bed';
  static const String routeEmergency = '/patient/emergency';
  static const String routeMyBookings = '/patient/my-bookings';
  static const String routeStaffDashboard = '/staff/dashboard';
  static const String routeUpdateBeds = '/staff/update-beds';
  static const String routeUpdateHospitalInfo = '/staff/update-info';
  static const String routeAdminDashboard = '/admin/dashboard';

  // ─── Common Symptom Suggestions ────────────────────────────────────────────
  static const List<String> commonSymptoms = [
    'Headache',
    'Fever',
    'Cough',
    'Fatigue',
    'Nausea',
    'Body Pain',
    'Shortness of Breath',
    'Dizziness',
    'Sore Throat',
    'Chest Pain',
    'Abdominal Pain',
    'Joint Pain',
    'Back Pain',
    'Skin Rash',
    'Vomiting',
    'Diarrhea',
    'Loss of Appetite',
    'Insomnia',
    'Anxiety',
    'Blurred Vision',
  ];
}
