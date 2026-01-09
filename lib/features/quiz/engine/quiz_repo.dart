import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'quiz_models.dart';

class QuizRepo {
  Future<QuizData> load() async {
    final remote = await FirebaseFirestore.instance
        .collection('content')
        .doc('quiz')
        .get();
    final remoteData = remote.data()?['data'];
    Map<String, dynamic> decoded;
    if (remoteData is Map<String, dynamic>) {
      decoded = remoteData;
    } else {
      final raw = await rootBundle.loadString('assets/quiz.json');
      decoded = jsonDecode(raw) as Map<String, dynamic>;
    }

    final config = QuizConfig.fromJson(decoded['quiz'] as Map<String, dynamic>);
    final questions = (decoded['questions'] as List)
        .cast<Map<String, dynamic>>()
        .map(QuizQuestion.fromJson)
        .toList();

    return QuizData(config: config, questions: questions);
  }
}
