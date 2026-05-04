import 'dart:convert';
import 'dart:io';

/// Service to parse PDF quiz files and convert them to JSON format
class PDFParserService {
  /// Expected PDF structure for quiz questions:
  /// Title: [Quiz Title]
  /// Subject: [Subject Name]
  /// Duration: [Minutes]
  /// Description: [Optional Description]
  /// ---
  /// Q1. Question text here?
  /// A) Option A
  /// B) Option B
  /// C) Option C
  /// D) Option D
  /// Answer: B
  /// ---
  /// Q2. Next question...

  /// Parse TXT or JSON file and extract quiz data as JSON
  /// Expected TXT structure for quiz questions:
  /// Title: [Quiz Title]
  /// Subject: [Subject Name]
  /// Duration: [Minutes]
  /// Description: [Optional Description]
  /// ---
  /// Q1. Question text here?
  /// A) Option A
  /// B) Option B
  /// C) Option C
  /// D) Option D
  /// Answer: B
  /// ---
  /// Q2. Next question...
  static Future<Map<String, dynamic>> parseQuizFile(File quizFile) async {
    try {
      String fileName = quizFile.uri.pathSegments.isNotEmpty
          ? quizFile.uri.pathSegments.last
          : quizFile.path;
      print('📄 PDFParserService: Parsing file - $fileName');
      print('📄 PDFParserService: File size - ${quizFile.lengthSync()} bytes');

      final fileNameLower = fileName.toLowerCase();

      if (fileNameLower.endsWith('.txt')) {
        final extractedText = await quizFile.readAsString();
        print('📄 PDFParserService: Read TXT file');

        final questions = _parseQuestionsFromText(extractedText);
        print('📄 PDFParserService: Parsed ${questions.length} questions');

        return {
          'title': 'Quiz from TXT',
          'subject': 'Imported',
          'duration': 30,
          'description': 'Uploaded from file: $fileName',
          'questions': questions,
        };
      }

      if (fileNameLower.endsWith('.json')) {
        final content = await quizFile.readAsString();
        final decoded = jsonDecode(content);
        print('✅ PDFParserService: Loaded JSON file');

        if (decoded is Map<String, dynamic>) {
          return decoded;
        }

        if (decoded is List) {
          return {
            'title': 'Quiz from JSON',
            'subject': 'Imported',
            'duration': 30,
            'description': 'Loaded from JSON file: $fileName',
            'questions': decoded,
          };
        }

        return {'error': 'Invalid JSON format'};
      }

      throw Exception('Unsupported file format. Use TXT or JSON files only.');
    } catch (e) {
      print('🔴 PDFParserService Error: $e');
      rethrow;
    }
  }

  /// Parse questions from extracted text
  /// Expected format:
  /// Q1. Question text?
  /// A) Option A
  /// B) Option B
  /// C) Option C
  /// D) Option D
  /// Answer: B
  /// ---
  static List<Map<String, dynamic>> _parseQuestionsFromText(String text) {
    List<Map<String, dynamic>> questions = [];

    try {
      final normalized = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
      List<String> questionBlocks;

      if (normalized.contains(RegExp(r'[-]{3,}'))) {
        questionBlocks = normalized.split(RegExp(r'[-]{3,}'));
      } else {
        questionBlocks = _splitQuestionBlocks(normalized);
      }

      for (String block in questionBlocks) {
        block = block.trim();
        if (block.isEmpty) continue;

        final question = _parseQuestionBlock(block);
        if (question != null) {
          questions.add(question);
        }
      }

      return questions;
    } catch (e) {
      print('🔴 Question Parsing Error: $e');
      return [];
    }
  }

  static List<String> _splitQuestionBlocks(String text) {
    final blocks = <String>[];
    final regex = RegExp(
      r'(?=(?:^|\n)(?:Q\s*\d+[\.)]?|Question\s*\d+[\.)]?|\d+[\.)]?))',
      caseSensitive: false,
      multiLine: true,
    );

    final matches = regex.allMatches(text).toList();
    if (matches.isEmpty) {
      return [text];
    }

    for (var i = 0; i < matches.length; i++) {
      final start = matches[i].start;
      final end = i + 1 < matches.length ? matches[i + 1].start : text.length;
      final block = text.substring(start, end).trim();
      if (block.isNotEmpty) {
        blocks.add(block);
      }
    }

    return blocks;
  }

  /// Parse individual question block
  static Map<String, dynamic>? _parseQuestionBlock(String block) {
    try {
      final lines = block
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();

      if (lines.isEmpty) return null;

      String questionText = '';
      int optionStartIndex = 0;
      final questionPrefix = RegExp(
        r'^(?:Q\s*\d+[\.)]?|Question\s*\d+[\.)]?|\d+[\.)]?)\s*',
        caseSensitive: false,
      );

      for (int i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (questionPrefix.hasMatch(line)) {
          questionText = line.replaceFirst(questionPrefix, '').trim();
          optionStartIndex = i + 1;
          break;
        } else if (i == 0 && !RegExp(r'^[A-D][\.\)\-:]').hasMatch(line)) {
          questionText = line;
          optionStartIndex = 1;
          break;
        }
      }

      if (questionText.isEmpty) return null;

      Map<String, String> options = {'A': '', 'B': '', 'C': '', 'D': ''};
      String correctAnswer = '';
      final optionPattern = RegExp(r'^([A-D])[\.\)\-:]\s*(.*)', caseSensitive: false);
      final answerPattern = RegExp(r'^(?:Answer|Correct|Ans|Correct Answer)[:\s-]*([A-D])',
          caseSensitive: false);

      for (int i = optionStartIndex; i < lines.length; i++) {
        final line = lines[i];
        final answerMatch = answerPattern.firstMatch(line);
        if (answerMatch != null) {
          correctAnswer = answerMatch.group(1)!.toUpperCase();
          continue;
        }

        final optionMatch = optionPattern.firstMatch(line);
        if (optionMatch != null) {
          final optionLetter = optionMatch.group(1)!.toUpperCase();
          final optionText = optionMatch.group(2)?.trim() ?? '';
          options[optionLetter] = optionText;
        }
      }

      if (correctAnswer.isEmpty) {
        for (final line in lines.reversed) {
          if (RegExp(r'^[A-D]$', caseSensitive: false).hasMatch(line)) {
            correctAnswer = line.toUpperCase();
            break;
          }
        }
      }

      if (options.values.any((value) => value.isEmpty) || correctAnswer.isEmpty) {
        print('⚠️ Incomplete question - missing options or answer: $questionText');
        return null;
      }

      return {
        'question': questionText,
        'A': options['A'],
        'B': options['B'],
        'C': options['C'],
        'D': options['D'],
        'correctAns': correctAnswer,
      };
    } catch (e) {
      print('⚠️ Error parsing question block: $e');
      return null;
    }
  }

  /// Validate quiz JSON structure
  static bool validateQuizJSON(Map<String, dynamic> quizData) {
    try {
      // Check required fields
      if (!quizData.containsKey('title') ||
          quizData['title'].toString().isEmpty) {
        print('🔴 Validation: Missing or empty title');
        return false;
      }

      if (!quizData.containsKey('subject') ||
          quizData['subject'].toString().isEmpty) {
        print('🔴 Validation: Missing or empty subject');
        return false;
      }

      if (!quizData.containsKey('duration')) {
        print('🔴 Validation: Missing duration');
        return false;
      }

      if (quizData['duration'] is String) {
        final parsed = int.tryParse(quizData['duration']);
        if (parsed != null) {
          quizData['duration'] = parsed;
        }
      }

      if (quizData['duration'] is! int) {
        print('🔴 Validation: Invalid duration');
        return false;
      }

      if (!quizData.containsKey('questions') ||
          quizData['questions'] is! List) {
        print('🔴 Validation: Invalid or missing questions array');
        return false;
      }

      // Validate question structure
      List<dynamic> questions = quizData['questions'];
      for (int i = 0; i < questions.length; i++) {
        var q = questions[i];
        if (q is! Map) {
          print('🔴 Validation: Question $i is not a Map');
          return false;
        }

        if (!q.containsKey('question') || q['question'].toString().isEmpty) {
          print('🔴 Validation: Question $i has empty text');
          return false;
        }

        if (!q.containsKey('A') ||
            !q.containsKey('B') ||
            !q.containsKey('C') ||
            !q.containsKey('D')) {
          print('🔴 Validation: Question $i missing options A-D');
          return false;
        }

        if (!q.containsKey('correctAns') ||
            q['correctAns'].toString().isEmpty) {
          print('🔴 Validation: Question $i missing correct answer');
          return false;
        }
      }

      print('✅ Validation: Quiz JSON is valid');
      return true;
    } catch (e) {
      print('🔴 Validation Error: $e');
      return false;
    }
  }

  /// Convert quiz JSON to quiz document format
  static Map<String, dynamic> convertToQuizDocument(
    Map<String, dynamic> quizJSON,
    String teacherId,
    String? description,
  ) {
    try {
      // Convert questions to Firebase format
      List<Map<String, dynamic>> convertedQuestions = [];
      for (var q in quizJSON['questions'] ?? []) {
        convertedQuestions.add({
          'question': q['question'] ?? '',
          'A': q['A'] ?? '',
          'B': q['B'] ?? '',
          'C': q['C'] ?? '',
          'D': q['D'] ?? '',
          'correctAns': q['correctAns'] ?? '',
        });
      }

      return {
        'title': quizJSON['title'] ?? 'Untitled',
        'subject': quizJSON['subject'] ?? 'Other',
        'timer': quizJSON['duration'] ?? 30,
        'description': description ?? quizJSON['description'] ?? '',
        'creatorId': teacherId,
        'createdAt': DateTime.now(),
        'questions': convertedQuestions,
        'attemptedUsers': [],
        'paperId': '', // Will be set to doc ID after creation
        'uploadedFromFile': true,
        'fileMetadata': {
          'uploadedAt': DateTime.now(),
          'uploadedBy': teacherId,
        },
      };
    } catch (e) {
      print('🔴 Conversion Error: $e');
      rethrow;
    }
  }

  /// Parse manual JSON string and return quiz data
  static Map<String, dynamic>? parseJSONString(String jsonString) {
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is Map<String, dynamic>) {
        print('✅ JSON String parsed successfully');
        return decoded;
      }
      print('🔴 JSON String did not decode to Map');
      return null;
    } catch (e) {
      print('🔴 JSON Parse Error: $e');
      return null;
    }
  }

  /// Generate sample quiz JSON for reference
  static String generateSampleQuizJSON() {
    Map<String, dynamic> sample = {
      'title': 'Sample Quiz',
      'subject': 'Mathematics',
      'duration': 30,
      'description': 'This is a sample quiz created from JSON',
      'questions': [
        {
          'question': 'What is 2 + 2?',
          'A': '3',
          'B': '4',
          'C': '5',
          'D': '6',
          'correctAns': 'B',
        },
        {
          'question': 'What is 5 × 3?',
          'A': '12',
          'B': '15',
          'C': '18',
          'D': '21',
          'correctAns': 'B',
        },
      ],
    };

    return jsonEncode(sample);
  }
}
