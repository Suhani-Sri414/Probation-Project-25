import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:html_unescape/html_unescape.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quizee_app/complete_page.dart';
import 'package:quizee_app/options.dart';

class HomeScreen extends StatefulWidget {
  final String subject;
  const HomeScreen(this.subject, {super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List responseData = [];
  int number = 0;
  int score = 0;
  int correctCount = 0;
  int wrongCount = 0;
  bool answered = false;
  String selectedOption = '';
  List<String> shuffledOptions = [];
  late Timer _timer;
  int _secondRemaining = 15;
  final HtmlUnescape unescape = HtmlUnescape();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Map<String, int> categories = {
    'Computers': 18,
    'Mathematics': 19,
    'Mythology': 10,
  };

  @override
  void initState() {
    super.initState();
    fetchQuestions();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> fetchQuestions() async {
    int categoryId = categories[widget.subject] ?? 0;
    final response = await http.get(
      Uri.parse(
          'https://opentdb.com/api.php?amount=10&category=$categoryId&type=multiple'),
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body)['results'];
      setState(() {
        responseData = data;
        number = 0;
        score = 0;
        correctCount = 0;
        wrongCount = 0;
        _secondRemaining = 15;
        answered = false;
        selectedOption = '';
        updateShuffleOption();
      });
      startTimer();
    } else {
      throw Exception('Failed to fetch questions');
    }
  }

  void startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondRemaining > 0) {
          _secondRemaining--;
        } else {
          nextQuestion();
        }
      });
    });
  }

  void updateShuffleOption() {
    if (responseData.isEmpty) return;

    List<String> options = [
      unescape.convert(responseData[number]['correct_answer']),
      ...((responseData[number]['incorrect_answers'] as List)
          .map((e) => unescape.convert(e))),
    ];

    options.shuffle();
    shuffledOptions = options;
  }

  void checkAnswer(String option) {
    if (answered) return;

    setState(() {
      answered = true;
      selectedOption = option;
      bool isCorrect =
          option == unescape.convert(responseData[number]['correct_answer']);
      if (isCorrect) {
        score++;
        correctCount++;
      } else {
        wrongCount++;
      }
    });

    Future.delayed(const Duration(seconds: 1), () {
      nextQuestion();
    });
  }

  void nextQuestion() {
    if (number >= responseData.length - 1) {
      completed();
      return;
    }
    setState(() {
      number++;
      _secondRemaining = 15;
      answered = false;
      selectedOption = '';
      updateShuffleOption();
    });
  }

  Future<void> completed() async {
    _timer.cancel();

    final user = _auth.currentUser;
    if (user != null) {
      final userDoc = _firestore.collection('users').doc(user.uid);
      final snapshot = await userDoc.get();

      int previousBest = 0;
      if (snapshot.exists && snapshot.data()!.containsKey('bestScore')) {
        previousBest = snapshot['bestScore'];
      }

      if (score > previousBest) {
        await userDoc.set({
          'email': user.email,
          'bestScore': score,
          'lastScore': score,
        }, SetOptions(merge: true));
      } else {
        await userDoc.set({
          'email': user.email,
          'lastScore': score,
        }, SetOptions(merge: true));
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => Completed(
          totalQuestions: responseData.length,
          correctAnswers: correctCount,
          wrongAnswers: wrongCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0D2B), Color(0xFF1A1A40)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 90, left: 16, right: 16),
          child: Column(
            children: [
              // Question + Timer Container
              SizedBox(
                height: 300,
                width: double.infinity,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 24, 39, 78),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.4),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 70,
                      left: 40,
                      child: Text(
                        "Question ${number + 1}/${responseData.length}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 160,
                      left: 20,
                      right: 20,
                      child: Text(
                        responseData.isNotEmpty
                            ? unescape
                                .convert(responseData[number]['question'])
                            : '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 50,
                      right: 40,
                      child: CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.white,
                        child: Text(
                          _secondRemaining.toString(),
                          style: const TextStyle(
                            color: Colors.deepPurple,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: ListView.builder(
                  itemCount: shuffledOptions.length,
                  itemBuilder: (context, index) {
                    String option = shuffledOptions[index];
                    bool isCorrect = option ==
                        unescape
                            .convert(responseData[number]['correct_answer']);
                    Color optionColor = Colors.white;

                    if (answered) {
                      if (option == selectedOption) {
                        optionColor = isCorrect ? Colors.green : Colors.red;
                      } else if (isCorrect) {
                        optionColor = Colors.green;
                      }
                    }

                    return GestureDetector(
                      onTap: () => checkAnswer(option),
                      child: Options(
                        option: option,
                        color: optionColor,
                        onTap: () => checkAnswer(option),
                      ),
                    );
                  },
                ),
              ),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 67, 41, 174),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: answered ? nextQuestion : null,
                child: const Text(
                  "Next",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
