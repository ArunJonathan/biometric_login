import 'package:flutter/material.dart';
import 'assessment_page.dart';
import 'result_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/quiz_data.dart';

class ModulesPage extends StatelessWidget {
  final String courseTitle;

  const ModulesPage({super.key, required this.courseTitle});

  Future<void> _viewResult(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final total = prefs.getInt('${courseTitle}_total');
    final correct = prefs.getInt('${courseTitle}_correct');
    final answers = prefs.getStringList('${courseTitle}_answers');

    final quiz = courseTitle == 'Finclusion'
        ? financialLiteracyQuiz
        : fraudSecurityQuiz;

    if (total != null && correct != null && answers != null) {
      final parsedAnswers =
          answers.map((e) => int.tryParse(e) ?? -1).toList();

      if (parsedAnswers.length == quiz.length) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultPage(
              total: total,
              correct: correct,
              selectedAnswers: parsedAnswers,
              quizData: quiz,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved data is invalid!')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No saved result found!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final quiz = courseTitle == 'Finclusion'
        ? financialLiteracyQuiz
        : fraudSecurityQuiz;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(courseTitle),
          backgroundColor: Colors.green,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Assessment'),
              Tab(text: 'Contents'),
              Tab(text: 'Feedback'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.assignment),
                      title: const Text("Take Assessment"),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AssessmentPage(
                              courseTitle: courseTitle,
                              quizData: quiz,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.insert_chart),
                      title: const Text("View Results"),
                      onTap: () => _viewResult(context),
                    ),
                  ),
                ],
              ),
            ),
            const Center(child: Text("Contents Coming Soon")),
            const Center(child: Text("Feedback Feature Coming Soon")),
          ],
        ),
      ),
    );
  }
}
