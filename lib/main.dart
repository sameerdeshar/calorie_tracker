import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'providers/health_provider.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_shell.dart';
import 'services/preferences_service.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  final prefs = PreferencesService();
  final isOnboarded = await prefs.isOnboarded();
  runApp(MyApp(isOnboarded: isOnboarded));
}

class MyApp extends StatelessWidget {
  final bool isOnboarded;

  const MyApp({super.key, required this.isOnboarded});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HealthProvider(),
      child: MaterialApp(
        title: 'NutriAI',
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        initialRoute: isOnboarded ? '/main' : '/onboarding',
        routes: {
          '/onboarding': (_) => const OnboardingScreen(),
          '/main': (_) => const MainShell(),
        },
      ),
    );
  }
}

