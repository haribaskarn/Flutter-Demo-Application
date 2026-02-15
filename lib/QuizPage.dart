import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'ResultPage.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final dbRef = FirebaseDatabase.instance.ref().child('questions');
  List<dynamic> questions = [];
  int index = 0;
  int score = 0;

  void loadQuestions() async {
    final snapshot = await dbRef.get();
    final Map data = snapshot.value as Map;
    setState(() {
      questions = data.values.toList();
    });
  }

  void saveScore() async {
    // ignore: unused_local_variable
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseDatabase.instance.ref().child('scores/\$uid').set({
      'score': score,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  void answer(bool correct) {
    if (correct) {
      score++;
    }

    if (index < questions.length - 1) {
      setState(() {
        index++;
      });
    } else {
      // ✅ Save score and navigate to result page
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        FirebaseDatabase.instance.ref("scores/${user.uid}").set({
          'score': score,
          'total': questions.length,
          'timestamp': DateTime.now().toIso8601String(),
        });
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ResultPage(score: score, total: questions.length),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final current = questions[index];
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(current['question'], style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),

            ...(current['options'] as List).map((opt) {
              return ElevatedButton(
                onPressed: () => answer(opt == current['answer']),
                child: Text(opt),
              );
            }),
          ],
        ),
      ),
    );
  }
}
