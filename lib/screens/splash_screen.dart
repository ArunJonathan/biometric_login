import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/biometric_service.dart';
import '../services/secure_storage_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _auth = FirebaseAuth.instance;
  final _bio = BiometricService();
  final _secure = SecureStorageService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    // small delay so splash is visible clearly
    await Future.delayed(const Duration(milliseconds: 600));

    // If there is no user immediately, go to login (but we still check biometric opt-in)
    final user = _auth.currentUser;
    debugPrint('Splash: currentUser=${user?.uid}');

    if (user == null) {
      // No session - go to login
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    // There is a firebase user object. Verify the session by forcing a token refresh.
    // If refresh fails (revoked/expired), require normal login with credentials.
    try {
      // Force refresh token to detect invalid session
      await user.getIdTokenResult(true);
      debugPrint('Splash: token refresh successful - session valid.');

      // Check if user opted into biometric
      final supported = await _bio.isSupported();
      final enabled = await _secure.isBiometricEnabled();

      if (supported && enabled) {
        // Require biometric as 2nd factor before allowing navigation
        final didAuthenticate = await _bio.authenticate(
          localizedReason: "Use Face ID or Fingerprint to unlock your session",
        );

        if (didAuthenticate) {
          // double-check still has valid user after biometric
          final refreshedUser = _auth.currentUser;
          if (refreshedUser != null) {
            if (!mounted) return;
            Navigator.pushReplacementNamed(context, '/home');
            return;
          }
        }

        // If biometric failed or user disappeared, fall-through to login page
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
      } else {
        // Biometric not enabled or not supported — allow direct access
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
        return;
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('Splash: token refresh failed: ${e.code} ${e.message}');
      // session invalid or revoked - sign out and go to login
      try {
        await _auth.signOut();
      } catch (_) {}
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    } catch (e) {
      debugPrint('Splash: unexpected error: $e');
      try {
        await _auth.signOut();
      } catch (_) {}
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(
              image: const AssetImage('assets/logo.jpeg'),
              height: 120,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.error, size: 120, color: Colors.red);
              },
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.green),
          ],
        ),
      ),
    );
  }
}
