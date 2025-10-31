import 'package:flutter/material.dart';

// ===== CLASS KA NAAM BADAL DIYA HAI =====
class WeekDevelopmentScreen extends StatefulWidget {
  // ===== CONSTRUCTOR ADD KIYA HAI TAAKI 'WEEK' LE SAKE =====
  final int week;

  const WeekDevelopmentScreen({Key? key, required this.week}) : super(key: key);
  // =======================================================

  @override
  _WeekDevelopmentScreenState createState() => _WeekDevelopmentScreenState();
}

class _WeekDevelopmentScreenState extends State<WeekDevelopmentScreen> {
  // ===== 'PageController' ko late banayenge =====
  late PageController _pageController;
  late int _currentWeekIndex;

  // Sample data for week-wise development, baby size, and mom's tips
  // You can extend this list for all 42 weeks.
  final List<Map<String, String>> weekData = [
    // Week 1
    {
      "week": "Week 1",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Your pregnancy begins as the fertilized egg creates a blastocyst that will develop into your baby. The outer cells reach out to form connections with your blood supply.",
      "babySize": "Smaller than a grain of salt",
      "momTip":
      "Start taking prenatal vitamins with folic acid if you haven't already. Eat healthy foods and avoid alcohol.",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+1"
    },
    // Week 2
    {
      "week": "Week 2",
      "trimester": "First Trimester",
      "babyDevelopment":
      "The blastocyst implants itself in the uterine wall. Hormones signal your body to stop menstruation. The inner cells are now an embryo.",
      "babySize": "A poppy seed",
      "momTip":
      "You might not know you're pregnant yet! Keep up healthy habits.",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+2"
    },
    // Week 3
    {
      "week": "Week 3",
      "trimester": "First Trimester",
      "babyDevelopment":
      "The embryo is now made of three layers. The nervous system (brain, spinal cord) begins to form. The heart starts to take shape.",
      "babySize": "A pinhead",
      "momTip": "A home pregnancy test may now show a positive result. Woohoo!",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+3"
    },
    // Week 4
    {
      "week": "Week 4",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Your baby's heart begins to beat! Arm and leg buds appear. The brain and face are rapidly developing.",
      "babySize": "A poppy seed",
      "momTip":
      "You might feel pregnancy symptoms like fatigue and nausea. Eat small, frequent meals to help.",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+4"
    },
    // Week 5
    {
      "week": "Week 5",
      "trimester": "First Trimester",
      "babyDevelopment":
      "The embryo is growing rapidly. The heart is beating and major organs are forming. Facial features are becoming more defined.",
      "babySize": "A sesame seed",
      "momTip":
      "Morning sickness might kick in. Keep crackers by your bed and eat before getting up.",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+5"
    },
    // Week 6
    {
      "week": "Week 6",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Arms and legs are growing longer, and hands and feet are starting to form. The brain is developing into its complex parts.",
      "babySize": "A lentil",
      "momTip":
      "Your first prenatal appointment is usually around this time. Prepare your questions for the doctor!",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+6"
    },
    // Week 7
    {
      "week": "Week 7",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Baby is forming hands and feet, which look like little paddles. The brain is growing quickly, and bones are starting to form.",
      "babySize": "A blueberry",
      "momTip":
      "You might need to urinate more frequently. This is normal due to hormonal changes and increased blood flow.",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+7"
    },
    // Week 8
    {
      "week": "Week 8",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Your baby is now officially a fetus! They are constantly moving, though you can't feel it yet. Webbed fingers and toes are forming.",
      "babySize": "A raspberry",
      "momTip":
      "Your breasts may be sore and growing. A supportive bra can make a big difference.",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+8"
    },
    // Week 9
    {
      "week": "Week 9",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Baby's major organs continue to develop. The arms can bend at the elbow. Tiny muscles are forming, allowing for small movements.",
      "babySize": "A grape",
      "momTip":
      "Fatigue can be intense. Listen to your body and rest when you need to.",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+9"
    },
    // Week 10
    {
      "week": "Week 10",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Baby's vital organs are fully formed and starting to function. Fingernails and hair are beginning to appear. The baby is swallowing and kicking.",
      "babySize": "A prune",
      "momTip":
      "You might hear your baby's heartbeat at your doctor's visit using a Doppler!",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+10"
    },
    // Week 11
    {
      "week": "Week 11",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Baby is now fully formed. They are busy kicking, stretching, and even hiccupping. The diaphragm is developing.",
      "babySize": "A lime",
      "momTip":
      "Your morning sickness might start to ease up. You're approaching the second trimester!",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+11"
    },
    // Week 12
    {
      "week": "Week 12",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Baby's reflexes are developing; fingers will open and close, and toes will curl. The brain is growing rapidly.",
      "babySize": "A plum",
      "momTip":
      "Your uterus is growing, and you might start showing a small baby bump!",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+12"
    },
    // Week 13
    {
      "week": "Week 13",
      "trimester": "First Trimester",
      "babyDevelopment":
      "Welcome to the second trimester! Baby's fingerprints have formed. The vocal cords are developing.",
      "babySize": "A pea pod",
      "momTip":
      "The risk of miscarriage drops significantly. Many women feel a boost in energy and a decrease in nausea.",
      "imageUrl": "https://placehold.co/600x400/E9D5FF/6B21A8?text=Week+13"
    },
    // Week 14
    {
      "week": "Week 14",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby can now squint, frown, and make faces. The kidneys are producing urine, and the liver and spleen are doing their jobs.",
      "babySize": "A lemon",
      "momTip":
      "Your appetite might increase. Focus on nutritious foods to support your baby's growth.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+14"
    },
    // Week 15
    {
      "week": "Week 15",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby's skeleton is hardening, and they are practicing breathing movements with their chest, although they still get oxygen from the placenta.",
      "babySize": "An apple",
      "momTip":
      "You might feel more energetic. This is a great time to start some gentle prenatal exercise.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+15"
    },
    // Week 16
    {
      "week": "Week 16",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "The nervous system is starting to function. Baby's eyes can blink, and they can hear your voice!",
      "babySize": "An avocado",
      "momTip":
      "Talk, sing, or read to your baby! They are starting to recognize your voice.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+16"
    },
    // Week 17
    {
      "week": "Week 17",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby is starting to develop adipose tissue (fat), which will help regulate body temperature after birth. The skeleton is changing from cartilage to bone.",
      "babySize": "A pear",
      "momTip":
      "You might start feeling those first tiny flutters of movement (quickening) soon! It can feel like bubbles or butterflies.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+17"
    },
    // Week 18
    {
      "week": "Week 18",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby's digestive system is starting to work. They are swallowing amniotic fluid and passing it through their system.",
      "babySize": "A bell pepper",
      "momTip":
      "Your back might start to ache as your bump grows. Practice good posture and sleep with a pillow between your knees.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+18"
    },
    // Week 19
    {
      "week": "Week 19",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "A waxy, protective coating called vernix caseosa is forming on baby's skin to protect it from the amniotic fluid.",
      "babySize": "A mango",
      "momTip":
      "Your anatomy scan (ultrasound) is usually scheduled between 18-22 weeks. You'll get to see your baby in detail!",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+19"
    },
    // Week 20
    {
      "week": "Week 20",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "You're halfway there! Baby is developing senses like smell, taste, and hearing. You can likely find out the gender now.",
      "babySize": "A small cantaloupe",
      "momTip":
      "Your baby's movements are becoming stronger. Start counting kicks if your doctor recommends it.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+20"
    },
    // Week 21
    {
      "week": "Week 21",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby's bone marrow is now making blood cells. Eyebrows and eyelids are fully formed.",
      "babySize": "A carrot",
      "momTip":
      "Leg cramps are common. Stay hydrated and stretch your calf muscles before bed.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+21"
    },
    // Week 22
    {
      "week": "Week 22",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby's skin is reddish and wrinkled, and lips are distinct. Taste buds are forming on the tongue.",
      "babySize": "A papaya",
      "momTip":
      "You might notice stretch marks. Moisturizing regularly can help with the itchiness.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+22"
    },
    // Week 23
    {
      "week": "Week 23",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby is practicing breathing by inhaling amniotic fluid. Hearing is more developed, and they might be startled by loud noises.",
      "babySize": "A large grapefruit",
      "momTip":
      "Swelling in your hands and feet (edema) can occur. Elevate your feet and stay hydrated.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+23"
    },
    // Week 24
    {
      "week": "Week 24",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby's lungs are developing branches of the respiratory tree and cells that produce surfactant, a substance that helps air sacs inflate.",
      "babySize": "An ear of corn",
      "momTip":
      "Your glucose screening test is usually done between 24-28 weeks to check for gestational diabetes.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+24"
    },
    // Week 25
    {
      "week": "Week 25",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby is gaining more fat, making their skin look smoother. They have a regular sleep-wake cycle.",
      "babySize": "An acorn squash",
      "momTip":
      "Heartburn might become an issue. Try eating smaller meals and avoid spicy or greasy foods.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+25"
    },
    // Week 26
    {
      "week": "Week 26",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Baby's eyes are starting to open and can detect light. The lungs are continuing to mature.",
      "babySize": "A head of lettuce",
      "momTip":
      "You might be feeling more Braxton Hicks contractions (practice contractions). They are usually painless.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+26"
    },
    // Week 27
    {
      "week": "Week 27",
      "trimester": "Second Trimester",
      "babyDevelopment":
      "Welcome to the third trimester! Baby's brain is very active. The lungs are now capable of breathing air, but would need medical help if born.",
      "babySize": "A cauliflower",
      "momTip":
      "You're in the home stretch! Rest as much as you can. You might want to start thinking about your birth plan.",
      "imageUrl": "https://placehold.co/600x400/C4B5FD/4338CA?text=Week+27"
    },
    // Week 28
    {
      "week": "Week 28",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby can open their eyes and turn their head towards a continuous, bright light. Eyelashes have formed.",
      "babySize": "An eggplant",
      "momTip":
      "Your prenatal visits might become more frequent, often every two weeks.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+28"
    },
    // Week 29
    {
      "week": "Week 29",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby is gaining weight rapidly, adding layers of fat. Bones are absorbing more calcium.",
      "babySize": "A butternut squash",
      "momTip":
      "Make sure you're getting enough calcium and vitamin D for your baby's bones and your own.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+29"
    },
    // Week 30
    {
      "week": "Week 30",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby's brain is developing the grooves and indentations it's known for. Lanugo (fine body hair) is starting to disappear.",
      "babySize": "A large cabbage",
      "momTip":
      "Shortness of breath is common as your uterus presses up on your diaphragm. Take it easy.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+30"
    },
    // Week 31
    {
      "week": "Week 31",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby's major development is complete. From here on out, it's mostly about gaining weight.",
      "babySize": "A coconut",
      "momTip":
      "You might be experiencing 'baby brain' or forgetfulness. Write things down!",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+31"
    },
    // Week 32
    {
      "week": "Week 32",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby is practicing breathing, swallowing, and sucking. Fingernails have reached the fingertips.",
      "babySize": "A jicama",
      "momTip":
      "Start finalizing your hospital bag. You're getting close!",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+32"
    },
    // Week 33
    {
      "week": "Week 33",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby's immune system is getting a boost from you, receiving antibodies to protect them after birth.",
      "babySize": "A pineapple",
      "momTip":
      "It might be getting harder to find a comfortable sleeping position. Use lots of pillows for support.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+33"
    },
    // Week 34
    {
      "week": "Week 34",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby's lungs are nearly fully developed. Most babies are in the head-down position by now, preparing for birth.",
      "babySize": "A cantaloupe",
      "momTip":
      "Learn the signs of labor (contractions, water breaking, etc.) so you know what to look for.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+34"
    },
    // Week 35
    {
      "week": "Week 35",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby is gaining about half a pound per week! The kidneys are fully developed, and the liver can process some waste.",
      "babySize": "A honeydew melon",
      "momTip":
      "Pack your hospital bag if you haven't already. Install the car seat!",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+35"
    },
    // Week 36
    {
      "week": "Week 36",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby is shedding most of the lanugo and vernix. They are getting plump and preparing for life outside the womb.",
      "babySize": "A large honeydew",
      "momTip":
      "Your doctor will start checking for cervical effacement and dilation. You might feel the baby 'drop' lower into your pelvis.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+36"
    },
    // Week 37
    {
      "week": "Week 37",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby is now considered 'early term.' Brain and lung development continues, but they are ready for the outside world.",
      "babySize": "A Swiss chard",
      "momTip":
      "Look out for signs of labor! It could be any day now. Rest, rest, rest.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+37"
    },
    // Week 38
    {
      "week": "Week 38",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby has a firm grasp. The brain is still adding new connections. Fat layers are complete.",
      "babySize": "A leek",
      "momTip":
      "You might be feeling very impatient! Try to relax and enjoy these last few days or weeks.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+38"
    },
    // Week 39
    {
      "week": "Week 39",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby is now 'full term'! Their lungs are mature and ready to breathe air. They continue to add fat.",
      "babySize": "A small pumpkin",
      "momTip":
      "Your due date is very close. Keep your phone charged and your hospital bags by the door!",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+39"
    },
    // Week 40
    {
      "week": "Week 40",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Your baby is ready to meet you! They are perfectly formed, from their tiny toenails to their full head of hair (if they have it!).",
      "babySize": "A watermelon",
      "momTip":
      "Congratulations, you made it! Don't stress if you go past your due date; it's very common.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+40"
    },
    // Week 41
    {
      "week": "Week 41",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby is 'late term.' They are still growing, and their skin might be a bit dry since the vernix is gone.",
      "babySize": "A large watermelon",
      "momTip":
      "Your doctor will be monitoring you and your baby closely and may discuss inducing labor.",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+41"
    },
    // Week 42
    {
      "week": "Week 42",
      "trimester": "Third Trimester",
      "babyDevelopment":
      "Baby is 'post term.' They are perfectly healthy, just taking a little extra time!",
      "babySize": "A larger pumpkin",
      "momTip":
      "Induction is very likely at this point to ensure the baby's safety. You'll be meeting your little one very soon!",
      "imageUrl": "https://placehold.co/600x400/D8B4FE/581C87?text=Week+42"
    },
    // Add more weeks here...
  ];

  @override
  void initState() {
    super.initState();
    // ===== LOGIC FIX: 'widget.week' se shuru karo =====
    // widget.week 1 se shuru hota hai, index 0 se
    _currentWeekIndex =
        (widget.week - 1).clamp(0, weekData.length - 1);

    // ===== 'initialPage' ko set karo taaki seedha uss hafte pe khule =====
    _pageController = PageController(initialPage: _currentWeekIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Week ${weekData[_currentWeekIndex]['week']}'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // ===== PageView (Jahaan saara content hai) =====
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: weekData.length,
              onPageChanged: (index) {
                setState(() {
                  _currentWeekIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final data = weekData[index];
                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Text(
                          data['week']!,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        Text(
                          data['trimester']!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFB794F4),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            data['imageUrl']!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  height: 200,
                                  width: double.infinity,
                                  color: Colors.grey[200],
                                  child: const Center(
                                    child:
                                    Icon(Icons.broken_image, color: Colors.grey),
                                  ),
                                ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Baby Size
                        _buildInfoCard(
                          'Baby is the size of a...',
                          data['babySize']!,
                          Icons.straighten_rounded,
                          const Color(0xFF3B82F6),
                        ),
                        const SizedBox(height: 16),
                        // Baby Development
                        _buildInfoCard(
                          'Baby\'s Development',
                          data['babyDevelopment']!,
                          Icons.child_care_rounded,
                          const Color(0xFF10B981),
                        ),
                        const SizedBox(height: 16),
                        // Mom's Tip
                        _buildInfoCard(
                          'Tip for Mom',
                          data['momTip']!,
                          Icons.lightbulb_outline_rounded,
                          const Color(0xFFF59E0B),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ===== Faltu Bottom Nav Bar HATA DIYA =====
        ],
      ),
    );
  }

  // Helper widget naye cards ke liye
  Widget _buildInfoCard(
      String title, String content, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF374151),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

