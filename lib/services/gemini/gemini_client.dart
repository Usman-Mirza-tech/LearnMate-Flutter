import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:insurancehero/models/recommended_quiz_models.dart';

class GeminiClient {
  final String apiKey;
  final String model;

  const GeminiClient({
    this.apiKey = 'AIzaSyCPsqkuVB_krfRO49oNP-coWl8lGeOSXRM',
    this.model = 'gemini-1.5-flash',
  });

  Future<List<RecommendedQuiz>> getRecommendedQuizzes({
    required List<QuizSummaryForGemini> quizzes,
    required List<UserQuizInteractionForGemini> userHistory,
    required List<List<UserQuizInteractionForGemini>> otherUsersHistories,
  }) async {
    if (apiKey.isEmpty) {
      return [];
    }

    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey');

    final quizPayload =
        quizzes.map((q) => q.toJson()).toList(growable: false);
    final historyPayload =
        userHistory.map((h) => h.toJson()).toList(growable: false);

    final promptText = StringBuffer()
      ..writeln(
          'You are a recommendation engine that suggests quizzes using collaborative filtering.')
      ..writeln(
          'Collaborative filtering means finding users similar to the current user and recommending quizzes that similar users have taken and performed well on.')
      ..writeln(
          'You receive a list of candidate quizzes, the current user\'s past quiz interactions, and histories from other users.')
      ..writeln(
          'Compare the current user\'s history with other users\' histories to find similar users (based on quiz types, levels, and scores).')
      ..writeln(
          'Then, rank the candidate quizzes from most to least relevant based on what similar users have done.')
      ..writeln()
      ..writeln('CANDIDATE_QUIZZES_JSON:')
      ..writeln(jsonEncode(quizPayload))
      ..writeln()
      ..writeln('CURRENT_USER_HISTORY_JSON:')
      ..writeln(jsonEncode(historyPayload))
      ..writeln()
      ..writeln('OTHER_USERS_HISTORIES_JSON:')
      ..writeln(jsonEncode(otherUsersHistories.map((h) => h.map((i) => i.toJson()).toList()).toList()))
      ..writeln()
      ..writeln(
          'Return ONLY a JSON array of objects, ordered from best to worst, with this exact structure:')
      ..writeln(
          '[{"quizId": "<id from CANDIDATE_QUIZZES_JSON>", "score": 0.0}]')
      ..writeln('The score must be a number between 0 and 1.')
      ..writeln('Do not include any extra commentary or fields.');

    final requestBody = <String, dynamic>{
      'contents': [
        {
          'parts': [
            {'text': promptText.toString()},
          ],
        },
      ],
    };

    try {
      final response = await http.post(
        uri,
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode != 200) {
        return [];
      }

      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = body['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        return [];
      }

      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      if (parts == null || parts.isEmpty) {
        return [];
      }

      final text = parts.first['text'] as String?;
      if (text == null || text.isEmpty) {
        return [];
      }

      final dynamic parsed = jsonDecode(text);
      if (parsed is! List) {
        return [];
      }

      return parsed
          .whereType<Map<String, dynamic>>()
          .map(RecommendedQuiz.fromJson)
          .toList(growable: false);
    } catch (_) {
      return [];
    }
  }
}

