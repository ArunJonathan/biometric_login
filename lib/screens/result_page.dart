import 'package:flutter/material.dart';

class ResultPage extends StatelessWidget {
  final int total;
  final int correct;
  final List<int?> selectedAnswers;
  final List<Map<String, dynamic>> quizData;

  const ResultPage({
    super.key,
    required this.total,
    required this.correct,
    required this.selectedAnswers,
    required this.quizData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment Result'),
        backgroundColor: Colors.green,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'You got $correct out of $total correct!',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ...List.generate(quizData.length, (index) {
            final question = quizData[index];
            final selected = selectedAnswers[index];
            final correctAnswer = question['answer'];
            return Card(
              color: selected == correctAnswer ? Colors.green[50] : Colors.red[50],
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Q${index + 1}: ${question['question']}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(question['options'].length, (optIndex) {
                      final optionText = question['options'][optIndex];
                      final isCorrect = optIndex == correctAnswer;
                      final isSelected = optIndex == selected;
                      return Row(
                        children: [
                          Icon(
                            isCorrect
                                ? Icons.check_circle
                                : isSelected
                                    ? Icons.cancel
                                    : Icons.circle_outlined,
                            color: isCorrect
                                ? Colors.green
                                : isSelected
                                    ? Colors.red
                                    : Colors.grey,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(optionText)),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
