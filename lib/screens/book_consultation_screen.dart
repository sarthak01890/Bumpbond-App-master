// ===== SUPABASE IMPORT =====
import 'package:supabase_flutter/supabase_flutter.dart';
// ===========================

import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart'; // <-- HATA DIYA
import 'package:intl/intl.dart';

class BookConsultationScreen extends StatefulWidget {
  const BookConsultationScreen({Key? key}) : super(key: key);

  @override
  State<BookConsultationScreen> createState() => _BookConsultationScreenState();
}

class _BookConsultationScreenState extends State<BookConsultationScreen> {
  // ===== SUPABASE CLIENT =====
  final supabase = Supabase.instance.client;
  // ===========================

  DateTime? selectedDate;
  String? selectedTime;
  String? selectedDuration;
  String? consultationType;
  List<Map<String, dynamic>> savedBookings = [];
  bool _isLoading = true; // Loading state add kiya

  final List<String> timeSlots = [
    '09:00 AM', '09:30 AM', '10:00 AM', '10:30 AM', '11:00 AM', '11:30 AM',
    '02:00 PM', '02:30 PM', '03:00 PM', '03:30 PM', '04:00 PM', '04:30 PM',
    '05:00 PM', '05:30 PM', '06:00 PM', '06:30 PM', '07:00 PM', '07:30 PM',
  ];

  final List<String> durations = ['30 mins', '45 mins', '60 mins', '90 mins'];

  final List<String> consultationTypes = [
    'General Checkup',
    'Nutrition Counseling',
    'Prenatal Exercise',
    'Mental Health Support',
    'Labor Preparation'
  ];

  @override
  void initState() {
    super.initState();
    _loadBookings(); // Function ka naam wahi rakha, kaam badal gaya
  }

  // ===== DATA SUPABASE SE LOAD HOGA =====
  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    try {
      // User check ko safe banaya
      final user = supabase.auth.currentUser;
      if (user == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final userId = user.id;
      final data = await supabase
          .from('consultations')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false); // Sabse naya upar

      if (mounted) {
        setState(() {
          savedBookings = data.map((item) {
            // Database se date ko parse karo
            final bookingDate = DateTime.parse(item['booking_date']);
            return {
              'id': item['id'], // ID save karo delete ke liye
              'date': DateFormat('dd/MM/yyyy').format(bookingDate),
              'time': item['booking_time'],
              'duration': item['duration'],
              'type': item['consultation_type'],
            };
          }).toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading bookings: $e'), backgroundColor: Colors.red),
        );
      }
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
  // ======================================

  // ===== DATA SUPABASE MEIN SAVE HOGA =====
  Future<void> _saveBooking() async {
    if (selectedDate == null || selectedTime == null || selectedDuration == null || consultationType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select all fields')),
      );
      return;
    }

    setState(() => _isLoading = true); // Loading shuru

    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        throw Exception("User is not logged in");
      }
      final userId = user.id;

      // Database mein naya record insert karo
      await supabase.from('consultations').insert({
        'user_id': userId,
        'consultation_type': consultationType,
        'booking_date': selectedDate!.toIso8601String(), // Date ko ISO format mein
        'booking_time': selectedTime,
        'duration': selectedDuration,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Consultation booked successfully!')),
        );
        // Form reset karo
        setState(() {
          selectedDate = null;
          selectedTime = null;
          selectedDuration = null;
          consultationType = null;
        });
        // List ko refresh karo
        await _loadBookings(); // await lagaya taaki loading state sahi ho
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving booking: $e'), backgroundColor: Colors.red),
        );
      }
    }
    if (mounted) {
      setState(() => _isLoading = false); // Loading khatam
    }
  }
  // ======================================

  // ===== DATA SUPABASE SE DELETE HOGA =====
  Future<void> _deleteBooking(int index) async {
    final booking = savedBookings[index];
    final bookingId = booking['id']; // Humne jo ID save ki thi

    // Optimistic UI: Pehle UI se hata do
    setState(() => savedBookings.removeAt(index));

    try {
      // Database se delete karo
      await supabase.from('consultations').delete().eq('id', bookingId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking cancelled')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cancelling booking: $e'), backgroundColor: Colors.red),
        );
      }
      // Agar error aaye toh list refresh karke waapis le aao
      await _loadBookings(); // await lagaya
    }
  }
  // ======================================

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6366F1),
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Consultation'),
        backgroundColor: const Color(0xFF6366F1),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Booking Form Section
            Container(
              color: const Color(0xFFF8F9FA),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Schedule Your Consultation',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Consultation Type
                  const Text(
                    'Consultation Type',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: consultationTypes.map((type) {
                      final isSelected = consultationType == type;
                      return GestureDetector(
                        onTap: () => setState(() => consultationType = type),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF6366F1) : Colors.white,
                            border: Border.all(
                              color: isSelected ? const Color(0xFF6366F1) : Colors.grey[300]!,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            type,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Date Selection
                  const Text(
                    'Select Date',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Color(0xFF6366F1)),
                          const SizedBox(width: 12),
                          Text(
                            selectedDate != null
                                ? DateFormat('dd MMM yyyy').format(selectedDate!)
                                : 'Pick a date',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Time Selection
                  const Text(
                    'Select Time',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.5,
                    ),
                    itemCount: timeSlots.length,
                    itemBuilder: (context, index) {
                      final time = timeSlots[index];
                      final isSelected = selectedTime == time;
                      return GestureDetector(
                        onTap: () => setState(() => selectedTime = time),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF6366F1) : Colors.white,
                            border: Border.all(
                              color: isSelected ? const Color(0xFF6366F1) : Colors.grey[300]!,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              time,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Duration Selection
                  const Text(
                    'Duration',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: durations.map((duration) {
                      final isSelected = selectedDuration == duration;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => selectedDuration = duration),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF6366F1) : Colors.white,
                              border: Border.all(
                                color: isSelected ? const Color(0xFF6366F1) : Colors.grey[300]!,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                duration,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? Colors.white : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveBooking, // Loading state check
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading // Loading indicator
                          ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                          : const Text(
                        'Book Consultation',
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

            // Booking Summary Section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Booking Summary',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (_isLoading && savedBookings.isEmpty) // Initial loading
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: CircularProgressIndicator(color: Color(0xFF6366F1)),
                      ),
                    )
                  else if (savedBookings.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'No bookings yet',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: savedBookings.length,
                      itemBuilder: (context, index) {
                        final booking = savedBookings[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey[200]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          booking['type'],
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(Icons.calendar_today,
                                                size: 14, color: Colors.grey[600]),
                                            const SizedBox(width: 6),
                                            Text(booking['date'],
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey[600])),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(Icons.access_time,
                                                size: 14, color: Colors.grey[600]),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${booking['time']} • ${booking['duration']}',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[600]),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _deleteBooking(index),
                                    icon: const Icon(Icons.delete_outline,
                                        color: Colors.red),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

