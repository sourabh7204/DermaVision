import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/main_screen.dart';
import '../screens/scan/scan_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/diseaseinfo/disease_info_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/scan/camera_screen.dart';
import '../screens/scan/image_preview_screen.dart';
import '../screens/scan/analysis_placeholder_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String scan = '/scan';
  static const String history = '/history';
  static const String diseaseInformation = '/disease_information';
  static const String profile = '/profile';
  static const String camera = '/camera';
  static const String imagePreview = '/image_preview';
  static const String analysisPlaceholder = '/analysis_placeholder';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        );

      case onboarding:
        return MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
        );

      case dashboard:
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
        );

      case scan:
        return MaterialPageRoute(
          builder: (_) => const ScanScreen(),
        );

      case history:
        return MaterialPageRoute(
          builder: (_) => const HistoryScreen(),
        );

      case diseaseInformation:
        return MaterialPageRoute(
          builder: (_) => const DiseaseInfoScreen(),
        );

      case profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
        );

      case camera:
        return MaterialPageRoute(
          builder: (_) => const CameraScreen(),
        );

      case imagePreview:
        final imagePath = settings.arguments as String;

        return MaterialPageRoute(
          builder: (_) => ImagePreviewScreen(
            imagePath: imagePath,
          ),
        );

      case analysisPlaceholder:
        final imagePath = settings.arguments as String;

        return MaterialPageRoute(
          builder: (_) => AnalysisPlaceholderScreen(
            imagePath: imagePath,
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text(
                'No route defined for ${settings.name}',
              ),
            ),
          ),
        );
    }
  }
}