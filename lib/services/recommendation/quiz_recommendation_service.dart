import 'package:insurancehero/models/paper_model.dart';
import 'package:insurancehero/models/quiz_history_model.dart';
import 'package:insurancehero/models/recommended_quiz_models.dart';
import 'package:insurancehero/services/firebase/quizz_service.dart';
import 'package:insurancehero/services/gemini/gemini_client.dart';

class QuizRecommendationService {
  final QuizService _quizService;
  final GeminiClient _geminiClient;

  QuizRecommendationService({
    QuizService? quizService,
    GeminiClient? geminiClient,
  })  : _quizService = quizService ?? QuizService(),
        _geminiClient = geminiClient ?? const GeminiClient();

  List<PaperModel>? _cachedRecommendations;
  DateTime? _lastFetched;
  final Duration cacheDuration = const Duration(minutes: 10);

  Future<List<PaperModel>> fetchRecommendedPapersForCurrentUser() async {
    if (_cachedRecommendations != null &&
        _lastFetched != null &&
        DateTime.now().difference(_lastFetched!) < cacheDuration) {
      return _cachedRecommendations!;
    }

    final List<QuizHistoryModel> history = await _quizService.myQuizz();
    final List<dynamic> subjects = await _quizService.getMySubjects();

    final List<PaperModel> allPapers = [];
    for (final dynamic subject in subjects) {
      final List<PaperModel> papers =
          await _quizService.getPaper(subject.toString());
      allPapers.addAll(papers);
      if (allPapers.length >= 40) {
        break;
      }
    }

    // Cold start: don't recommend until the user has history.
    if (history.isEmpty) {
      _cachedRecommendations = const [];
      _lastFetched = DateTime.now();
      return const [];
    }

    if (allPapers.isEmpty) {
      _cachedRecommendations = const [];
      _lastFetched = DateTime.now();
      return const [];
    }

    final List<QuizSummaryForGemini> quizSummaries = allPapers
        .map(
          (paper) => QuizSummaryForGemini(
            id: _buildQuizId(paper.title, paper.lessonNo),
            title: paper.title,
            subject: paper.subject,
            level: paper.lessonNo,
            imageUrl: null,
          ),
        )
        .toList(growable: false);

    final List<UserQuizInteractionForGemini> interactions = history
        .map(
          (quiz) => UserQuizInteractionForGemini(
            quizId: _buildQuizId(quiz.type, quiz.level),
            level: quiz.level,
            scoreText:
                quiz.totalQuestions == null || quiz.correctAns == null
                    ? null
                    : '${quiz.correctAns}/${quiz.totalQuestions}',
            day: quiz.day,
          ),
        )
        .toList(growable: false);

    final List<RecommendedQuiz> recommendations =
        await _geminiClient.getRecommendedQuizzes(
      quizzes: quizSummaries,
      userHistory: interactions,
    );

    final Map<String, PaperModel> paperById = {
      for (final paper in allPapers)
        _buildQuizId(paper.title, paper.lessonNo): paper,
    };

    final List<PaperModel> ordered = [];

    for (final rec in recommendations) {
      final PaperModel? paper = paperById[rec.quizId];
      if (paper != null && !ordered.contains(paper)) {
        ordered.add(paper);
      }
    }

    if (ordered.isEmpty) {
      ordered.addAll(allPapers);
    } else if (ordered.length < allPapers.length) {
      for (final paper in allPapers) {
        if (!ordered.contains(paper)) {
          ordered.add(paper);
        }
      }
    }

    _cachedRecommendations = ordered;
    _lastFetched = DateTime.now();
    return ordered;
  }

  String _buildQuizId(String? title, String? level) {
    final String t = (title ?? '').trim();
    final String l = (level ?? '').trim();
    return '${t}_$l';
  }
}

