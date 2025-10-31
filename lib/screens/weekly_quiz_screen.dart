import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart'; // <-- YEH ZAROORI HAI

class DailyQuizJourneyScreen extends StatefulWidget {
  const DailyQuizJourneyScreen({Key? key}) : super(key: key);

  @override
  State<DailyQuizJourneyScreen> createState() => _DailyQuizJourneyScreenState();
}

class _DailyQuizJourneyScreenState extends State<DailyQuizJourneyScreen> {
  static const int daysInJourney = 270;
  DateTime? pregnancyStartDate;
  bool loading = true;

  // ===== SUPABASE CLIENT =====
  final supabase = Supabase.instance.client;
  // Map to store completed quiz data {dayNumber: score}
  Map<int, int> completedQuizzes = {};
  // ===========================

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => loading = true);

    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        setState(() => loading = false);
        // Agar user login nahi hai, toh pregnancyStartDate null rahega
        // aur UI date select karne ko kahega (jo ki humara `profiles` table update karega)
        return;
      }

      // 1. Load Pregnancy Start Date from 'profiles' table
      // Hum 'last_period_date' ko 'pregnancyStartDate' maan rahe hain
      final profileData = await supabase
          .from('profiles')
          .select('last_period_date')
          .eq('id', userId)
          .maybeSingle();

      DateTime? pDate;
      if (profileData != null && profileData['last_period_date'] != null) {
        pDate = DateTime.tryParse(profileData['last_period_date']);
      }

      // 2. Load Quiz History from 'quiz_attempts' table
      final quizData = await supabase
          .from('quiz_attempts')
          .select('day_number, score')
          .eq('user_id', userId);

      final Map<int, int> quizHistory = {};
      for (var attempt in quizData) {
        quizHistory[attempt['day_number'] as int] = attempt['score'] as int;
      }

      if (mounted) {
        setState(() {
          pregnancyStartDate = pDate;
          completedQuizzes = quizHistory;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _setPregnancyDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: pregnancyStartDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You must be logged in to set a date.')),
        );
        return;
      }

      setState(() => loading = true);
      try {
        // 'last_period_date' ko 'profiles' table mein update/insert karo
        await supabase.from('profiles').upsert({
          'id': userId,
          'last_period_date': picked.toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        });

        if (mounted) {
          setState(() {
            pregnancyStartDate = picked;
            loading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving date: ${e.toString()}')),
          );
        }
      }
    }
  }

  int get todayDayIndex {
    if (pregnancyStartDate == null) return -1;
    final today = DateTime.now();
    final diff = today.difference(_stripTime(pregnancyStartDate!)).inDays;
    if (diff < 0) return -1;
    if (diff >= daysInJourney) return daysInJourney - 1;
    return diff;
  }

  DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _isUnlocked(int dayIndex) => dayIndex <= todayDayIndex;

  bool _isToday(int dayIndex) => dayIndex == todayDayIndex;

  // SharedPreferences se load karne ki jagah seedha Map se check karenge
  bool _isQuizCompleted(int dayNumber) {
    return completedQuizzes.containsKey(dayNumber);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF6366F1))),
      );
    }

    // Agar start date set nahi hai (profile mein nahi mili)
    if (pregnancyStartDate == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Pregnancy Quiz Journey'),
          backgroundColor: const Color(0xFF6366F1),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Set Your Pregnancy Start Date',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _setPregnancyDate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                ),
                child: const Text('Select Date', style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 12),
              Text(
                "(This will update your profile's 'Last Period Date')",
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              )
            ],
          ),
        ),
      );
    }

    final progress = ((todayDayIndex + 1) / daysInJourney * 100).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Quiz Journey'),
        backgroundColor: const Color(0xFF6366F1),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _setPregnancyDate,
            tooltip: 'Change Start Date',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFF8F9FA),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Day ${todayDayIndex + 1} of $daysInJourney',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (todayDayIndex + 1) / daysInJourney,
                  minHeight: 8,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
                ),
                const SizedBox(height: 8),
                Text(
                  '$progress% completed',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: daysInJourney,
              itemBuilder: (context, index) {
                final dayNum = index + 1;
                final isUnlocked = _isUnlocked(index);
                final isToday = _isToday(index);
                // FutureBuilder ki jagah seedha check
                final isCompleted = _isQuizCompleted(dayNum);

                return GestureDetector(
                  onTap: isUnlocked
                      ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DailyQuizScreen(
                        dayNumber: dayNum,
                        dayIndex: index,
                        // Pass Supabase client and existing data
                        supabase: supabase,
                        hasCompleted: isCompleted,
                        savedScore: completedQuizzes[dayNum] ?? 0,
                      ),
                    ),
                  ).then((_) => _loadData()) // Refresh data on return
                      : null,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isToday
                          ? const Color(0xFF6366F1).withOpacity(0.1)
                          : (isCompleted
                          ? const Color(0xFF10B981).withOpacity(0.08)
                          : Colors.white),
                      border: Border.all(
                        color: isToday
                            ? const Color(0xFF6366F1)
                            : (isCompleted
                            ? const Color(0xFF10B981)
                            : (isUnlocked
                            ? Colors.grey[300]!
                            : Colors.grey[200]!)),
                        width: isToday ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCompleted
                                ? const Color(0xFF10B981)
                                : (isToday
                                ? const Color(0xFF6366F1)
                                : (isUnlocked
                                ? Colors.grey[300]
                                : Colors.grey[200])),
                          ),
                          child: Center(
                            child: isCompleted
                                ? const Icon(Icons.check,
                                color: Colors.white, size: 24)
                                : Text(
                              'Day\n$dayNum',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isToday
                                    ? Colors.white
                                    : Colors.black54,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Day $dayNum Quiz',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isCompleted ? 'Completed' : 'Pregnancy guidance',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isCompleted
                                      ? const Color(0xFF10B981)
                                      : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isCompleted
                              ? Icons.check_circle
                              : (isUnlocked
                              ? Icons.arrow_forward_ios
                              : Icons.lock),
                          size: 18,
                          color: isCompleted
                              ? const Color(0xFF10B981)
                              : (isUnlocked
                              ? const Color(0xFF6366F1)
                              : Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DailyQuizScreen extends StatefulWidget {
  final int dayNumber;
  final int dayIndex;
  // ===== SUPABASE DATA PASS KARO =====
  final SupabaseClient supabase;
  final bool hasCompleted;
  final int savedScore;
  // ===================================

  const DailyQuizScreen({
    Key? key,
    required this.dayNumber,
    required this.dayIndex,
    required this.supabase,
    required this.hasCompleted,
    required this.savedScore,
  }) : super(key: key);

  @override
  State<DailyQuizScreen> createState() => _DailyQuizScreenState();
}

class _DailyQuizScreenState extends State<DailyQuizScreen> {
  int currentQuestion = 0;
  int? selectedAnswer;
  int score = 0;
  bool showResult = false;
  late bool hasCompleted;
  late DateTime startTime;
  late List<Map<String, dynamic>> questions;
  late int savedScore;
  int timeTaken = 0; // Time ko state mein rakho

  @override
  void initState() {
    super.initState();
    startTime = DateTime.now();
    questions = _getQuestionsForDay(widget.dayIndex);
    // Data ko local state mein copy karo
    hasCompleted = widget.hasCompleted;
    savedScore = widget.savedScore;

    // Agar pehle se completed hai, toh seedha result dikhao
    if (hasCompleted) {
      showResult = true;
      score = savedScore;
      // Agar time bhi save karna hai toh yahaan load kar sakte ho
      // timeTaken = widget.savedTime;
    }
  }

  // _loadQuizData function HATA DIYA (data ab pass ho raha hai)

  // ===== SUPABASE SAVE FUNCTION =====
  Future<void> _saveCompletion() async {
    final userId = widget.supabase.auth.currentUser?.id;
    if (userId == null) return; // User login nahi hai

    final timeTakenSecs = DateTime.now().difference(startTime).inSeconds;
    setState(() {
      timeTaken = timeTakenSecs; // Time save karo
    });

    try {
      // 'upsert' use karo (update ya insert)
      await widget.supabase.from('quiz_attempts').upsert({
        'user_id': userId,
        'day_number': widget.dayNumber,
        'score': score,
        'time_taken_seconds': timeTakenSecs,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id, day_number'); // Unique keys specify karo

      setState(() {
        hasCompleted = true; // State update karo
        savedScore = score;   // State update karo
      });

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving quiz progress: ${e.toString()}')),
        );
      }
    }
  }
  // ================================

  List<Map<String, dynamic>> _getQuestionsForDay(int dayIndex) {
    // ... (Aapka existing code - No changes)
    final pregnancyWeek = (dayIndex ~/ 7) + 1;

    return [
      {
        'question': 'Week $pregnancyWeek: Which nutrient is crucial for fetal brain development?',
        'options': ['Calcium', 'Omega-3 fatty acids', 'Vitamin C', 'Iron'],
        'correct': 1,
        'explanation': 'Omega-3 fatty acids are essential for fetal brain and eye development.'
      },
      {
        'question': 'How many extra calories should you consume daily during pregnancy?',
        'options': ['100 calories', '200 calories', '300 calories', '500 calories'],
        'correct': 2,
        'explanation': 'An additional 300 calories daily supports fetal development.'
      },
      {
        'question': 'What is the recommended daily folic acid intake during pregnancy?',
        'options': ['200 mcg', '300 mcg', '400 mcg', '600 mcg'],
        'correct': 2,
        'explanation': 'CDC recommends 400 mcg daily to prevent neural tube defects.'
      },
      {
        'question': 'Which food should be avoided during pregnancy?',
        'options': ['Cooked chicken', 'Raw eggs', 'Yogurt', 'Cooked fish'],
        'correct': 1,
        'explanation': 'Raw eggs can contain salmonella and should be avoided.'
      },
      {
        'question': 'What is the safe amount of caffeine during pregnancy?',
        'options': ['No limit', 'Less than 100 mg', 'Less than 200 mg', 'Less than 400 mg'],
        'correct': 2,
        'explanation': 'Limit caffeine to less than 200 mg per day.'
      },
      {
        'question': 'How much weight gain is typical in the first trimester?',
        'options': ['0-2 lbs', '1-5 lbs', '10-15 lbs', '20-25 lbs'],
        'correct': 1,
        'explanation': 'Most women gain only 1-5 pounds in the first trimester.'
      },
      {
        'question': 'Which mineral helps prevent leg cramps during pregnancy?',
        'options': ['Potassium', 'Magnesium', 'Zinc', 'Copper'],
        'correct': 1,
        'explanation': 'Magnesium helps reduce muscle cramps and is important for fetal development.'
      },
      {
        'question': 'How many glasses of water should pregnant women drink daily?',
        'options': ['6 glasses', '8 glasses', '10 glasses', '12 glasses'],
        'correct': 2,
        'explanation': 'Pregnant women should drink about 10 cups (80 oz) of water daily.'
      },
      {
        'question': 'What is recommended for managing morning sickness?',
        'options': [
          'Eat large meals',
          'Eat small, frequent meals',
          'Avoid eating before bed',
          'Drink lots of water'
        ],
        'correct': 1,
        'explanation': 'Small, frequent meals help manage nausea and stabilize blood sugar.'
      },
      {
        'question': 'Is prenatal exercise safe and recommended?',
        'options': [
          'No, avoid all exercise',
          'Yes, 150 minutes per week of moderate activity',
          'Only walking is safe',
          'Only after 20 weeks'
        ],
        'correct': 1,
        'explanation': 'Moderate exercise for 150 minutes per week is beneficial and safe.'
      },
    ];
  }

  void selectAnswer(int index) {
    if (showResult) return; // Agar result dikh raha hai, toh answer change na karne do
    setState(() => selectedAnswer = index);
  }

  void nextQuestion() {
    if (selectedAnswer == questions[currentQuestion]['correct']) {
      score++;
    }

    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion++;
        selectedAnswer = null;
      });
    } else {
      // Save karo (bhale hi pehle se completed ho, retake ho sakta hai)
      _saveCompletion();
      setState(() => showResult = true);
    }
  }

  void resetQuiz() {
    setState(() {
      currentQuestion = 0;
      selectedAnswer = null;
      score = 0;
      showResult = false;
      hasCompleted = false; // Reset completion status for retake
      startTime = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showResult) {
      // Agar pehle se completed tha, toh saved data dikhao
      // Agar abhi complete hua hai, toh naya data dikhao
      final displayScore = score;
      final displayTime = timeTaken; // Naya time
      final percentage = ((displayScore / questions.length) * 100).toStringAsFixed(0);
      final passed = int.parse(percentage) >= 70;

      return Scaffold(
        appBar: AppBar(
          title: Text('Day ${widget.dayNumber} Result'),
          backgroundColor: const Color(0xFF6366F1),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: passed
                            ? [const Color(0xFF10B981), const Color(0xFF34D399)]
                            : [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      passed ? Icons.emoji_events : Icons.check_circle,
                      color: Colors.white,
                      size: 60,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    passed ? 'Excellent!' : (hasCompleted ? 'Completed' : 'Good Effort!'),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your Score: $percentage%',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6366F1),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$displayScore out of ${questions.length} correct',
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  // Time dikhao
                  if (displayTime > 0)
                    Text(
                      'Time: ${displayTime ~/ 60} min ${displayTime % 60} sec',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: resetQuiz,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Retake Quiz',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Back to Journey',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final question = questions[currentQuestion];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Day ${widget.dayNumber} (${currentQuestion + 1}/${questions.length})',
        ),
        backgroundColor: const Color(0xFF6366F1),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (currentQuestion + 1) / questions.length,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
            minHeight: 8,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question['question'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...List.generate(question['options'].length, (index) {
                    final isSelected = selectedAnswer == index;
                    return GestureDetector(
                      onTap: () => selectAnswer(index),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF6366F1) : Colors.white,
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF6366F1)
                                : Colors.grey[300]!,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          question['options'][index],
                          style: TextStyle(
                            fontSize: 16,
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  }),
                  // Explanation dikhao (agar selected hai)
                  if (selectedAnswer != null)
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: selectedAnswer == question['correct']
                              ? Colors.green[50]
                              : Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selectedAnswer == question['correct']
                                ? Colors.green[200]!
                                : Colors.red[200]!,
                          )
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedAnswer == question['correct']
                                ? "Correct!"
                                : "Not quite!",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: selectedAnswer == question['correct']
                                  ? Colors.green[800]
                                  : Colors.red[800],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            question['explanation'],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    )
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedAnswer != null ? nextQuestion : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  currentQuestion < questions.length - 1 ? 'Next' : 'Finish',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

