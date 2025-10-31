// ===== Supabase Import =====
import 'package:supabase_flutter/supabase_flutter.dart';
// ===========================

import 'dart:typed_data';
import 'dart:convert';
import 'package:bump_bond_flutter_app/auth/setting_screen.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:bump_bond_flutter_app/screens/learning/education_screen.dart';
import 'package:bump_bond_flutter_app/auth/health_tracker_screen.dart';
import 'package:bump_bond_flutter_app/screens/buttombar/home_screen.dart';
import 'package:bump_bond_flutter_app/screens/buttombar/journal_screen.dart';
import 'package:bump_bond_flutter_app/auth/splash_screen.dart'; // <-- Humara agla target
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:firebase_core/firebase_core.dart'; // <-- HATA DIYA
// import 'firebase_options.dart'; // <-- HATA DIYA
import 'screens/chatscreen ai/chat_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'models/journal_entry.dart';
// import 'package:firebase_messaging/firebase_messaging.dart'; // <-- HATA DIYA


const String journalBoxName = 'journal_box';
const String secureKeyName = 'hive_enc_key';

/// Generate or fetch encryption key safely
Future<Uint8List> _getEncryptionKey() async {
  // ... (Aapka existing code - No changes)
  final secureStorage = const FlutterSecureStorage();

  String? existing = await secureStorage.read(key: secureKeyName);

  if (existing != null) {
    return base64Url.decode(existing);
  } else {
    final key = Hive.generateSecureKey();
    final encoded = base64Url.encode(key);
    await secureStorage.write(key: secureKeyName, value: encoded);
    return Uint8List.fromList(key);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // await Firebase.initializeApp(); // <-- HATA DIYA

  // ===== YEH SUPABASE CODE HAI =====
  await Supabase.initialize(
    // Apne Supabase project ki URL yahaan daalo
    url: 'https://wzgxfapiohuvmvmrssao.supabase.co',

    // Apne Supabase project ki ANON KEY yahaan daalo
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Ind6Z3hmYXBpb2h1dm12bXJzc2FvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjExNTAzNTgsImV4cCI6MjA3NjcyNjM1OH0.AUYPGQkFJ5lu_N2oFEUWtyIfY1-eXCi91cXET3ccRfQ',

    // Google Sign-In ke liye yeh zaroori hai
  );
  // ======================================

  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler); // <-- HATA DIYA

  // Aapka Hive setup (Existing)
  await Hive.initFlutter();
  Hive.registerAdapter(JournalEntryAdapter());

  // Encryption Key setup (Existing)
  final encryptionKey = await _getEncryptionKey();
  await Hive.openBox<JournalScreen>(
    journalBoxName,
    encryptionCipher: HiveAesCipher(encryptionKey),
  );

  // Timezone setup (Existing)
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Kolkata')); // <-- Make sure 'Asia/Kolkata' hai

  /* <-- HATA DIYA
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  */

  runApp(const MyApp());
}

/* <-- HATA DIYA
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Background Message: ${message.notification?.title}");
}
*/

class MyApp extends StatelessWidget {
  // ... (Aapka existing code - No changes)
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Bump Bond",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
      ),
      home: const SplashScreen(), // <-- Yahaan se shuru hoga
    );
  }
}


class MainScreen extends StatefulWidget {
  // ... (Aapka existing code - No changes)
  const MainScreen({Key? key}) : super(key: key);
  // ... (Baaki poora code same)
  // ...
  // ...
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // ... (Aapka existing code - No changes)
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  final List<Widget> _screens = [
    const HomeScreen(),
    const HealthTrackerScreen(),
    const EducationScreen(),
    const JournalScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // ... (Aapka existing code - No changes)
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_rounded, 'Home', 0),
              _buildNavItem(Icons.favorite_rounded, 'Tracker', 1),
              _buildNavItem(Icons.school_rounded, 'Learn', 2),
              _buildNavItem(Icons.book_rounded, 'Journal', 3),
              _buildNavItem(Icons.menu_rounded, 'Menu', 5, isMenu: true),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, {bool isMenu = false}) {
    // ... (Aapka existing code - No changes)
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        if (isMenu) {
          // Open Settings screen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          );
        } else {
          setState(() {
            _selectedIndex = index;
          });
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: !isMenu && isSelected
              ? const LinearGradient(
            colors: [Color(0xFFB794F4), Color(0xFFB794F4)],
          )
              : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: !isMenu && isSelected ? Colors.white : Colors.grey,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: !isMenu && isSelected ? Colors.white : Colors.grey,
                fontSize: 10,
                fontWeight: !isMenu && isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}