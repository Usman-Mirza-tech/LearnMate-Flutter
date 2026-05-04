import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:insurancehero/main.dart';
import 'package:insurancehero/models/paper_model.dart';

import '../../models/quiz_history_model.dart';
import '../../models/user_model.dart';
import '../../utils/firebase_instances.dart';

class QuizService {
    Future<List<QuizHistoryModel>> myQuizz() async {
    QuerySnapshot snap = await FirebaseFirestore.instance
        .collection("history")
        .where("uid", isEqualTo: userController.userModel.value.uid)
        .orderBy('createdAt', descending: true)
        .get();
    List<QuizHistoryModel> myList = snap.docs
        .map((e) => QuizHistoryModel.fromMap(e.data() as Map<String, dynamic>))
        .toList();
    return myList;

    // questions = _data;
  }

  Future<Map<String, dynamic>> getGlobalStats() async {
    final snapshot = await FirebaseFirestore.instance.collection('history').get();
    if (snapshot.docs.isEmpty) {
      return {'averageAccuracy': 0.0, 'totalHistory': 0};
    }

    double totalAccuracy = 0.0;
    int count = 0;

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final totalQuestions = int.tryParse('${data['totalQuestions']}') ?? 0;
      final correctAns = int.tryParse(
            '${data['Correct Answers'] ?? data['correctAns'] ?? 0}')
          ?? 0;
      if (totalQuestions > 0) {
        totalAccuracy += (correctAns / totalQuestions) * 100;
        count += 1;
      }
    }

    final average = count > 0 ? totalAccuracy / count : 0.0;
    return {'averageAccuracy': average, 'totalHistory': count};
  }

  String getCurrentUserUid() {
    return userController.userModel.value.uid ?? '';
  }

  Future<List<PaperModel>> getPaper (String docId) async{
    QuerySnapshot snap = await FirebaseFirestore.instance
        .collection("subjects")
        .doc(docId)
        .collection("papers")
        .get();

    List<PaperModel> myList = snap.docs
        .map((e) {
          final data = e.data() as Map<String, dynamic>;
          final paper = PaperModel.fromMap(data);
          paper.subject = docId;  // Store subject name (e.g., 'Mathematics')
          return paper;
        })
        .toList();

    return myList;
  }

    Future<List<dynamic>>  getMySubjects() async {
    DocumentSnapshot snapshot = await firebaseFirestore
        .collection("users")
        .doc(userController.userModel.value.uid)
        .get();
    UserModel currentUser =
        UserModel.fromMap(snapshot.data() as Map<String, dynamic>);
  List<dynamic>  mySubjects = currentUser.categories ?? [];
  return mySubjects;
    
  
  }
}



addQuizzInHistort(QuizHistoryModel quizHistoryModel) {
  final data = quizHistoryModel.toMap();
  data['createdAt'] = FieldValue.serverTimestamp();
  firebaseFirestore.collection("history").add(data);
}
