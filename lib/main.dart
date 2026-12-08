import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/internet_connection_popup.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'user_preferences.dart';

class NoTransition extends PageTransitionsBuilder {
  const NoTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await UserPreferences.init();

  runApp(const KasirBuburAyamApp());
}

class KasirBuburAyamApp extends StatelessWidget {
  const KasirBuburAyamApp({super.key});

  static final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Kasir Bubur Ayam 72',
      builder:
          // Ikuti ukuran teks dari pengaturan perangkat (aksesibilitas),
          // tetapi tetap dibatasi supaya tata letak kartu tidak rusak.
          (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: 0.85,
            maxScaleFactor: 1.3,
            child: InternetConnectionPopup(
              navigatorKey: _navigatorKey,
              child: child!,
            ),
          ),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6952AE),
          primary: const Color(0xFF6952AE),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: NoTransition(),
            TargetPlatform.iOS: NoTransition(),
            TargetPlatform.windows: NoTransition(),
            TargetPlatform.macOS: NoTransition(),
            TargetPlatform.linux: NoTransition(),
          },
        ),
      ),
      // Onboarding hanya tampil sekali (disimpan di perangkat).
      home:
          UserPreferences.onboardingSeen
              ? const LoginScreen()
              : const OnboardingScreen(),
    );
  }
}
