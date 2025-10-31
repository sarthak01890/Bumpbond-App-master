// ===== SUPABASE IMPORT ADD KIYA =====
import 'package:supabase_flutter/supabase_flutter.dart';
// ===================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/pregnancy_data.dart';
import 'due_date_confirmation_screen.dart';

class DueDateSetupScreen extends StatefulWidget {
  const DueDateSetupScreen({Key? key}) : super(key: key);

  @override
  State<DueDateSetupScreen> createState() => _DueDateSetupScreenState();
}

class _DueDateSetupScreenState extends State<DueDateSetupScreen> {
  // ===== SUPABASE CLIENT BANAYA =====
  final supabase = Supabase.instance.client;
  // ==================================

  PregnancyData _data = PregnancyData();

  String _estimationMethod = "First day of last period";
  final List<String> _methods = [
    "First day of last period",
    "Estimated due date",
    "Date of conception"
  ];

  String _selectedDateText = "Select Date";
  DateTime? _selectedDate;
  bool _isLoading = true; // Loading state add kiya

  @override
  void initState() {
    super.initState();
    _loadDataFromSupabase(); // Function ka naam badal diya
  }

  // ===== 'loadFromPrefs' ki jagah SUPABASE se LOAD KARENGE =====
  Future<void> _loadDataFromSupabase() async {
    setState(() => _isLoading = true);

    try {
      final userId = supabase.auth.currentUser!.id;
      // Database se user ka profile fetch karo
      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle(); // maybeSingle() use karo taaki error na aaye agar data na ho

      if (data != null && mounted) {
        // Database se data ko PregnancyData object mein daalo
        _data.dueDate = data['due_date'] != null
            ? DateTime.parse(data['due_date'])
            : null;
        _data.lastPeriodDate = data['last_period_date'] != null
            ? DateTime.parse(data['last_period_date'])
            : null;
        _data.conceptionDate = data['conception_date'] != null
            ? DateTime.parse(data['conception_date'])
            : null;

        // UI update karo
        setState(() {
          if (_data.dueDate != null) {
            _selectedDateText = DateFormat.yMd().format(_data.dueDate!);
            _selectedDate = _data.dueDate;
            // Aap yahaan logic laga sakte ho ki konsa method select karna hai
            _estimationMethod = "Estimated due date";
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e'), backgroundColor: Colors.red),
        );
      }
    }

    setState(() => _isLoading = false);
  }
  // ==========================================================

  Future<void> _selectDate(BuildContext context) async {
    // ... (Aapka existing code - No changes)
    DateTime initialDate;
    DateTime firstDate;
    DateTime lastDate;

    if (_estimationMethod == "First day of last period") {
      initialDate = DateTime.now().subtract(const Duration(days: 280));
      firstDate = DateTime.now().subtract(const Duration(days: 365));
      lastDate = DateTime.now();
    } else if (_estimationMethod == "Estimated due date") {
      initialDate = DateTime.now().add(const Duration(days: 280));
      firstDate = DateTime.now();
      lastDate = DateTime.now().add(const Duration(days: 365));
    } else {
      initialDate = DateTime.now().subtract(const Duration(days: 266));
      firstDate = DateTime.now().subtract(const Duration(days: 365));
      lastDate = DateTime.now();
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFB794F4),
              onPrimary: Colors.white,
              onSurface: Color(0xFF1F2937),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedDateText = DateFormat.yMMMd().format(picked);

        // ✅ Calculate based on selected method
        if (_estimationMethod == "First day of last period") {
          _data.lastPeriodDate = picked;
          _data.calculateDueDateFromLMP();
        } else if (_estimationMethod == "Estimated due date") {
          _data.dueDate = picked;
          _data.lastPeriodDate = picked.subtract(const Duration(days: 280));
        } else if (_estimationMethod == "Date of conception") {
          _data.conceptionDate = picked;
          _data.dueDate = picked.add(const Duration(days: 266));
          _data.lastPeriodDate = picked.subtract(const Duration(days: 14));
        }
      });
    }
  }

  // ===== 'saveToPrefs' ki jagah SUPABASE mein SAVE KARENGE =====
  void _continue() async {
    if (_data.dueDate == null || _data.lastPeriodDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a date first'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true); // Loading shuru

    try {
      final userId = supabase.auth.currentUser!.id;

      // Save karne ke liye data taiyaar karo
      final dataToSave = {
        'id': userId, // User ID (Primary Key)
        'due_date': _data.dueDate?.toIso8601String(),
        'last_period_date': _data.lastPeriodDate?.toIso8601String(),
        'conception_date': _data.conceptionDate?.toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      // 'upsert' command use karo (yeh create aur update dono kar deta hai)
      await supabase.from('profiles').upsert(dataToSave);

      if (!mounted) return;

      // Agli screen pe data bhej do
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DueDateConfirmationScreen(pregnancyData: _data),
        ),
      );

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving data: $e'), backgroundColor: Colors.red),
        );
      }
    }

    setState(() => _isLoading = false); // Loading khatam
  }
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    bool isDateSelected = _selectedDate != null;

    // Agar data load ho raha hai, toh loading indicator dikhao
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF7F7F7),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFB794F4)),
        ),
      );
    }

    // ... (Aapka baaki ka UI code poora same rahega)
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text('Set Your Due Date'),
        backgroundColor: const Color(0xFFB794F4),
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFB794F4).withOpacity(0.2),
                    const Color(0xFFFCE7F3).withOpacity(0.3),
                  ],
                ),
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Center(
                child: Text('🤰', style: TextStyle(fontSize: 50)),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Set your due date 🗓️',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose how you want to calculate your due date.\nYou can change it anytime!',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Text(
                      'Based on',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: DropdownButtonFormField<String>(
                      value: _estimationMethod,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      items: _methods.map((method) {
                        return DropdownMenuItem(
                          value: method,
                          child: Text(
                            method,
                            style: const TextStyle(fontSize: 15),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _estimationMethod = value!;
                          _selectedDateText = "Select Date";
                          _selectedDate = null;
                          _data.lastPeriodDate = null;
                          _data.dueDate = null;
                          _data.conceptionDate = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Text(
                      'Date',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: InkWell(
                      onTap: () => _selectDate(context),
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isDateSelected
                                ? const Color(0xFFB794F4)
                                : Colors.grey.shade300,
                            width: isDateSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  color: isDateSelected
                                      ? const Color(0xFFB794F4)
                                      : Colors.grey[600],
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _selectedDateText,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: isDateSelected
                                        ? const Color(0xFF1F2937)
                                        : Colors.grey[500],
                                    fontWeight: isDateSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: Colors.grey[600],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_estimationMethod == "First day of last period")
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE7F3).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFFB794F4),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'We calculate using a standard 28-day cycle (280 days total)',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: (isDateSelected && !_isLoading) ? _continue : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: (isDateSelected && !_isLoading)
                    ? const Color(0xFFB794F4)
                    : Colors.grey[300],
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: (isDateSelected && !_isLoading) ? 3 : 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Continue",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: (isDateSelected && !_isLoading) ? Colors.white : Colors.grey[600],
                    ),
                  ),
                  if (isDateSelected && !_isLoading) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
