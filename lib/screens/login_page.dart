import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:local_auth/local_auth.dart';

import '../services/biometric_service.dart';
import '../services/secure_storage_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _auth = FirebaseAuth.instance;
  final _bio = BiometricService();
  final _secure = SecureStorageService();
  final _localAuth = LocalAuthentication();

  String email = '';
  String password = '';
  bool _obscurePassword = true;
  bool _enableBiometric = false;
  bool _biometricAvailable = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _initBiometrics();
  }

  Future<void> _initBiometrics() async {
    final supported = await _bio.isSupported();
    final enabled = await _secure.isBiometricEnabled();
    if (mounted) {
      setState(() {
        _biometricAvailable = supported;
        _enableBiometric = enabled;
      });
    }
  }

  Future<void> _loginNormal() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      // Save biometric preference if enabled (NO PASSWORD STORAGE)
      if (_biometricAvailable && _enableBiometric) {
        await _secure.enableBiometric();
      } else {
        await _secure.disableBiometric();
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Welcome back!')),
      );
      Navigator.pushReplacementNamed(context, '/home');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Login failed')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login error: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Biometric login as 2nd factor - checks existing Firebase session only
  Future<void> _loginWithBiometrics() async {
    try {
      if (!_biometricAvailable) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Biometric authentication not available')),
          );
        }
        return;
      }

      // Check if biometric is enabled
      final biometricEnabled = await _secure.isBiometricEnabled();
      if (!biometricEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please login with email and password first to enable biometric login.')),
          );
        }
        return;
      }

      // 1: Check if Firebase session exists
      final user = _auth.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No active session found. Please login with email and password.')),
          );
        }
        return;
      }

      //  2: Verify session is still valid
      try {
        await user.getIdTokenResult(true);
      } on FirebaseAuthException catch (e) {
        debugPrint('Session validation failed: ${e.code} ${e.message}');
        try {
          await _auth.signOut();
        } catch (_) {}
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Session expired. Please login with email and password.')),
          );
        }
        return;
      }

      //  3: Biometric authentication as 2nd factor
      bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: "Use Face ID or Fingerprint to unlock your session",
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (!didAuthenticate) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Biometric authentication failed')),
          );
        }
        return;
      }

      // Success - session is valid and biometric passed
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logged in with biometrics!')),
        );
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Biometric error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 30),
                Image.asset('assets/logo.jpeg', width: 120, height: 120),
                const SizedBox(height: 16),
                const Text("DgMentor", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 40),

                // Email
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: "Email (Gmail)",
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => email = v.trim(),
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Enter email";
                    final isValidGmail = RegExp(r'^[\w.+-]+@gmail\.com$').hasMatch(v);
                    if (!isValidGmail) return 'Only Gmail addresses are allowed';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Password
                TextFormField(
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: "Password",
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  onChanged: (v) => password = v,
                  validator: (v) => (v == null || v.isEmpty) ? "Enter password" : null,
                ),
                const SizedBox(height: 12),

                // Biometric toggle
                if (_biometricAvailable)
                  SwitchListTile(
                    title: const Text('Enable biometric login'),
                    subtitle: const Text('Use Face ID or Fingerprint for future logins'),
                    value: _enableBiometric,
                    onChanged: (val) => setState(() => _enableBiometric = val),
                  ),

                // Normal login button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : () {
                      if (_formKey.currentState!.validate()) {
                        _loginNormal();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    child: _loading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text("Login", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 12),

                // Biometric login button
                ElevatedButton.icon(
                  onPressed: _biometricAvailable ? _loginWithBiometrics : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  icon: const Icon(Icons.fingerprint, color: Colors.white),
                  label: const Text("Login with Biometrics", style: TextStyle(color: Colors.white)),
                ),

                const SizedBox(height: 10),

                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/reset_password'),
                  child: const Text("Forgot Password?", style: TextStyle(color: Colors.deepPurple)),
                ),
                const SizedBox(height: 10),

                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/register'),
                  child: const Text.rich(
                    TextSpan(
                      text: "New User? ",
                      children: [
                        TextSpan(text: "Register.", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}