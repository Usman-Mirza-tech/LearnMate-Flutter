class QuizSummaryForGemini {
  final String id;
  final String? title;
  final String? subject;
  final String? level;
  final String? imageUrl;

  const QuizSummaryForGemini({
    required this.id,
    this.title,
    this.subject,
    this.level,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'level': level,
      'imageUrl': imageUrl,
    };
  }
}

class UserQuizInteractionForGemini {
  final String quizId;
  final String? level;
  final String? scoreText;
  final String? day;

  const UserQuizInteractionForGemini({
    required this.quizId,
    this.level,
    this.scoreText,
    this.day,
  });

  Map<String, dynamic> toJson() {
    return {
      'quizId': quizId,
      'level': level,
      'scoreText': scoreText,
      'day': day,
    };
  }
}

class RecommendedQuiz {
  final String quizId;
  final double score;

  const RecommendedQuiz({
    required this.quizId,
    required this.score,
  });

  factory RecommendedQuiz.fromJson(Map<String, dynamic> json) {
    return RecommendedQuiz(
      quizId: json['quizId'] as String,
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

