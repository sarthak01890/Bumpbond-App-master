import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart'; // <-- HATA DIYA
// import 'package:firebase_auth/firebase_auth.dart'; // <-- HATA DIYA
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // <-- ADD KIYA

class MilestoneScreen extends StatefulWidget {
  const MilestoneScreen({Key? key}) : super(key: key);

  @override
  State<MilestoneScreen> createState() => _MilestoneScreenState();
}

class _MilestoneScreenState extends State<MilestoneScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _milestoneController = TextEditingController();

  // ===== SUPABASE CLIENT =====
  final supabase = Supabase.instance.client;
  // ===========================

  // Firebase auth aur collection reference HATA DIYA
  // final FirebaseAuth _auth = FirebaseAuth.instance;
  // late CollectionReference _milestoneCollection;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    // Firebase user check HATA DIYA
    // final user = _auth.currentUser;
    // if (user != null) {
    //   _milestoneCollection = FirebaseFirestore.instance
    //       .collection('users')
    //       .doc(user.uid)
    //       .collection('milestones');
    // }

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _milestoneController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // ===== SUPABASE ADD FUNCTION =====
  void _addMilestone() async {
    final text = _milestoneController.text.trim();
    if (text.isEmpty) {
      _showSnackBar('Please enter a milestone', isError: true);
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      _showSnackBar('User not logged in', isError: true);
      return;
    }

    try {
      await supabase.from('milestones').insert({
        'title': text,
        'completed': false,
        'user_id': user.id,
        // 'created_at' (timestamp) database khud daal dega
      });

      _milestoneController.clear();
      _showSnackBar('Milestone added successfully!');

    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', isError: true);
    }
  }
  // =================================

  // ===== SUPABASE TOGGLE FUNCTION =====
  void _toggleMilestone(String id, bool currentStatus) async {
    try {
      await supabase
          .from('milestones')
          .update({'completed': !currentStatus})
          .eq('id', id);
    } catch (e) {
      _showSnackBar('Error updating: ${e.toString()}', isError: true);
    }
  }
  // ===================================

  // ===== SUPABASE DELETE FUNCTION =====
  void _deleteMilestone(String id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444)),
            SizedBox(width: 12),
            Text('Delete Milestone?'),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete this milestone? This action cannot be undone.',
          style: TextStyle(color: Color(0xFF6B7280)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              try {
                await supabase.from('milestones').delete().eq('id', id);
                Navigator.pop(context);
                _showSnackBar('Milestone deleted');
              } catch (e) {
                Navigator.pop(context);
                _showSnackBar('Error deleting: ${e.toString()}', isError: true);
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
  // ===================================

  // ===== SUPABASE EDIT FUNCTION =====
  void _editMilestone(String id, String currentTitle) {
    final TextEditingController editController =
    TextEditingController(text: currentTitle);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF5F7), Color(0xFFFFE5EC)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB794F4), Color(0xFFB794F4)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 16),
              const Text(
                'Edit Milestone',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: editController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Milestone',
                  hintText: 'Update your milestone',
                  prefixIcon: const Icon(Icons.flag, color: Color(0xFFB794F4)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                    const BorderSide(color: Color(0xFFB794F4), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF6B7280),
                        side: const BorderSide(color: Color(0xFFE5E7EB)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB794F4),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final newTitle = editController.text.trim();
                        if (newTitle.isNotEmpty) {
                          try {
                            await supabase
                                .from('milestones')
                                .update({'title': newTitle})
                                .eq('id', id);
                            Navigator.pop(context);
                            _showSnackBar('Milestone updated!');
                          } catch (e) {
                            Navigator.pop(context);
                            _showSnackBar('Error updating: ${e.toString()}', isError: true);
                          }
                        }
                      },
                      child: const Text('Update'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  // =================================

  void _showSnackBar(String message, {bool isError = false}) {
    // ... (Aapka existing code - No changes)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFEF4444) : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ===== SUPABASE USER CHECK =====
    final user = supabase.auth.currentUser;
    if (user == null) {
      // Agar user login nahi hai, toh message dikhao
      return Scaffold(
        appBar: AppBar(title: const Text('Milestones')),
        body: const Center(
          child: Text('Please log in to view milestones.'),
        ),
      );
    }
    // ===============================

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFB794F4), Color(0xFFB794F4)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Milestones',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Track your pregnancy journey',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // ===== SUPABASE STREAMBUILDER (HEADER STATS) =====
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: supabase
                        .from('milestones')
                        .stream(primaryKey: ['id'])
                        .eq('user_id', user.id), // Sirf current user ka data
                    builder: (context, snapshot) {
                      int total = 0;
                      int completed = 0;
                      if (snapshot.hasData) {
                        final docs = snapshot.data!;
                        total = docs.length;
                        completed = docs
                            .where((doc) => doc['completed'] == true)
                            .length;
                      }
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(
                                Icons.flag_rounded, '$total', 'Total'),
                            Container(
                              width: 1,
                              height: 30,
                              color: Colors.white.withOpacity(0.3),
                            ),
                            _buildStatItem(Icons.check_circle_rounded,
                                '$completed', 'Completed'),
                            Container(
                              width: 1,
                              height: 30,
                              color: Colors.white.withOpacity(0.3),
                            ),
                            _buildStatItem(Icons.pending_actions_rounded,
                                '${total - completed}', 'Pending'),
                          ],
                        ),
                      );
                    },
                  ),
                  // ===============================================
                ],
              ),
            ),

            // Add Milestone Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withOpacity(0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _milestoneController,
                        decoration: InputDecoration(
                          hintText: 'Add new milestone...',
                          hintStyle:
                          const TextStyle(color: Color(0xFF9CA3AF)),
                          prefixIcon: const Icon(Icons.add_task,
                              color: Color(0xFFB794F4)),
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (_) => _addMilestone(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFB794F4), Color(0xFFB794F4)],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFB794F4).withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: _addMilestone,
                          child: const Icon(Icons.add_rounded,
                              color: Colors.white, size: 28),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Milestones List
            Expanded(
              // ===== SUPABASE STREAMBUILDER (LIST) =====
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: supabase
                    .from('milestones')
                    .stream(primaryKey: ['id'])
                    .eq('user_id', user.id) // Sirf current user ka data
                    .order('created_at', ascending: false), // Naya upar
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child:
                      CircularProgressIndicator(color: Color(0xFFB794F4)),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFFB794F4).withOpacity(0.2),
                                  const Color(0xFFB794F4).withOpacity(0.2),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(60),
                            ),
                            child: const Icon(
                              Icons.emoji_events_outlined,
                              size: 60,
                              color: Color(0xFFB794F4),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'No milestones yet',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Add your first milestone above',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final docs = snapshot.data!; // Yeh ab List<Map> hai

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index];
                      final id = data['id'] as String;
                      final title = data['title'] ?? '';
                      final completed = data['completed'] ?? false;
                      final timestamp = data['created_at'] as String?; // 'created_at'

                      String formattedDate = '';
                      if (timestamp != null) {
                        // Supabase string ko DateTime mein parse karo
                        formattedDate = DateFormat('MMM dd, yyyy')
                            .format(DateTime.parse(timestamp).toLocal());
                      }

                      return Dismissible(
                        key: Key(id), // 'doc.id' ki jagah 'id'
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF10B981), Color(0xFF059669)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.centerLeft,
                          child:
                          const Icon(Icons.edit, color: Colors.white, size: 28),
                        ),
                        secondaryBackground: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.centerRight,
                          child: const Icon(Icons.delete,
                              color: Colors.white, size: 28),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.endToStart) {
                            _deleteMilestone(id); // 'doc.id' ki jagah 'id'
                          } else if (direction ==
                              DismissDirection.startToEnd) {
                            _editMilestone(id, title); // 'doc.id' ki jagah 'id'
                          }
                          return false;
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: completed
                                ? Border.all(
                                color: const Color(0xFF10B981), width: 2)
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: completed
                                    ? const Color(0xFF10B981).withOpacity(0.1)
                                    : Colors.pink.withOpacity(0.08),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => _toggleMilestone(id, completed), // 'doc.id'
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        gradient: completed
                                            ? const LinearGradient(
                                          colors: [
                                            Color(0xFF10B981),
                                            Color(0xFF059669)
                                          ],
                                        )
                                            : LinearGradient(
                                          colors: [
                                            const Color(0xFFFF6B9D)
                                                .withOpacity(0.2),
                                            const Color(0xFFFE8FAB)
                                                .withOpacity(0.2),
                                          ],
                                        ),
                                        borderRadius:
                                        BorderRadius.circular(15),
                                      ),
                                      child: Icon(
                                        completed
                                            ? Icons.check_circle_rounded
                                            : Icons.radio_button_unchecked,
                                        color: completed
                                            ? Colors.white
                                            : const Color(0xFFFF6B9D),
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: completed
                                                  ? const Color(0xFF10B981)
                                                  : const Color(0xFF1F2937),
                                              decoration: completed
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                          if (formattedDate.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.calendar_today,
                                                  size: 12,
                                                  color: Color(0xFF9CA3AF),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  formattedDate,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Color(0xFF9CA3AF),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    PopupMenuButton(
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                      ),
                                      icon: const Icon(Icons.more_vert,
                                          color: Color(0xFF9CA3AF)),
                                      itemBuilder: (context) => [
                                        PopupMenuItem(
                                          child: const Row(
                                            children: [
                                              Icon(Icons.edit,
                                                  color: Color(0xFF10B981),
                                                  size: 20),
                                              SizedBox(width: 12),
                                              Text('Edit'),
                                            ],
                                          ),
                                          onTap: () {
                                            Future.delayed(
                                                Duration.zero,
                                                    () => _editMilestone(
                                                    id, title)); // 'doc.id'
                                          },
                                        ),
                                        PopupMenuItem(
                                          child: const Row(
                                            children: [
                                              Icon(Icons.delete,
                                                  color: Color(0xFFEF4444),
                                                  size: 20),
                                              SizedBox(width: 12),
                                              Text('Delete'),
                                            ],
                                          ),
                                          onTap: () {
                                            Future.delayed(
                                                Duration.zero,
                                                    () => _deleteMilestone(
                                                    id)); // 'doc.id'
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            // ===============================================
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    // ... (Aapka existing code - No changes)
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
