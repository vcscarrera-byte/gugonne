class QuizConfig {
  final String id;
  final String title;
  final int timeLimitSeconds;
  final bool shuffleQuestions;
  final bool shuffleOptions;
  final int pointsPerCorrect;
  final int penaltyPerWrong;
  final bool showExplanation;

  QuizConfig({
    required this.id,
    required this.title,
    required this.timeLimitSeconds,
    required this.shuffleQuestions,
    required this.shuffleOptions,
    required this.pointsPerCorrect,
    required this.penaltyPerWrong,
    required this.showExplanation,
  });

  factory QuizConfig.fromJson(Map<String, dynamic> json) {
    return QuizConfig(
      id: json['id'] as String,
      title: json['title'] as String,
      timeLimitSeconds: (json['timeLimitSeconds'] as num).toInt(),
      shuffleQuestions: json['shuffleQuestions'] as bool? ?? true,
      shuffleOptions: json['shuffleOptions'] as bool? ?? true,
      pointsPerCorrect: (json['pointsPerCorrect'] as num?)?.toInt() ?? 10,
      penaltyPerWrong: (json['penaltyPerWrong'] as num?)?.toInt() ?? 0,
      showExplanation: json['showExplanation'] as bool? ?? true,
    );
  }
}

class QuizQuestion {
  final String id;
  final String topic;
  final String difficulty;
  final String vignette;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  QuizQuestion({
    required this.id,
    required this.topic,
    required this.difficulty,
    required this.vignette,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as String,
      topic: json['topic'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'medium',
      vignette: json['vignette'] as String? ?? '',
      question: json['question'] as String,
      options: (json['options'] as List).map((e) => e.toString()).toList(),
      correctIndex: (json['correctIndex'] as num).toInt(),
      explanation: json['explanation'] as String? ?? '',
    );
  }
}

class QuizData {
  final QuizConfig config;
  final List<QuizQuestion> questions;

  QuizData({required this.config, required this.questions});
}
