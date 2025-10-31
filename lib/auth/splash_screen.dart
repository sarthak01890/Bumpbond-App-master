import 'dart:async';
import 'package:flutter/material.dart';
// import 'package:bump_bond_flutter_app/models/pregnancy_data.dart'; // <-- HATA DIYA, AB ZAROORAT NAHI
import 'package:bump_bond_flutter_app/auth/onboarding_screen.dart';
import 'package:bump_bond_flutter_app/screens/startduedate/due_date_setup_screen.dart';
import 'package:bump_bond_flutter_app/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  final supabase = Supabase.instance.client;

  // ===== AUTH LISTENER KE LIYE =====
  late final StreamSubscription<AuthState> _authSubscription;
  // ===================================

  @override
  void initState() {
    super.initState();
    _setupAnimations();

    // Pehli baar check karo (jab app khulta hai)
    _checkAuthFlow();

    // ===== AB HAMESHA AUTH CHANGES KO SUNO =====
    _authSubscription = supabase.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;

      // Agar user login hua hai (Google, email link, etc.)
      if (event == AuthChangeEvent.signedIn) {
        // Dobara check karo aur navigate karo
        _checkAuthFlow();
      }

      // Agar user logout hua hai
      if (event == AuthChangeEvent.signedOut) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          );
        }
      }
    });
    // ============================================
  }

  void _setupAnimations() {
    // ... (Aapka existing code - No changes)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  // ===== YEH FUNCTION POORA UPDATE HO GAYA HAI =====
  Future<void> _checkAuthFlow() async {
    // Thoda delay taaki Supabase session load kar sake
    await Future.delayed(const Duration(milliseconds: 100));

    final user = supabase.auth.currentUser;

    if (!mounted) return;

    // ✅ Case 1: User is logged in
    if (user != null) {
      // SharedPreferences ki jagah Supabase DB se check karo
      try {
        final data = await supabase
            .from('profiles')
            .select('due_date') // Sirf due_date check karna hai
            .eq('id', user.id)
            .maybeSingle(); // .single() error dega agar data nahi hai

        if (!mounted) return;

        // Agar data hai, aur usmein 'due_date' bhi hai
        if (data != null && data['due_date'] != null) {
          // ✅ User has completed setup → Go to Home
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainScreen()),
          );
        } else {
          // ✅ User logged in but hasn't set due date → Go to Setup
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DueDateSetupScreen()),
          );
        }
      } catch (e) {
        // Koi error aaye toh user ko setup screen pe bhej do
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DueDateSetupScreen()),
          );
        }
      }
    } else {
      // ✅ Case 2: User is NOT logged in
      // Yahaan OnboardingScreen pe bhej do, jaisa pehle tha
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }
  // ====================================================

  @override
  void dispose() {
    _controller.dispose();
    _authSubscription.cancel(); // <-- Listener ko band karna zaroori hai
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ... (Aapka UI Code poora same rahega)
    // ...
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB794F4), Color(0xFF9C7ECE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Icon
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.favorite,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // App Name
                  const Text(
                    "Bump Bond",
                    style: TextStyle(
                      fontSize: 36,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tagline
                  const Text(
                    "AI-Powered Pregnancy Companion",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 50),

                  // Loading Indicator
                  const SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}