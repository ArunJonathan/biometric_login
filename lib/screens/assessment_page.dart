import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'result_page.dart';

class AssessmentPage extends StatefulWidget {
  final List<Map<String, dynamic>> quizData;
  final String courseTitle;

  const AssessmentPage({
    super.key,
    required this.quizData,
    required this.courseTitle,
  });

  @override
  State<AssessmentPage> createState() => _AssessmentPageState();
}

class _AssessmentPageState extends State<AssessmentPage> {
  int currentQuestion = 0;
  int totalSeconds = 600;
  late PageController _pageController;
  late List<int?> selectedAnswers;
  final _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadSelectedAnswers(); // Load saved answers if any
    _startTimer();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    if (_auth.currentUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please log in to access the assessment.')),
        );
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  Future<void> _loadSelectedAnswers() async {
    final prefs = await SharedPreferences.getInstance();
    final savedAnswers = prefs.getStringList('${widget.courseTitle}_answers') ?? [];
    selectedAnswers = savedAnswers
        .map((e) => e == '-1' ? null : int.tryParse(e))
        .toList()
        .sublist(0, widget.quizData.length)
        .cast<int?>();
    if (selectedAnswers.length < widget.quizData.length) {
      selectedAnswers = List<int?>.filled(widget.quizData.length, null)
        ..setAll(0, selectedAnswers);
    }
    if (mounted) setState(() {});
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted && totalSeconds > 0) {
        setState(() => totalSeconds--);
        return true;
      }
      if (mounted && totalSeconds == 0) {
        _submitAssessment(); // Auto-submit on time expiry
      }
      return false;
    });
  }

  String get formattedTime {
    final min = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final sec = (totalSeconds % 60).toString().padLeft(2, '0');
    return "$min:$sec";
  }

  Future<void> _submitAssessment() async {
    int correct = 0;
    for (int i = 0; i < widget.quizData.length; i++) {
      if (selectedAnswers[i] == widget.quizData[i]['answer']) {
        correct++;
      }
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('${widget.courseTitle}_total', widget.quizData.length);
      await prefs.setInt('${widget.courseTitle}_correct', correct);
      await prefs.setStringList(
        '${widget.courseTitle}_answers',
        selectedAnswers.map((e) => e?.toString() ?? '-1').toList(),
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(
            total: widget.quizData.length,
            correct: correct,
            selectedAnswers: selectedAnswers.map((e) => e ?? -1).toList(),
            quizData: widget.quizData,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting assessment: $e')),
        );
      }
    }
  }

  Widget _buildOption(int index, String text, int questionIndex) {
    bool isSelected = selectedAnswers[questionIndex] == index;
    bool isCorrect = selectedAnswers[questionIndex] == widget.quizData[questionIndex]['answer'];

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedAnswers[questionIndex] = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? (isCorrect ? Colors.green[100] : Colors.red[100])
              : Colors.white,
          border: Border.all(color: isSelected ? (isCorrect ? Colors.green : Colors.red) : Colors.grey),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(String.fromCharCode(65 + index)),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(int index, Map<String, dynamic> question) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question['question'],
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < question['options'].length; i++)
              _buildOption(i, question['options'][i], index),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: currentQuestion > 0
                      ? () {
                          setState(() => currentQuestion--);
                          _pageController.jumpToPage(currentQuestion);
                        }
                      : null,
                ),
                if (index == widget.quizData.length - 1)
                  ElevatedButton(
                    onPressed: totalSeconds > 0 ? _submitAssessment : null,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("Submit"),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: () {
                      setState(() => currentQuestion++);
                      _pageController.jumpToPage(currentQuestion);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Assessment - ${widget.courseTitle}"),
        backgroundColor: Colors.green,
        actions: [
          if (_auth.currentUser != null)
            TextButton(
              onPressed: _submitAssessment,
              child: const Text("Submit Now", style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Text("Time Left: $formattedTime", style: const TextStyle(fontSize: 18)),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.quizData.length,
              itemBuilder: (_, index) {
                return _buildQuestionCard(index, widget.quizData[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}