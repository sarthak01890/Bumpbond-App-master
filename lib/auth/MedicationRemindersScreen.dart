import 'package:flutter/material.dart';
// ===== FIX: 'package:' add kiya =====
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// ===================================
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:supabase_flutter/supabase_flutter.dart'; // <-- SUPABASE IMPORT

class MedicationRemindersScreen extends StatefulWidget {
  const MedicationRemindersScreen({Key? key}) : super(key: key);

  @override
  State<MedicationRemindersScreen> createState() => _MedicationRemindersScreenState();
}

class _MedicationRemindersScreenState extends State<MedicationRemindersScreen> {
  final TextEditingController _medNameController = TextEditingController();
  final TextEditingController _medTimeController = TextEditingController();

  // ===== SUPABASE CLIENT =====
  final supabase = Supabase.instance.client;
  // ===========================

  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    // Notification setup (Aapka existing code - Bilkul Sahi!)
    tz.initializeTimeZones();
    // ===== FIX 1: Typo 'KKolkata' ko 'Kolkata' kiya =====
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    // ==================================================

    var androidInit = const AndroidInitializationSettings('@mipmap/ic_launcher');
    var iosInit = const DarwinInitializationSettings();
    var initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
    flutterLocalNotificationsPlugin.initialize(initSettings);
  }

  // ===== SUPABASE FUNCTION =====
  void _toggleMedication(String id, bool currentStatus) async {
    try {
      await supabase
          .from('medications')
          .update({'taken': !currentStatus}).eq('id', id);
    } catch (e) {
      _showErrorSnackBar('Error updating status: ${e.toString()}');
    }
  }

  // ===== SUPABASE FUNCTION =====
  void _deleteMedication(String id) async {
    try {
      await supabase.from('medications').delete().eq('id', id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Medication deleted'),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      _showErrorSnackBar('Error deleting: ${e.toString()}');
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _addMedication() async {
    TimeOfDay? selectedTime;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.medication, color: Color(0xFFB794F4)),
              SizedBox(width: 12),
              Text('Add Medication'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _medNameController,
                decoration: InputDecoration(
                  labelText: 'Medication Name',
                  prefixIcon: const Icon(Icons.local_pharmacy, color: Color(0xFFB794F4)),
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (time != null) {
                    selectedTime = time;
                    if (mounted) {
                      _medTimeController.text = time.format(context);
                    }
                  }
                },
                child: AbsorbPointer(
                  child: TextField(
                    controller: _medTimeController,
                    decoration: InputDecoration(
                      labelText: 'Time (tap to select)',
                      prefixIcon: const Icon(Icons.access_time, color: Color(0xFFB794F4)),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _medNameController.clear();
                _medTimeController.clear();
                Navigator.pop(context);
              },
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              // ===== SUPABASE FUNCTION =====
              onPressed: () async {
                final name = _medNameController.text.trim();
                final userId = supabase.auth.currentUser?.id;

                if (name.isNotEmpty && selectedTime != null && userId != null) {
                  try {
                    await supabase.from('medications').insert({
                      'user_id': userId,
                      'name': name,
                      'time': _medTimeController.text,
                      'taken': false,
                    });

                    // Schedule local notification (Aapka existing code)
                    await scheduleMedicationReminder(name, selectedTime!);

                    _medNameController.clear();
                    _medTimeController.clear();
                    if (mounted) Navigator.pop(context);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Medication reminder added!'),
                          backgroundColor: const Color(0xFF10B981),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    }
                  } catch (e) {
                    _showErrorSnackBar('Error saving: ${e.toString()}');
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')),
                  );
                }
              },
              // ===========================
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB794F4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> scheduleMedicationReminder(String medName, TimeOfDay time) async {
    // ... (Aapka existing code - No changes)
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'med_channel',
      'Medication Reminder',
      channelDescription: 'Reminder for taking medications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails notificationDetails =
    NotificationDetails(android: androidDetails);

    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await flutterLocalNotificationsPlugin.zonedSchedule(
      medName.hashCode,
      'Medication Reminder',
      'Time to take $medName 💊',
      scheduledTime,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  void dispose() {
    _medNameController.dispose();
    _medTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = supabase.auth.currentUser?.id;

    // Agar user logged in nahi hai, toh empty state dikhao
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Medication Reminders')),
        body: const Center(child: Text('Please login to see reminders.')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        toolbarHeight: 80,
        title: const Text('Medication Reminders'),
        backgroundColor: const Color(0xFFB794F4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white, size: 28),
                onPressed: _addMedication,
              ),
            ),
          ),
        ],
      ),
      // ===== SUPABASE STREAMBUILDER =====
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase
            .from('medications')
            .stream(primaryKey: ['id']) // 'id' ko primary key bataya
            .eq('user_id', userId) // Sirf current user ka data
            .order('created_at', ascending: false), // Order by
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFB794F4)),
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final meds = snapshot.data ?? [];

          if (meds.isEmpty) {
            return _buildEmptyState();
          }

          // Separate taken and not taken medications
          final notTaken = meds.where((med) => med['taken'] != true).toList();
          final taken = meds.where((med) => med['taken'] == true).toList();

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (notTaken.isNotEmpty) ...[
                    _buildSectionTitle('Pending', Icons.schedule),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: notTaken.length,
                      itemBuilder: (context, index) {
                        return _buildMedicationCard(notTaken[index], false);
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (taken.isNotEmpty) ...[
                    _buildSectionTitle('Completed Today', Icons.check_circle_outline),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: taken.length,
                      itemBuilder: (context, index) {
                        return _buildMedicationCard(taken[index], true);
                      },
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
      // =================================
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    // ... (Aapka existing code - No changes)
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFB794F4), Color(0xFFB794F4)],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _buildMedicationCard(Map<String, dynamic> med, bool isCompleted) {
    // ... (Aapka existing code - No changes)
    final data = med; // Data ab seedha 'med' hai
    final name = data['name'] ?? '';
    final time = data['time'] ?? '';
    final taken = data['taken'] ?? false;
    // ===== FIX 2: ID ko nullable String banaya aur check kiya =====
    final id = data['id'] as String?;
    // ========================================================

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: taken ? const Color(0xFF10B981).withOpacity(0.3) : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: GestureDetector(
          // ===== FIX 2: Null check add kiya =====
          onTap: () {
            if (id != null) {
              _toggleMedication(id, taken);
            }
          },
          // ======================================
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: taken
                  ? const Color(0xFF10B981).withOpacity(0.1)
                  : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              taken ? Icons.check_circle : Icons.radio_button_unchecked,
              color: taken ? const Color(0xFF10B981) : Colors.grey,
              size: 32,
            ),
          ),
        ),
        title: Text(
          name,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            decoration: taken ? TextDecoration.lineThrough : null,
            color: taken ? Colors.grey : const Color(0xFF1F2937),
          ),
        ),
        subtitle: Row(
          children: [
            const Icon(Icons.access_time, size: 16, color: Color(0xFFB794F4)),
            const SizedBox(width: 6),
            Text(
              time,
              style: const TextStyle(
                color: Color(0xFFB794F4),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
          // ===== FIX 2: Null check add kiya =====
          onPressed: () {
            if (id != null) {
              _deleteMedication(id);
            }
          },
          // ======================================
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    // ... (Aapka existing code - No changes)
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE7F3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medication_outlined,
                  size: 48,
                  color: Color(0xFFB794F4),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'No medications added',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add reminders for your medications',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _addMedication,
                icon: const Icon(Icons.add),
                label: const Text('Add Medication'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB794F4),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

