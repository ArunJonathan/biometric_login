import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'assessment_page.dart';
import 'result_page.dart';

import '../data/quiz_data.dart';


import '../data/quiz_data.dart';

class ModuleDetailPage extends StatelessWidget {
  final String moduleTitle;

  const ModuleDetailPage({super.key, required this.moduleTitle});

  @override
  Widget build(BuildContext context) {
    
    final quiz = moduleTitle == 'Fraud and Security' ? fraudSecurityQuiz : financialLiteracyQuiz;

    final image = moduleTitle == 'Fraud and Security'
        ? 'assets/fraud.jpg'
        : 'assets/finclusion.jpg';

    final description = moduleTitle == 'Fraud and Security'
        ? 'This module will introduce you to common digital frauds and how to stay secure online.'
        : 'This module will introduce you to the basics of financial literacy.';

    return Scaffold(
      appBar: AppBar(
        title: Text(moduleTitle),
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              image,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Module Description',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(description),
          const SizedBox(height: 24),

          // Take Assessment Button
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AssessmentPage(
                    quizData: quiz,
                    courseTitle: moduleTitle,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.green),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Icon(Icons.edit_document, color: Colors.green),
                  SizedBox(width: 16),
                  Text('Take Assessment', style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          //  View Results Button
          GestureDetector(
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              final total = prefs.getInt('${moduleTitle}_total');
              final correct = prefs.getInt('${moduleTitle}_correct');
              final answers = prefs
                  .getStringList('${moduleTitle}_answers')
                  ?.map(int.parse)
                  .toList();

              if (total != null &&
                  correct != null &&
                  answers != null &&
                  answers.length == quiz.length) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResultPage(
                      total: total,
                      correct: correct,
                      selectedAnswers: answers,
                      quizData: quiz,
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No saved results found!')),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Icon(Icons.bar_chart, color: Colors.white),
                  SizedBox(width: 16),
                  Text('View Results',
                      style: TextStyle(fontSize: 16, color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
