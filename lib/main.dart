import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

import 'screens/login_page.dart';
import 'screens/register_page.dart';
import 'screens/home_page.dart';
import 'screens/reset_password_page.dart';
import 'screens/email_page.dart';
import 'screens/message_page.dart';
import 'screens/notification_page.dart';
import 'screens/splash_screen.dart';
import 'screens/profile_page.dart';
import 'screens/module_detail_page.dart';
import 'screens/assessment_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // This call is for web. 
    try {
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
      print('FirebaseAuth: Persistence set to LOCAL (web-friendly).');
    } catch (e) {
      // For mobile platforms setPersistence throws or is ignored; silence it.
      print('FirebaseAuth: setPersistence not applicable on this platform: $e');
    }

    print('Firebase initialized.');
  } catch (e) {
    print('Firebase initialization error: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'User Auth App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/reset_password': (context) => const ResetPasswordPage(),
        '/messages': (context) => const MessagePage(),
        '/email': (context) => const EmailPage(),
        '/notifications': (context) => const NotificationPage(),
        '/profile': (context) => const ProfilePage(),
        '/module_detail': (context) => const ModuleDetailPage(moduleTitle: "Demo"),
        '/assessment': (context) => AssessmentPage(
              quizData: const [],
              courseTitle: "Demo",
            ),
      },
    );
  }
}
