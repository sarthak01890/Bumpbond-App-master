// ===== YEH IMPORTS ZAROORI HAIN (CRASH FIX) =====
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
// ===============================================

import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart'; // <-- HATA DIYA

class HealthTrackerScreen extends StatefulWidget {
  const HealthTrackerScreen({Key? key}) : super(key: key);

  @override
  State<HealthTrackerScreen> createState() => _HealthTrackerScreenState();
}

class _HealthTrackerScreenState extends State<HealthTrackerScreen> {
  // ===== SUPABASE CLIENT BANAYA =====
  final supabase = Supabase.instance.client;
  // ==================================

  int? _selectedMood;
  final List<Map<String, dynamic>> _moods = [
    {'emoji': '😊', 'label': 'Great', 'color': const Color(0xFF10B981)},
    {'emoji': '😌', 'label': 'Good', 'color': const Color(0xFF3B82F6)},
    {'emoji': '😐', 'label': 'Okay', 'color': const Color(0xFFF59E0B)},
    {'emoji': '😔', 'label': 'Low', 'color': const Color(0xFFEF4444)},
    {'emoji': '😫', 'label': 'Bad', 'color': const Color(0xFF991B1B)},
  ];

  final List<Map<String, dynamic>> _symptoms = [
    {'name': 'Nausea', 'icon': Icons.sick_outlined},
    {'name': 'Fatigue', 'icon': Icons.bedtime_outlined},
    {'name': 'Headache', 'icon': Icons.psychology_outlined},
    {'name': 'Back pain', 'icon': Icons.accessibility_new_outlined},
    {'name': 'Cramps', 'icon': Icons.favorite_outlined},
    {'name': 'None', 'icon': Icons.check_circle_outline},
  ];

  final Set<String> _selectedSymptoms = {};
  final TextEditingController _notesController = TextEditingController();

  // Firebase CollectionReference HATA DIYA
  // final CollectionReference _healthCollection =
  // FirebaseFirestore.instance.collection('health_tracker');

  void _saveHealthEntry() async {
    if (_selectedMood == null &&
        _selectedSymptoms.isEmpty &&
        _notesController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select at least one field'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // ===== SUPABASE MEIN SAVE KARO =====
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        _showSnackBar('Error: User not logged in', isError: true);
        return;
      }

      await supabase.from('health_tracker').insert({
        'user_id': userId, // User ID add karo
        'mood': _selectedMood,
        'symptoms': _selectedSymptoms.toList(),
        'notes': _notesController.text.trim(),
        // 'timestamp' Supabase automatically 'created_at' mein daal dega
      });

      setState(() {
        _selectedMood = null;
        _selectedSymptoms.clear();
        _notesController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Text('Health entry saved successfully!'),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      _showSnackBar('Error saving entry: ${e.toString()}', isError: true);
    }
    // ===================================
  }

  void _deleteHealthEntry(String id) async {
    // ===== SUPABASE SE DELETE KARO =====
    try {
      await supabase.from('health_tracker').delete().eq('id', id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Entry deleted'),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      _showSnackBar('Error deleting entry: ${e.toString()}', isError: true);
    }
    // ===================================
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }


  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = supabase.auth.currentUser?.id;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Mood & Symptoms'),
        backgroundColor: const Color(0xFFB794F4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mood Section
                  _buildSectionTitle('How are you feeling today?', Icons.mood),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(
                        _moods.length,
                            (index) => GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedMood = index;
                            });
                          },
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _selectedMood == index
                                      ? _moods[index]['color'].withOpacity(0.15)
                                      : const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: _selectedMood == index
                                        ? _moods[index]['color']
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: Text(
                                  _moods[index]['emoji'],
                                  style: const TextStyle(fontSize: 32),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _moods[index]['label'],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: _selectedMood == index
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: _selectedMood == index
                                      ? _moods[index]['color']
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Symptoms Section
                  _buildSectionTitle('Any symptoms?', Icons.health_and_safety),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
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
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(
                          _moods.length,
                              (index) => Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedMood = index;
                                });
                              },
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: _selectedMood == index
                                          ? _moods[index]['color'].withOpacity(0.15)
                                          : const Color(0xFFF9FAFB),
                                      borderRadius: BorderRadius.circular(15),
                                      border: Border.all(
                                        color: _selectedMood == index
                                            ? _moods[index]['color']
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: Text(
                                      _moods[index]['emoji'],
                                      style: const TextStyle(fontSize: 32),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _moods[index]['label'],
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: _selectedMood == index
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: _selectedMood == index
                                          ? _moods[index]['color']
                                          : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Notes Section
                  _buildSectionTitle('Additional Notes', Icons.edit_note),
                  const SizedBox(height: 16),
                  Container(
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
                    child: TextField(
                      controller: _notesController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText:
                        'Any additional notes about how you\'re feeling...',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.all(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB794F4), Color(0xFFA78BFA)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFB794F4).withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _saveHealthEntry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.save_rounded, color: Colors.white),
                          SizedBox(width: 12),
                          Text(
                            'Save Entry',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Health History
                  _buildSectionTitle('Health History', Icons.history),
                  const SizedBox(height: 16),

                  // ===== SUPABASE STREAMBUILDER =====
                  if (userId == null)
                    _buildEmptyState(
                      'Please log in',
                      'Log in to see your health history.',
                      Icons.login,
                    )
                  else
                    StreamBuilder<List<Map<String, dynamic>>>(
                      // 'id' (primary key) ko bhi select karo delete ke liye
                      stream: supabase
                          .from('health_tracker')
                          .stream(primaryKey: ['id'])
                          .eq('user_id', userId) // Sirf aapka data
                          .order('created_at', ascending: false), // Naya upar
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return _buildEmptyState(
                            'Error loading data',
                            snapshot.error.toString(),
                            Icons.error_outline,
                          );
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return _buildEmptyState(
                            'No health entries yet',
                            'Start tracking your health today!',
                            Icons.favorite_border,
                          );
                        }

                        final docs = snapshot.data!;

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data = docs[index];
                            final id = data['id'] as String; // ID le lo
                            final moodIndex = data['mood'] as int?;
                            final mood =
                            moodIndex != null && moodIndex < _moods.length
                                ? _moods[moodIndex]['emoji']
                                : '🙂';
                            final symptoms =
                            List<String>.from(data['symptoms'] ?? []);
                            final notes = data['notes'] ?? '';
                            final timestamp = data['created_at'] as String?;
                            final date = timestamp != null
                                ? DateFormat('MMM dd, yyyy - hh:mm a')
                                .format(DateTime.parse(timestamp).toLocal())
                                : 'Unknown date';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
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
                                leading: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFCE7F3),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child:
                                  Text(mood, style: const TextStyle(fontSize: 28)),
                                ),
                                title: Text(
                                  symptoms.isNotEmpty
                                      ? symptoms.join(', ')
                                      : 'No symptoms',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    if (notes.isNotEmpty)
                                      Text(
                                        notes,
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 13,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(Icons.access_time,
                                            size: 14, color: Colors.grey[500]),
                                        const SizedBox(width: 4),
                                        Text(
                                          date,
                                          style: TextStyle(
                                            color: Colors.grey[500],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Color(0xFFEF4444)),
                                  onPressed: () => _deleteHealthEntry(id), // ID pass karo
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  // ===============================
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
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
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Container(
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
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFCE7F3),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: const Color(0xFFB794F4)),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

