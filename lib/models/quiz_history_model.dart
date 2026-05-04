import 'package:cloud_firestore/cloud_firestore.dart';

class QuizHistoryModel {
  String? type;
  String? day;
  String? time;
  String? totalQuestions;
  String? correctAns;
  String? uid;
  String? img;
  String? level;
  DateTime? createdAt;

  QuizHistoryModel({
    this.img,
    this.level,
    this.type,
    this.time,
    this.correctAns,
    this.day,
    this.totalQuestions,
    this.uid,
    this.createdAt,
  });

  factory QuizHistoryModel.fromMap(Map<String, dynamic> map) {
    DateTime? createdAt;
    final rawCreatedAt = map['createdAt'];
    if (rawCreatedAt is Timestamp) {
      createdAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      createdAt = rawCreatedAt;
    }

    return QuizHistoryModel(
      type: map['type'] as String,
      day: map['day'] as String,
      totalQuestions: map['totalQuestions'] as String,
      correctAns: map['Correct Answers'] as String,
      time: map['time'] as String,
      uid: map['uid'] as String,
      img: map['img'] as String,
      level: map['level'] ?? "",
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'type': type,
      'time': time,
      'day': day,
      'totalQuestions': totalQuestions,
      'Correct Answers': correctAns,
      'uid': uid,
      'level': level,
      'img': img,
      'createdAt': createdAt,
    };
  }
}