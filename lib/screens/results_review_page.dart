import 'package:flutter/material.dart';

class ResultsReviewPage extends StatelessWidget {
  final List<int?> selectedAnswers;
  final List<Map<String, dynamic>> quizData;

  const ResultsReviewPage({
    super.key,
    required this.selectedAnswers,
    required this.quizData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Results Review'),
        backgroundColor: Colors.green,
      ),
      body: ListView.builder(
        itemCount: quizData.length,
        itemBuilder: (context, index) {
          final question = quizData[index];
          final correctAnswer = question['answer'];
          final userAnswer = selectedAnswers[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Q${index + 1}. ${question['question']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(question['options'].length, (i) {
                      final isCorrect = correctAnswer == i;
                      final isSelected = userAnswer == i;

                      Color color;
                      Icon icon;

                      if (isCorrect) {
                        color = Colors.green;
                        icon = const Icon(Icons.check_circle, color: Colors.green, size: 18);
                      } else if (isSelected) {
                        color = Colors.red;
                        icon = const Icon(Icons.cancel, color: Colors.red, size: 18);
                      } else {
                        color = Colors.black;
                        icon = const Icon(Icons.circle_outlined, color: Colors.grey, size: 18);
                      }

                      return Row(
                        children: [
                          icon,
                          const SizedBox(width: 6),
                          Text(
                            question['options'][i],
                            style: TextStyle(color: color),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
