import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/firebase_instances.dart';

class FirestoreSeed {
  static const String titlesDocId = 'iQJ1NqTmLw0ugCoOSMVu';

  /// Writes a single document in `titles` that contains an array field `titles`.
  static Future<void> seedTitles() async {
    final docRef = firebaseFirestore.collection('titles').doc(titlesDocId);
    await docRef.set({
      'titles': ['Mathematics', 'English', 'Science']
    });
  }

  /// Add a new title to the titles collection if not already present
  static Future<void> addTitleToCollection(String title) async {
    try {
      print('📝 FirestoreSeed: Adding title "$title" to collection');
      final docRef = firebaseFirestore.collection('titles').doc(titlesDocId);

      await docRef.update({
        'titles': FieldValue.arrayUnion([title])
      }).catchError((e) {
        // If document doesn't exist, create it
        if (e.toString().contains('NOT_FOUND')) {
          return docRef.set({
            'titles': [title]
          });
        }
        throw e;
      });

      print('✅ FirestoreSeed: Title "$title" added successfully');
    } catch (e) {
      print('🔴 FirestoreSeed Error adding title: $e');
    }
  }

  /// Add a new subject collection if it doesn't exist
  static Future<void> ensureSubjectExists(String subject) async {
    try {
      print('📚 FirestoreSeed: Ensuring subject "$subject" exists');
      final subjectDoc = firebaseFirestore.collection('subjects').doc(subject);

      // Check if subject document exists, if not create empty doc reference
      final snap = await subjectDoc.get();
      if (!snap.exists) {
        // Create a hidden metadata doc for the subject
        await subjectDoc.set({
          'title': subject,
        });
        print('✅ FirestoreSeed: Subject "$subject" created');
      }
    } catch (e) {
      print('⚠️ FirestoreSeed Warning: ${e.toString()}');
    }
  }

  /// Add a course (quiz) to Firestore from JSON data
  /// Useful for both manual creation and PDF-uploaded quizzes
  static Future<String> addCourseFromJSON({
    required String subject,
    required String teacherId,
    required Map<String, dynamic> courseData,
  }) async {
    try {
      print('📚 FirestoreSeed: Adding course from JSON');
      print('📚 Subject: $subject, Teacher: $teacherId');

      // Validate required fields
      if (!courseData.containsKey('title') ||
          courseData['title'].toString().isEmpty) {
        throw Exception('Course title is required');
      }

      if (!courseData.containsKey('questions') ||
          (courseData['questions'] as List).isEmpty) {
        throw Exception('Course must have at least one question');
      }

      // Add title to titles collection
      await addTitleToCollection(subject);

      // Ensure subject exists
      await ensureSubjectExists(subject);

      // Prepare course document
      DocumentReference courseDoc = await firebaseFirestore
          .collection('subjects')
          .doc(subject)
          .collection('papers')
          .add({
        'title': courseData['title'] ?? 'Untitled Course',
        'timer': courseData['timer'] ?? courseData['duration'] ?? 30,
        'creatorId': teacherId,
        'createdAt': FieldValue.serverTimestamp(),
        'questions': courseData['questions'] ?? [],
        'attemptedUsers': courseData['attemptedUsers'] ?? [],
        'paperId': '', // Will be updated below
        'uploadedFromFile': courseData['uploadedFromFile'] ?? false,
        'fileMetadata': courseData['fileMetadata'],
      });

      // Update paperId to match document ID
      await courseDoc.update({'paperId': courseDoc.id});

      // Add quiz to teacher's createdQuizzes array
      await firebaseFirestore.collection('teachers').doc(teacherId).update({
        'createdQuizzes': FieldValue.arrayUnion([courseDoc.id])
      }).catchError((e) {
        print('⚠️ Could not update teacher quizzes: $e');
      });

      print(
          '✅ FirestoreSeed: Course added successfully with ID: ${courseDoc.id}');
      return courseDoc.id;
    } catch (e) {
      print('🔴 FirestoreSeed Error adding course: $e');
      rethrow;
    }
  }

  /// Batch add multiple courses from JSON array
  static Future<List<String>> addCoursesFromJSON({
    required String subject,
    required String teacherId,
    required List<Map<String, dynamic>> coursesData,
  }) async {
    try {
      print('📚 FirestoreSeed: Batch adding ${coursesData.length} courses');
      List<String> courseIds = [];

      for (var course in coursesData) {
        try {
          String courseId = await addCourseFromJSON(
            subject: subject,
            teacherId: teacherId,
            courseData: course,
          );
          courseIds.add(courseId);
        } catch (e) {
          print('⚠️ Failed to add course "${course['title']}": $e');
        }
      }

      print(
          '✅ FirestoreSeed: Batch added ${courseIds.length} courses successfully');
      return courseIds;
    } catch (e) {
      print('🔴 FirestoreSeed Error batch adding courses: $e');
      rethrow;
    }
  }

  /// Creates `subjects/{subject}/papers` with one sample paper per subject.
  static Future<void> seedSubjectsAndPapers() async {
    final Map<String, List<Map<String, dynamic>>> data = {
      'Mathematics': [
        {
          'title': 'Algebra Basics',
          'timer': 60,
          'lessonNo': '1',
          'paperId': 'math_paper_1',
          'attemptedUsers': [],
          'questions': [
            {
              'question': 'What is 2 + 2?',
              'A': '3',
              'B': '4',
              'C': '5',
              'D': '6',
              'correctAns': 'B'
            },
            {
              'question': 'What is 5 - 3?',
              'A': '1',
              'B': '2',
              'C': '3',
              'D': '4',
              'correctAns': 'B'
            },
            {
              'question': 'What is 6 × 3?',
              'A': '12',
              'B': '15',
              'C': '18',
              'D': '21',
              'correctAns': 'C'
            },
            {
              'question': 'What is 12 ÷ 4?',
              'A': '2',
              'B': '3',
              'C': '4',
              'D': '6',
              'correctAns': 'B'
            },
            {
              'question': 'What is the value of x if x + 5 = 10?',
              'A': '3',
              'B': '4',
              'C': '5',
              'D': '6',
              'correctAns': 'C'
            },
            {
              'question': 'Solve: 9 − 7 = ?',
              'A': '1',
              'B': '2',
              'C': '3',
              'D': '4',
              'correctAns': 'B'
            },
            {
              'question': 'What is 7 × 8?',
              'A': '54',
              'B': '56',
              'C': '58',
              'D': '64',
              'correctAns': 'B'
            },
            {
              'question': 'What is the square of 5?',
              'A': '10',
              'B': '20',
              'C': '25',
              'D': '30',
              'correctAns': 'C'
            },
            {
              'question': 'If x = 3, what is 2x + 4?',
              'A': '8',
              'B': '9',
              'C': '10',
              'D': '11',
              'correctAns': 'C'
            },
            {
              'question': 'What is 15 ÷ 3?',
              'A': '3',
              'B': '4',
              'C': '5',
              'D': '6',
              'correctAns': 'C'
            }
          ]
        }
      ],
      'English': [
        {
          'title': 'Vocabulary I',
          'timer': 60,
          'lessonNo': '1',
          'paperId': 'eng_paper_1',
          'attemptedUsers': [],
          'questions': [
            {
              'question': 'Choose synonym of "happy".',
              'A': 'Sad',
              'B': 'Angry',
              'C': 'Joyful',
              'D': 'Tired',
              'correctAns': 'C'
            },
            {
              'question': 'Choose synonym of "big".',
              'A': 'Small',
              'B': 'Tiny',
              'C': 'Large',
              'D': 'Short',
              'correctAns': 'C'
            },
            {
              'question': 'Choose synonym of "fast".',
              'A': 'Quick',
              'B': 'Slow',
              'C': 'Late',
              'D': 'Weak',
              'correctAns': 'A'
            },
            {
              'question': 'Choose antonym of "hot".',
              'A': 'Warm',
              'B': 'Cold',
              'C': 'Boiling',
              'D': 'Dry',
              'correctAns': 'B'
            },
            {
              'question': 'Choose synonym of "easy".',
              'A': 'Hard',
              'B': 'Difficult',
              'C': 'Simple',
              'D': 'Complex',
              'correctAns': 'C'
            },
            {
              'question': 'Choose antonym of "early".',
              'A': 'Soon',
              'B': 'Late',
              'C': 'Quick',
              'D': 'Fast',
              'correctAns': 'B'
            },
            {
              'question': 'Choose synonym of "angry".',
              'A': 'Calm',
              'B': 'Happy',
              'C': 'Furious',
              'D': 'Kind',
              'correctAns': 'C'
            },
            {
              'question': 'Choose synonym of "clean".',
              'A': 'Dirty',
              'B': 'Neat',
              'C': 'Messy',
              'D': 'Rough',
              'correctAns': 'B'
            },
            {
              'question': 'Choose antonym of "strong".',
              'A': 'Powerful',
              'B': 'Brave',
              'C': 'Weak',
              'D': 'Healthy',
              'correctAns': 'C'
            },
            {
              'question': 'Choose synonym of "smart".',
              'A': 'Lazy',
              'B': 'Clever',
              'C': 'Slow',
              'D': 'Dull',
              'correctAns': 'B'
            }
          ]
        }
      ],
      'Science': [
        {
          'title': 'Basic Biology',
          'timer': 60,
          'lessonNo': '1',
          'paperId': 'sci_paper_1',
          'attemptedUsers': [],
          'questions': [
            {
              'question': 'What do plants need for photosynthesis?',
              'A': 'Sunlight',
              'B': 'Heat only',
              'C': 'Noise',
              'D': 'None',
              'correctAns': 'A'
            },
            {
              'question': 'What part of the plant absorbs water?',
              'A': 'Leaves',
              'B': 'Roots',
              'C': 'Flowers',
              'D': 'Seeds',
              'correctAns': 'B'
            },
            {
              'question':
                  'Humans need air to breathe. Which gas is most important?',
              'A': 'Oxygen',
              'B': 'Carbon dioxide',
              'C': 'Nitrogen',
              'D': 'Hydrogen',
              'correctAns': 'A'
            },
            {
              'question': 'Which organ pumps blood through the body?',
              'A': 'Lungs',
              'B': 'Brain',
              'C': 'Heart',
              'D': 'Stomach',
              'correctAns': 'C'
            },
            {
              'question': 'Which of these is a solid at room temperature?',
              'A': 'Ice',
              'B': 'Steam',
              'C': 'Water vapour',
              'D': 'Oxygen',
              'correctAns': 'A'
            },
            {
              'question': 'Which of these animals is a mammal?',
              'A': 'Frog',
              'B': 'Eagle',
              'C': 'Whale',
              'D': 'Lizard',
              'correctAns': 'C'
            },
            {
              'question': 'Which sense organ is used for hearing?',
              'A': 'Eyes',
              'B': 'Nose',
              'C': 'Ears',
              'D': 'Tongue',
              'correctAns': 'C'
            },
            {
              'question': 'What is the main source of energy for Earth?',
              'A': 'Moon',
              'B': 'Stars',
              'C': 'Sun',
              'D': 'Clouds',
              'correctAns': 'C'
            },
            {
              'question': 'Which of these is a gas?',
              'A': 'Rock',
              'B': 'Water',
              'C': 'Air',
              'D': 'Sand',
              'correctAns': 'C'
            },
            {
              'question':
                  'Which part of the plant is usually green and makes food?',
              'A': 'Roots',
              'B': 'Leaves',
              'C': 'Stem',
              'D': 'Flower',
              'correctAns': 'B'
            }
          ]
        }
      ],
      'Chemistry': [
        {
          'title': 'Basic Chemistry',
          'timer': 60,
          'lessonNo': '1',
          'paperId': 'chem_paper_1',
          'attemptedUsers': [],
          'questions': [
            {
              'question': 'What is H₂O commonly known as?',
              'A': 'Salt',
              'B': 'Water',
              'C': 'Oxygen',
              'D': 'Hydrogen',
              'correctAns': 'B'
            },
            {
              'question': 'Which state of matter has a fixed shape and volume?',
              'A': 'Solid',
              'B': 'Liquid',
              'C': 'Gas',
              'D': 'Plasma',
              'correctAns': 'A'
            },
            {
              'question': 'Which gas do plants take in during photosynthesis?',
              'A': 'Oxygen',
              'B': 'Carbon dioxide',
              'C': 'Nitrogen',
              'D': 'Helium',
              'correctAns': 'B'
            },
            {
              'question': 'Which of these is a metal?',
              'A': 'Wood',
              'B': 'Plastic',
              'C': 'Iron',
              'D': 'Glass',
              'correctAns': 'C'
            },
            {
              'question': 'What do we call a substance that tastes sour?',
              'A': 'Base',
              'B': 'Acid',
              'C': 'Salt',
              'D': 'Metal',
              'correctAns': 'B'
            },
            {
              'question':
                  'Salt used in food is mainly made of which two elements?',
              'A': 'Sodium and chlorine',
              'B': 'Carbon and oxygen',
              'C': 'Hydrogen and nitrogen',
              'D': 'Iron and copper',
              'correctAns': 'A'
            },
            {
              'question': 'Which of these changes is a chemical change?',
              'A': 'Melting ice',
              'B': 'Boiling water',
              'C': 'Burning paper',
              'D': 'Breaking glass',
              'correctAns': 'C'
            },
            {
              'question': 'Which particle in an atom has a negative charge?',
              'A': 'Proton',
              'B': 'Neutron',
              'C': 'Electron',
              'D': 'Nucleus',
              'correctAns': 'C'
            },
            {
              'question': 'What is the smallest unit of an element called?',
              'A': 'Molecule',
              'B': 'Atom',
              'C': 'Cell',
              'D': 'Proton',
              'correctAns': 'B'
            },
            {
              'question': 'Which of these is an example of a liquid?',
              'A': 'Ice',
              'B': 'Steam',
              'C': 'Oil',
              'D': 'Stone',
              'correctAns': 'C'
            }
          ]
        }
      ]
    };

    for (final entry in data.entries) {
      final subject = entry.key;
      final papers = entry.value;
      final subjectDoc = firebaseFirestore.collection('subjects').doc(subject);
      // DO NOT create a document at subjects/{subject} level — only create papers in subcollection
      final papersCol = subjectDoc.collection('papers');

      for (final paper in papers) {
        final paperId =
            paper['paperId'] as String? ?? firestoreIdFromTitle(paper['title']);
        await papersCol.doc(paperId).set(paper);
      }
    }
  }

  /// Create one sample user document.
  static Future<void> seedUsers() async {
    final userDoc = firebaseFirestore.collection('users').doc('sampleUser1');
    await userDoc.set({
      'firstName': 'Sample',
      'lastName': 'User',
      'email': 'sample.user@example.com',
      'phone': '+10000000000',
      'profile': '',
      'uid': 'sampleUser1',
      'fullName': 'Sample User',
      'joinedDate': 'December, 2025',
      'categories': ['Mathematics', 'English'],
      'isSocialUser': false
    });
  }

  /// Add a sample quiz history document for the sample user.
  static Future<void> seedHistory() async {
    final historyCol = firebaseFirestore.collection('history');
    await historyCol.add({
      'type': 'Mathematics',
      'time': '12:00 PM',
      'day': 'Monday',
      'totalQuestions': '2',
      'Correct Answers': '2',
      'uid': 'sampleUser1',
      'level': '1',
      'img': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Seed everything (titles, subjects/papers, users, history).
  static Future<void> seedAll() async {
    await seedTitles();
    await seedSubjectsAndPapers();
    await seedUsers();
    await seedHistory();
  }

  static String firestoreIdFromTitle(Object? title) {
    if (title == null) return DateTime.now().millisecondsSinceEpoch.toString();
    return title
        .toString()
        .toLowerCase()
        .replaceAll(RegExp(r"[^a-z0-9]+"), '_');
  }
}
