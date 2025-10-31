import 'package:bump_bond_flutter_app/auth/MedicationRemindersScreen.dart';
import 'package:bump_bond_flutter_app/screens/babynamedecide/baby_name_screen.dart';
import 'package:bump_bond_flutter_app/screens/learning/education_screen.dart';
import 'package:bump_bond_flutter_app/screens/buttombar/journal_screen.dart';
// import 'package:bump_bond_flutter_app/auth/login_screen.dart'; // Hata diya
import 'package:bump_bond_flutter_app/auth/milestones.dart';
import 'package:bump_bond_flutter_app/auth/moodsymptomtrackerscreen.dart';
// import 'package:bump_bond_flutter_app/auth/onboarding_screen.dart'; // Hata diya
import 'package:bump_bond_flutter_app/screens/buttombar/setting_screen_feture.dart';
import 'package:bump_bond_flutter_app/auth/splash_screen.dart';
import 'package:bump_bond_flutter_app/screens/learning/state_benefits_screen.dart';
import 'package:bump_bond_flutter_app/screens/subscription_plan_screen.dart';
// import 'package:bump_bond_flutter_app/services/auth_service.dart'; // Hata diya
import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart'; // Hata diya
// import 'package:cloud_firestore/cloud_firestore.dart'; // Hata diya
import 'package:shared_preferences/shared_preferences.dart'; // Yeh shayad baaki features ke liye zaroori ho
import 'package:supabase_flutter/supabase_flutter.dart'; // <-- SUPABASE ADD KIYA

// ===== YEH IMPORT ADD KIYA GAYA HAI =====
import 'package:intl/intl.dart';
// =======================================

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // ===== FIREBASE HATA KAR SUPABASE CLIENT ADD KIYA =====
  final supabase = Supabase.instance.client;
  // =======================================================

  Map<String, dynamic>? userDetails;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserDetails();
  }

  // ===== YEH FUNCTION SUPABASE SE DATA LAAYEGA =====
  Future<void> fetchUserDetails() async {
    User? user = supabase.auth.currentUser;
    if (user != null) {
      try {
        // 'profiles' table se data fetch karo
        final data = await supabase
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single(); // .single() use karo, har user ka ek hi profile hota hai

        setState(() {
          userDetails = data; // Yeh DB ka data hai (name, due_date, etc.)

          // Auth se extra data add karo (email, photo)
          userDetails!['email'] = user.email;
          userDetails!['photoUrl'] = user.userMetadata?['avatar_url'] ?? user.userMetadata?['picture'];

          // Agar DB mein naam nahi hai, toh Google ka naam use karo
          if (userDetails!['name'] == null) {
            userDetails!['name'] = user.userMetadata?['full_name'];
          }

          isLoading = false;
        });
      } catch (e) {
        print("Error fetching user details: $e");
        // Agar profile abhi tak nahi bana hai (rare case)
        if (mounted) {
          setState(() {
            userDetails = {
              'email': user.email,
              'photoUrl': user.userMetadata?['avatar_url'] ?? user.userMetadata?['picture'],
              'name': user.userMetadata?['full_name'],
            };
            isLoading = false;
          });
        }
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }
  // ===================================================

  // ===== YEH FUNCTION SUPABASE SE LOGOUT KAREGA (FIXED) =====
  void logout(BuildContext context) async {
    // ✅ Show confirmation dialog aur result ka wait karo
    final bool? didConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Colors.red),
            SizedBox(width: 12),
            Text('Logout'),
          ],
        ),
        content: const Text(
          'Are you sure you want to logout? You will need to login again to access the app.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // Return false
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context, true); // Return true
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    // Agar user ne 'Cancel' dabaya, toh kuch mat karo
    if (didConfirm != true) {
      return;
    }

    // User ne 'Logout' confirm kiya, toh loading dikhao
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFFB794F4)),
      ),
    );

    try {
      // signOut() call karo with timeout to prevent hanging
      await supabase.auth.signOut().timeout(const Duration(seconds: 6));
      // signOut successful — close loading dialog and navigate to Splash
      if (mounted) {
        Navigator.pop(context); // close loading
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const SplashScreen()),
              (route) => false,
        );
      }
    } catch (e) {
      // Agar signout fail hota hai, tab loading dialog band karo aur error dikhao
      if (mounted) {
        Navigator.pop(context); // Loading dialog band karo
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error logging out: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  // ===============================================


  void _openProfileModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProfileEditModal( // Yeh class neeche defined hai
        userDetails: userDetails,
        onSave: () {
          fetchUserDetails(); // Details refresh karo
          Navigator.pop(context); // Modal band karo
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        backgroundColor: const Color(0xFFB794F4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(
          child: CircularProgressIndicator(color: Color(0xFFB794F4)))
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile & Settings Header
              const Text(
                'Profile & Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 20),

              // Profile Card
              GestureDetector(
                onTap: _openProfileModal,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color(0xFFE8D5F2),
                        backgroundImage:
                        // ===== SUPABASE PHOTOURL =====
                        userDetails?['photoUrl'] != null
                            ? NetworkImage(userDetails!['photoUrl'])
                            : null,
                        child: userDetails?['photoUrl'] == null
                            ? const Icon(Icons.person,
                            size: 40, color: Color(0xFFB794F4))
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              // ===== SUPABASE NAME =====
                              userDetails?['name'] ?? 'User Profile',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF2C3E50),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'View and edit your profile',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: Colors.grey[400], size: 24),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ... (Baaki saara UI code aapka same rahega)
              // ...
              // Settings Card
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreenFeture(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8D5F2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.settings_outlined,
                            color: Color(0xFFB794F4), size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Settings',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'App preferences and notifications',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: Colors.grey[400], size: 24),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
              // Tracking & Logs
              const Text(
                'Tracking & Logs',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 12),
              _buildMenuCard(
                icon: Icons.medication_outlined,
                title: 'Medication Tracker',
                subtitle: 'Log your medications',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => MedicationRemindersScreen()));
                },
              ),
              const SizedBox(height: 12),
              _buildMenuCard(
                icon: Icons.trending_up_outlined,
                title: 'Mood Symptom Tracker',
                subtitle: 'Monitor pregnancy symptoms',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => MoodSymptomTrackerScreen()));
                },
              ),
              const SizedBox(height: 12),
              _buildMenuCard(
                icon: Icons.flag_outlined,
                title: 'Milestone Tracker',
                subtitle: 'Track pregnancy milestones',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => MilestoneScreen()));
                },
              ),
              const SizedBox(height: 32),

              // Pregnancy Resources
              const Text(
                'Pregnancy Resources',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 12),
              _buildMenuCard(
                icon: Icons.book_outlined,
                title: 'Educational Resources',
                subtitle: 'Learn about pregnancy',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => EducationScreen()));
                },
              ),
              const SizedBox(height: 12),
              _buildMenuCard(
                icon: Icons.favorite_outline,
                title: 'Love Journal',
                subtitle: 'Write letters to your baby',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => JournalScreen()));
                },
              ),
              const SizedBox(height: 12),
              _buildMenuCard(
                icon: Icons.child_friendly_outlined,
                title: 'Baby Names',
                subtitle: 'Explore baby name ideas',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => BabyNameScreen()));
                },
              ),
              const SizedBox(height: 32),

              // Premium Features
              const Text(
                'Premium Features',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 12),
              _buildMenuCard(
                icon: Icons.card_giftcard_outlined,
                title: 'Government Policy',
                subtitle: 'Discover premium features',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) =>StateBenefitsScreen ()));
                },
              ),
              const SizedBox(height: 12),
              _buildMenuCard(
                icon: Icons.receipt_long_outlined,
                title: 'Pricing',
                subtitle: 'View subscription plans',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => SubscriptionPlansScreen()));
                },
              ),
              const SizedBox(height: 32),

              // Logout Button
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  // ===== LOGOUT BUTTON STYLE CHANGE =====
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red[100]!)
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => logout(context), // ✅ This will trigger logout
                    borderRadius: BorderRadius.circular(16),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded,
                            color: Colors.red, size: 24),
                        SizedBox(width: 12),
                        Text(
                          'Logout',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    // ... (Aapka existing code - No changes)
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8D5F2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFFB794F4), size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400], size: 24),
            ],
          ),
        )
    );
  }
}

// ===== PROFILE EDIT MODAL (SUPABASE KE LIYE UPDATE HO GAYA) =====
class ProfileEditModal extends StatefulWidget {
  final Map<String, dynamic>? userDetails;
  final VoidCallback onSave;

  const ProfileEditModal({
    Key? key,
    this.userDetails,
    required this.onSave,
  }) : super(key: key);

  @override
  State<ProfileEditModal> createState() => _ProfileEditModalState();
}

class _ProfileEditModalState extends State<ProfileEditModal> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  DateTime? selectedDueDate;
  bool isLoading = false;

  // ===== FIREBASE HATA KAR SUPABASE CLIENT ADD KIYA =====
  final supabase = Supabase.instance.client;
  // =======================================================

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(
      text: widget.userDetails?['name'] ?? '', // DB se ya auth se
    );
    emailController = TextEditingController(
      text: widget.userDetails?['email'] ?? '', // Auth se
    );
    if (widget.userDetails?['due_date'] != null) {
      // DB se due_date lo
      selectedDueDate = DateTime.parse(widget.userDetails!['due_date']);
    }
  }

  // ===== YEH FUNCTION SUPABASE MEIN SAVE KAREGA =====
  Future<void> _savProfile() async {
    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      User? user = supabase.auth.currentUser;
      if (user != null) {
        // 'profiles' table ko update karo
        await supabase.from('profiles').update({
          'name': nameController.text,
          'due_date': selectedDueDate?.toIso8601String(), // Date ko string mein save karo
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', user.id); // Sirf current user ka data

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
        widget.onSave(); // SettingsScreen ko refresh karo
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }
  // ===============================================

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ... (UI Code poora same hai)
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Name', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: 'Enter your name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Email', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                enabled: false, // Email edit karna allowed nahi hai
                decoration: InputDecoration(
                  hintText: 'Email',
                  fillColor: Colors.grey[100],
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Due Date', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDueDate ?? DateTime.now().add(Duration(days: 280)),
                    firstDate: DateTime.now().subtract(Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() => selectedDueDate = date);
                  }
                },
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: Color(0xFFB794F4)),
                      const SizedBox(width: 12),
                      Text(
                        selectedDueDate != null
                            ? DateFormat.yMMMd().format(selectedDueDate!) // Better date format
                            : 'Select Due Date',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _savProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB794F4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    'Save Changes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
