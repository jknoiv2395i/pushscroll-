import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:firebase_core/firebase_core.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
// import 'data/services/analytics_service.dart';
// import 'data/services/performance_service.dart';
// import 'data/services/testing_service.dart';
import 'presentation/providers/user_provider.dart';
import 'presentation/providers/time_bank_provider.dart';
import 'presentation/providers/exercise_provider.dart';
import 'presentation/screens/onboarding/onboarding_flow.dart';
import 'presentation/screens/main/main_navigation_screen.dart';
// import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (commented out for preview)
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  
  // Initialize Services (commented out for preview)
  // await AnalyticsService().initialize();
  // await PerformanceService().initialize();
  // await TestingService().initialize();
  
  runApp(const PushscrollApp());
}

class PushscrollApp extends StatelessWidget {
  const PushscrollApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => TimeBankProvider()),
        ChangeNotifierProvider(create: (_) => ExerciseProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const AppInitializer(),
      ),
    );
  }
}

class AppInitializer extends StatelessWidget {
  const AppInitializer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        // Show loading screen while checking user state
        if (userProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Show onboarding if user hasn't completed it
        if (!userProvider.hasCompletedOnboarding) {
          return const OnboardingFlow();
        }

        // Show main navigation with bottom tabs
        return const MainNavigationScreen();
      },
    );
  }
}