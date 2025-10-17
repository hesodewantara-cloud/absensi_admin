import 'package:absensi_admin/screens/login_screen.dart';
import 'package:absensi_admin/screens/main_screen.dart';
import 'package:absensi_admin/services/auth_service.dart';
import 'package:absensi_admin/services/security_service.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();
  final SecurityService _securityService = SecurityService();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Wait for a short duration to show the splash screen
    await Future.delayed(const Duration(seconds: 1));

    // Check for mock locations
    final isMocked = await _securityService.isMockLocationEnabled();
    if (isMocked && mounted) {
      _showMockLocationWarning();
      return; // Stop further execution
    }

    // If not mocked, proceed with authentication check
    _redirect();
  }

  void _showMockLocationWarning() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Security Alert'),
        content: const Text('Fake GPS or mock location is detected. Please disable this feature in your device settings to continue.'),
        actions: [
          TextButton(
            onPressed: () {
              // Re-check when the user says they've disabled it
              _initializeApp();
            },
            child: const Text('I have disabled it'),
          ),
        ],
      ),
    );
  }


  Future<void> _redirect() async {
    final user = _authService.currentUser;
    if (user != null) {
      final userRole = await _authService.getUserRole(user.id);
      if (userRole == 'admin' && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        await _authService.signOut();
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      }
    } else {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}