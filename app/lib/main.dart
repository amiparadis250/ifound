import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/services/api_service.dart';
import 'core/services/socket_service.dart';
import 'core/services/push_notification_service.dart';
import 'screens/auth/phone_auth_screen.dart';
import 'screens/auth/verify_otp_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/detail/item_detail_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp();
  MapboxOptions.setAccessToken(dotenv.env['NEXT_PUBLIC_MAPBOX_TOKEN']!);

  // Check if user is already logged in
  final loggedIn = await ApiService.isLoggedIn();
  if (loggedIn) {
    SocketService.instance.connect();
    PushNotificationService.init();
  }

  runApp(MyApp(initialRoute: loggedIn ? '/home' : '/onboarding'));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iFound',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: initialRoute,
      routes: {
        '/onboarding': (_) => const OnboardingScreen(),
        '/phone-auth': (_) => const PhoneAuthScreen(),
        '/verify-otp': (_) => const VerifyOtpScreen(),
        '/home': (_) => const HomeScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/notifications': (_) => const NotificationsScreen(),
        '/item-detail': (_) => const ItemDetailScreen(),
      },
    );
  }
}
