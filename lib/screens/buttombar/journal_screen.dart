// ===== SUPABASE IMPORTS =====
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bump_bond_flutter_app/main.dart'; // <-- MainScreen ke liye
// ============================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart'; // <-- HATA DIYA
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
// import 'dart:convert'; // <-- HATA DIYA

class JournalScreen extends StatefulWidget {
  const JournalScreen({Key? key}) : super(key: key);

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> with SingleTickerProviderStateMixin {
  // ===== SUPABASE CLIENT =====
  final supabase = Supabase.instance.client;
  // ===========================

  List<JournalEntry> _entries = [];
  bool _isLoading = true; // Page loading state
  late AnimationController _animationController;
  final ImagePicker _imagePicker = ImagePicker();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isRecording = false;
  bool _isPlaying = false;
  String? _currentPlayingId;
  bool _isDialogLoading = false; // Dialog loading state

  // Lavender color palette
  static const Color primaryLavender = Color(0xFF7C3AED);
  static const Color lightLavender = Color(0xFFF3E8FF);
  static const Color darkLavender = Color(0xFF6D28D9);
  static const Color accentLavender = Color(0xFFA78BFA);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _loadEntriesFromSupabase(); // <-- Function badal gaya
  }

  @override
  void dispose() {
    _animationController.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  // ===== DATA SUPABASE SE LOAD HOGA =====
  Future<void> _loadEntriesFromSupabase() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final userId = supabase.auth.currentUser!.id;
      final data = await supabase
          .from('journals')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false); // Sabse naya upar

      if (mounted) {
        setState(() {
          _entries = data.map((e) => JournalEntry.fromJson(e)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar("Error loading entries: ${e.toString()}");
        setState(() => _isLoading = false);
      }
    }
  }
  // ======================================

  // ===== SharedPreferences waala function HATA DIYA =====
  // Future<void> _saveEntries() async { ... }
  // ===================================================

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }


  // Pick image from gallery
  Future<void> _pickImage(Function(String) onImagePicked) async {
    // ... (Aapka existing code - No changes)
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        // Hum ab file save nahi kar rahe, bas path return kar rahe
        onImagePicked(image.path);
      }
    } catch (e) {
      print('Error picking image: $e');
      if (mounted) {
        _showErrorSnackBar('Error picking image');
      }
    }
  }

  // Take picture from camera
  Future<void> _takePicture(Function(String) onImagePicked) async {
    // ... (Aapka existing code - No changes)
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        onImagePicked(image.path);
      }
    } catch (e) {
      print('Error taking picture: $e');
      if (mounted) {
        _showErrorSnackBar('Error taking picture');
      }
    }
  }

  // Start audio recording
  Future<void> _startRecording() async {
    // ... (Aapka existing code - No changes)
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final path = '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _audioRecorder.start(const RecordConfig(), path: path);
        setState(() => _isRecording = true);
      }
    } catch (e) {
      print('Error starting recording: $e');
    }
  }

  // Stop audio recording
  Future<String?> _stopRecording() async {
    // ... (Aapka existing code - No changes)
    try {
      final path = await _audioRecorder.stop();
      setState(() => _isRecording = false);
      return path;
    } catch (e) {
      print('Error stopping recording: $e');
      return null;
    }
  }

  // Play audio
  Future<void> _playAudio(String url, String entryId) async { // <-- AB URL LEGA
    try {
      if (_isPlaying && _currentPlayingId == entryId) {
        await _audioPlayer.stop();
        setState(() {
          _isPlaying = false;
          _currentPlayingId = null;
        });
      } else {
        await _audioPlayer.stop();
        // ===== 'DeviceFileSource' ki jagah 'UrlSource' =====
        await _audioPlayer.play(UrlSource(url));
        // ===============================================
        setState(() {
          _isPlaying = true;
          _currentPlayingId = entryId;
        });

        _audioPlayer.onPlayerComplete.listen((_) {
          if (mounted) {
            setState(() {
              _isPlaying = false;
              _currentPlayingId = null;
            });
          }
        });
      }
    } catch (e) {
      print('Error playing audio: $e');
      _showErrorSnackBar("Error playing audio");
    }
  }

  // ===== YEH FUNCTION POORA UPDATE HO GAYA HAI (SUPABASE) =====
  Future<void> _saveEntryToSupabase(String title, String note, DateTime date, String? imagePath, String? audioPath) async {
    if (!mounted) return;
    setState(() => _isDialogLoading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        _showErrorSnackBar("User not logged in");
        setState(() => _isDialogLoading = false);
        return;
      }

      String? imageUrl;
      String? audioUrl;

      // 1. Image upload karo (agar hai)
      if (imagePath != null) {
        final imageFile = File(imagePath);
        final fileExt = imagePath.split('.').last;
        final storagePath = '${user.id}/${DateTime.now().millisecondsSinceEpoch}.$fileExt';

        await supabase.storage.from('journal_files').upload(
          storagePath,
          imageFile,
        );
        imageUrl = supabase.storage.from('journal_files').getPublicUrl(storagePath);
      }

      // 2. Audio upload karo (agar hai)
      if (audioPath != null) {
        final audioFile = File(audioPath);
        final storagePath = '${user.id}/${DateTime.now().millisecondsSinceEpoch}.m4a';

        await supabase.storage.from('journal_files').upload(
          storagePath,
          audioFile,
        );
        audioUrl = supabase.storage.from('journal_files').getPublicUrl(storagePath);
      }

      // 3. Database mein entry save karo
      await supabase.from('journals').insert({
        'user_id': user.id,
        'title': title,
        'note': note,
        'date': date.toIso8601String(),
        'image_url': imageUrl,
        'audio_url': audioUrl,
      });

      // UI update karo
      if (mounted) {
        setState(() => _isDialogLoading = false);
        Navigator.pop(context); // Dialog band karo
        _loadEntriesFromSupabase(); // List refresh karo

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: 12),
                Text("Memory saved securely!"),
              ],
            ),
            backgroundColor: primaryLavender,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }

    } catch (e) {
      print('Error saving entry: $e');
      if (mounted) {
        setState(() => _isDialogLoading = false);
        _showErrorSnackBar("Error saving memory: ${e.toString()}");
      }
    }
  }
  // ==============================================================

  void _addEntryDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController noteController = TextEditingController();
    String? imagePath;
    String? audioPath;

    showDialog(
      context: context,
      barrierDismissible: !_isDialogLoading, // Loading ke time dialog band na ho
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          // 'setState' ki jagah 'setDialogState' use karo (dialog ke andar)

          // ... (Dialog ka UI poora same hai, bas 'onPressed' badla hai)
          // ...
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 750),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [lightLavender, lightLavender.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ===== Loading Indicator =====
                    if (_isDialogLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(color: primaryLavender),
                        ),
                      ),

                    // ===== Baaki UI (Loading ke time hide kar diya) =====
                    if (!_isDialogLoading) ...[
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [primaryLavender, accentLavender],
                          ),
                          borderRadius: BorderRadius.circular(35),
                          boxShadow: [
                            BoxShadow(
                              color: primaryLavender.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 35),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "New Memory",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Capture this special moment",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 28),
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          labelText: "Title",
                          hintText: "Give your memory a beautiful title",
                          prefixIcon: const Icon(Icons.title_rounded, color: primaryLavender),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: primaryLavender, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: noteController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: "Your thoughts",
                          hintText: "Write what's in your heart",
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 60),
                            child: Icon(Icons.edit_note_rounded, color: primaryLavender),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: primaryLavender, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Image Preview
                      if (imagePath != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: lightLavender,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: accentLavender),
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(imagePath!), // Yeh abhi bhi local file hai
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: () => setDialogState(() => imagePath = null),
                                icon: const Icon(Icons.close, size: 16),
                                label: const Text("Remove image"),
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                              ),
                            ],
                          ),
                        ),

                      // Audio Preview
                      if (audioPath != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: lightLavender,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: accentLavender),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.audiotrack_rounded, color: primaryLavender),
                              const SizedBox(width: 12),
                              const Expanded(child: Text("Audio recorded")),
                              TextButton(
                                onPressed: () => setDialogState(() => audioPath = null),
                                child: const Text("Remove", style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        ),

                      // Media Buttons
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: lightLavender,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: accentLavender),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildMediaButton(
                              Icons.photo_camera_rounded,
                              "Camera",
                                  () async {
                                await _takePicture((path) {
                                  setDialogState(() => imagePath = path);
                                });
                              },
                            ),
                            _buildMediaButton(
                              Icons.photo_library_rounded,
                              "Gallery",
                                  () async {
                                await _pickImage((path) {
                                  setDialogState(() => imagePath = path);
                                });
                              },
                            ),
                            _buildMediaButton(
                              _isRecording ? Icons.stop_circle_rounded : Icons.mic_rounded,
                              _isRecording ? "Stop" : "Audio",
                                  () async {
                                if (_isRecording) {
                                  final path = await _stopRecording();
                                  if (path != null) {
                                    setDialogState(() => audioPath = path);
                                  }
                                } else {
                                  await _startRecording();
                                  // Update state for recording icon
                                  setState(() {}); // Main state
                                  setDialogState(() {}); // Dialog state
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF6B7280),
                                side: const BorderSide(color: Color(0xFFE5E7EB)),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cancel", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryLavender,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                elevation: 4,
                              ),
                              // ===== ON PRESSED CHANGE =====
                              onPressed: () async {
                                if (titleController.text.isNotEmpty && noteController.text.isNotEmpty) {
                                  // Naya Supabase function call karo
                                  await _saveEntryToSupabase(
                                    titleController.text,
                                    noteController.text,
                                    DateTime.now(),
                                    imagePath,
                                    audioPath,
                                  );
                                } else {
                                  _showErrorSnackBar("Please fill title and note");
                                }
                              },
                              // =============================
                              child: const Text("Save Memory", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ]
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMediaButton(IconData icon, String label, VoidCallback onPressed) {
    // ... (Aapka existing code - No changes)
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [primaryLavender, accentLavender],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: primaryLavender.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== YEH FUNCTION UPDATE HO GAYA HAI (SUPABASE) =====
  void _deleteEntry(int index) {
    final entry = _entries[index]; // Entry object le lo

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 28),
            SizedBox(width: 12),
            Text("Delete Memory?"),
          ],
        ),
        content: const Text(
          "This memory will be permanently deleted. This action cannot be undone.",
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(fontSize: 16)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () async {
              Navigator.pop(context); // Dialog pehle band karo

              // UI se fauran hata do
              setState(() => _entries.removeAt(index));

              try {
                // 1. Database se delete karo
                await supabase.from('journals').delete().eq('id', entry.id);

                // 2. Storage se image delete karo (agar hai)
                if (entry.imageUrl != null) {
                  final imagePath = entry.imageUrl!.split('journal_files/').last;
                  await supabase.storage.from('journal_files').remove([imagePath]);
                }

                // 3. Storage se audio delete karo (agar hai)
                if (entry.audioUrl != null) {
                  final audioPath = entry.audioUrl!.split('journal_files/').last;
                  await supabase.storage.from('journal_files').remove([audioPath]);
                }

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.info_outline_rounded, color: Colors.white),
                          SizedBox(width: 12),
                          Text("Memory deleted"),
                        ],
                      ),
                      backgroundColor: const Color(0xFF6B7280),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                }
              } catch (e) {
                _showErrorSnackBar("Error deleting: ${e.toString()}");
                // Agar error aaye toh list ko refresh karo
                _loadEntriesFromSupabase();
              }
            },
            child: const Text("Delete", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
  // ==============================================================


  // ===== YEH WIDGET UPDATE HO GAYA HAI (SUPABASE) =====
  Widget _buildEntryCard(JournalEntry entry, int index) {
    final formattedDate = DateFormat('MMM dd, yyyy').format(entry.date);
    final formattedTime = DateFormat('hh:mm a').format(entry.date);
    final isPlayingThis = _isPlaying && _currentPlayingId == entry.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryLavender.withOpacity(0.06),
            blurRadius: 25,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Preview
            if (entry.imageUrl != null) // <-- 'imagePath' se 'imageUrl'
              Stack(
                children: [
                  // ===== 'Image.file' ki jagah 'Image.network' =====
                  Image.network(
                    entry.imageUrl!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    // Loading indicator jab image load ho rahi ho
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 200,
                        color: lightLavender,
                        child: const Center(
                          child: CircularProgressIndicator(color: primaryLavender),
                        ),
                      );
                    },
                    // Error indicator agar image na mile
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 200,
                      color: lightLavender,
                      child: const Center(
                        child: Icon(Icons.broken_image, color: primaryLavender),
                      ),
                    ),
                  ),
                  // ===============================================
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: const Row(
                        children: [
                          Icon(Icons.image_rounded, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text("Photo", style: TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      PopupMenuButton(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF9CA3AF)),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: const Row(
                              children: [
                                Icon(Icons.delete_rounded, color: Color(0xFFEF4444), size: 20),
                                SizedBox(width: 12),
                                Text("Delete"),
                              ],
                            ),
                            onTap: () => Future.delayed(Duration.zero, () => _deleteEntry(index)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    entry.note,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF6B7280),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Audio Player
                  if (entry.audioUrl != null) // <-- 'audioPath' se 'audioUrl'
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [lightLavender, lightLavender.withOpacity(0.6)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            // ===== URL PASS KIYA =====
                            onTap: () => _playAudio(entry.audioUrl!, entry.id),
                            // ========================
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [primaryLavender, accentLavender],
                                ),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Icon(
                                isPlayingThis ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Voice Recording",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                                Text(
                                  isPlayingThis ? "Playing..." : "Tap to play",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF9CA3AF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ... (Date & Time Tags - No changes)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [lightLavender, lightLavender.withOpacity(0.7)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 14, color: primaryLavender),
                            const SizedBox(width: 6),
                            Text(
                              formattedDate,
                              style: const TextStyle(
                                fontSize: 12,
                                color: primaryLavender,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [lightLavender, lightLavender.withOpacity(0.7)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.access_time_rounded, size: 14, color: primaryLavender),
                            const SizedBox(width: 6),
                            Text(
                              formattedTime,
                              style: const TextStyle(
                                fontSize: 12,
                                color: primaryLavender,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ==============================================================


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5FF),
      body: SafeArea(
        // ===== Agar loading hai toh indicator dikhao =====
        child: _isLoading
            ? const Center(
          child: CircularProgressIndicator(color: primaryLavender),
        )
        // ===== Warna poora page dikhao =====
            : CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryLavender, accentLavender],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: primaryLavender.withOpacity(0.35),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 32),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Love Journal',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Your precious moments, on Supabase', // <-- Text badal diya
                                style: TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(Icons.favorite_rounded, _entries.length.toString(), "Memories"),
                          Container(width: 1, height: 35, color: Colors.white.withOpacity(0.3)),
                          _buildStatItem(Icons.cloud_done_rounded, "Cloud", "Backed Up"), // <-- Stat badal diya
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: _addEntryDialog,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 20),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: primaryLavender.withOpacity(0.08),
                          blurRadius: 25,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [primaryLavender, accentLavender],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: primaryLavender.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 36),
                        ),
                        const SizedBox(width: 20),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Create New Memory',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Add text, photos, or voice notes',
                                style: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFD1D5DB), size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            // Section Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Text(
                      'Your Memories',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [primaryLavender, accentLavender],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${_entries.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // Empty State or Entries List
            if (_entries.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primaryLavender.withOpacity(0.15),
                              accentLavender.withOpacity(0.15),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(70),
                        ),
                        child: Icon(
                          Icons.auto_stories_outlined,
                          size: 70,
                          color: primaryLavender,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        "No memories yet",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40),
                        child: Text(
                          "Start capturing your precious moments with text, photos, and voice notes",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF9CA3AF),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildEntryCard(_entries[index], index),
                    childCount: _entries.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    // ... (Aapka existing code - No changes)
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }
}

// ===== Journal Entry Model (UPDATE HO GAYA) =====
class JournalEntry {
  final String id; // Yeh ab DB se 'uuid' hai
  final String userId; // 'user_id'
  final String title;
  final String note;
  final DateTime date;
  final String? imageUrl; // 'imagePath' se 'imageUrl'
  final String? audioUrl; // 'audioPath' se 'audioUrl'

  JournalEntry({
    required this.id,
    required this.userId,
    required this.title,
    required this.note,
    required this.date,
    this.imageUrl,
    this.audioUrl,
  });

  // Database se JSON aayega, usse object banayega
  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    title: json['title'] as String,
    note: json['note'] as String,
    date: DateTime.parse(json['date'] as String),
    imageUrl: json['image_url'] as String?,
    audioUrl: json['audio_url'] as String?,
  );
}
