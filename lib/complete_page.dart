import 'package:flutter/material.dart';
import 'package:quizee_app/default_page.dart';
import 'package:quizee_app/home.dart';
import 'package:quizee_app/leaderboard_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Completed extends StatelessWidget {
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;

  const Completed({
    super.key,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
  });
  void saveScore(String username, int score) async {
  await FirebaseFirestore.instance.collection('leaderboard').add({
    'username': username,
    'score': score,
    'timestamp': FieldValue.serverTimestamp(),
  });
}

  @override
  Widget build(BuildContext context) {
    int score = correctAnswers * 10;
    double completionPercent =
        (correctAnswers + wrongAnswers) / totalQuestions * 100;

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0D0D2B), Color(0xFF1A1A40)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Score Circle with galaxy gradient
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Colors.deepPurple, Colors.purpleAccent],
                      center: Alignment(-0.2, -0.2),
                      radius: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purpleAccent.withOpacity(0.5),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    radius: 85,
                    backgroundColor: Colors.black.withOpacity(0.3),
                    child: CircleAvatar(
                      radius: 71,
                      backgroundColor: Colors.black.withOpacity(0.4),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.deepPurple.shade50,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Your Score',
                              style: TextStyle(
                                  fontSize: 20, color: Colors.deepPurple),
                            ),
                            RichText(
                              text: TextSpan(
                                text: '$score',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                                children: const [
                                  TextSpan(
                                    text: ' pt',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepPurple,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 150),

                // Stats Container
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.purpleAccent, width: 1.5),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _statItem('Completion',
                              '${completionPercent.toStringAsFixed(0)}%',
                              Colors.purpleAccent),
                          _statItem('Total\nQuestions', '$totalQuestions',
                              Colors.purpleAccent),
                        ],
                      ),
                      const SizedBox(height: 45),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _statItem('Correct', correctAnswers.toString(),
                              Colors.greenAccent),
                          _statItem(
                              'Wrong', wrongAnswers.toString(), Colors.redAccent),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 150),

                // Action Buttons
                _actionButtonsRow(context),

                const SizedBox(height: 150),

                
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 15,
              width: 15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _actionButtonsRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _iconButton(
            icon: Icons.refresh,
            color: Colors.deepPurpleAccent,
            label: 'Play Again',
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => HomeScreen('Science: Computers')),
              );
            },
          ),
          _iconButton(
            icon: Icons.leaderboard,
            color: Colors.purple,
            label: 'Leaderboard',
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => LeaderboardScreen()),
              );
            },
          ),
          _iconButton(
            icon: Icons.home,
            color: Colors.purpleAccent,
            label: 'Home',
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => DefaultPage()),
              );
            },
          ),
          
        ],
      ),
    );
  }

  

  Widget _iconButton({
    required IconData icon,
    required Color color,
    required String label,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.8),
            radius: 35,
            child: Icon(icon, size: 35, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
