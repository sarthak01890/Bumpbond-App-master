import 'package:flutter/material.dart';
import '../../models/pregnancy_data.dart';
import 'package:bump_bond_flutter_app/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // <-- SUPABASE IMPORT

class BabyNicknameScreen extends StatefulWidget {
  final PregnancyData pregnancyData;

  const BabyNicknameScreen({Key? key, required this.pregnancyData}) : super(key: key);

  @override
  State<BabyNicknameScreen> createState() => _BabyNicknameScreenState();
}

class _BabyNicknameScreenState extends State<BabyNicknameScreen> {
  final TextEditingController _nicknameController = TextEditingController();
  bool _isLoading = false;
  final supabase = Supabase.instance.client; // <-- SUPABASE CLIENT

  final List<String> _suggestions = [
    'Little One', 'Baby Bean', 'Sweetpea', 'Peanut',
    'Sunshine', 'Angel', 'Nugget', 'Bub', 'Munchkin',
    'Cupcake', 'Buttercup', 'Sprout', 'Bubba', 'Love Bug'
  ];

  // ===== YEH FUNCTION UPDATE HO GAYA (SUPABASE) =====
  Future<void> _saveAndContinue() async {
    final nickname = _nicknameController.text.trim();

    if (nickname.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a nickname for your baby'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: Not logged in!'), backgroundColor: Colors.red),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // 'profiles' table mein 'baby_nickname' ko update karo
      await supabase.from('profiles').update({
        'baby_nickname': nickname,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', user.id); // Sirf current user ke liye

      if (!mounted) return;

      // ✅ Navigate to home screen
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
            (route) => false,
      );

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving nickname: $e'), backgroundColor: Colors.red),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  // ===== YEH FUNCTION BHI UPDATE HO GAYA (SUPABASE) =====
  void _skipForNow() async {
    setState(() => _isLoading = true);

    // Default nickname 'Baby' set karo
    _nicknameController.text = 'Baby';
    await _saveAndContinue(); // Save & Continue wala function call kar do
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ... (Aapka UI Code poora same rahega)
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
// ... existing code ...
        title: const Text('Name Your Baby'),
        backgroundColor: const Color(0xFFB794F4),
        elevation: 0,
// ... existing code ...
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
// ... existing code ...
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
// ... existing code ...
          children: [
            const SizedBox(height: 20),
            Container(
// ... existing code ...
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
// ... existing code ...
                    const Color(0xFFB794F4).withOpacity(0.2),
                    const Color(0xFFFCE7F3).withOpacity(0.3),
                  ],
                ),
// ... existing code ...
                borderRadius: BorderRadius.circular(60),
              ),
              child: Center(
                child: Text(
                  widget.pregnancyData.babyEmoji, // Yeh emoji pichhli screen se aa raha hai
// ... existing code ...
                  style: const TextStyle(fontSize: 60),
                ),
              ),
            ),
            const SizedBox(height: 24),
// ... existing code ...
            const Text(
              'Give your baby a nickname! 👶',
              style: TextStyle(
// ... existing code ...
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
// ... existing code ...
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
// ... existing code ...
            Text(
              'This nickname will appear throughout the app.\nYou can change it anytime.',
              style: TextStyle(
// ... existing code ...
                fontSize: 15,
                color: Colors.grey[600],
                height: 1.5,
// ... existing code ...
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
// ... existing code ...
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
// ... existing code ...
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
// ... existing code ...
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
// ... existing code ...
                  ),
                ],
              ),
              child: TextField(
// ... existing code ...
                controller: _nicknameController,
                textAlign: TextAlign.center,
                style: const TextStyle(
// ... existing code ...
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB794F4),
// ... existing code ...
                ),
                decoration: InputDecoration(
                  hintText: 'Enter nickname...',
// ... existing code ...
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontWeight: FontWeight.normal,
// ... existing code ...
                  ),
                  prefixIcon: const Icon(
                    Icons.favorite,
// ... existing code ...
                    color: Color(0xFFB794F4),
                  ),
                  border: OutlineInputBorder(
// ... existing code ...
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
// ... existing code ...
                    horizontal: 20,
                    vertical: 18,
                  ),
// ... existing code ...
                ),
              ),
            ),
            const SizedBox(height: 32),
// ... existing code ...
            const Text(
              'Popular Suggestions',
              style: TextStyle(
// ... existing code ...
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
// ... existing code ...
              ),
            ),
            const SizedBox(height: 16),
// ... existing code ...
            Wrap(
              spacing: 10,
              runSpacing: 10,
// ... existing code ...
              alignment: WrapAlignment.center,
              children: _suggestions.map((name) {
                return Material(
// ... existing code ...
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
// ... existing code ...
                      _nicknameController.text = name;
                    },
                    borderRadius: BorderRadius.circular(25),
// ... existing code ...
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
// ... existing code ...
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
// ... existing code ...
                        color: const Color(0xFFFCE7F3),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
// ... existing code ...
                          color: const Color(0xFFB794F4).withOpacity(0.3),
                          width: 1,
                        ),
// ... existing code ...
                      ),
                      child: Text(
                        name,
// ... existing code ...
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
// ... existing code ...
                          color: Color(0xFFB794F4),
                        ),
                      ),
                    ),
// ... existing code ...
                  ),
                );
              }).toList(),
// ... existing code ...
            ),
            const SizedBox(height: 40),
            ElevatedButton(
// ... existing code ...
              onPressed: _isLoading ? null : _saveAndContinue,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
// ... existing code ...
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
// ... existing code ...
                backgroundColor: const Color(0xFFB794F4),
                elevation: 3,
              ),
// ... existing code ...
              child: _isLoading
                  ? const SizedBox(
                height: 24,
// ... existing code ...
                width: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
// ... existing code ...
                  strokeWidth: 2.5,
                ),
              )
// ... existing code ...
                  : const Text(
                'Continue',
                style: TextStyle(
// ... existing code ...
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
// ... existing code ...
                ),
              ),
            ),
            const SizedBox(height: 12),
// ... existing code ...
            TextButton(
              onPressed: _isLoading ? null : _skipForNow,
              child: Text(
// ... existing code ...
                'Skip for now',
                style: TextStyle(
                  fontSize: 16,
// ... existing code ...
                  color: Colors.grey[600],
                  decoration: TextDecoration.underline,
                ),
// ... existing code ...
              ),
            ),
          ],
        ),
      ),
    );
  }
}
