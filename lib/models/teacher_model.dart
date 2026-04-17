import 'package:hive/hive.dart';

part 'teacher_model.g.dart';

@HiveType(typeId: 2)
class TeacherModel {
  @HiveField(0)
  String? firstName;
  @HiveField(1)
  String? lastName;
  @HiveField(2)
  String? email;
  @HiveField(3)
  String? phone;
  @HiveField(4)
  String? uid;
  @HiveField(5)
  String? fullName;
  @HiveField(6)
  String? joinedDate;
  @HiveField(7)
  List<dynamic>? createdQuizzes; // List of quiz IDs
  @HiveField(8)
  String? subject; // Subject they teach
  @HiveField(9)
  bool? isSocialUser;

  TeacherModel({
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.uid,
    this.fullName,
    this.joinedDate,
    this.createdQuizzes,
    this.subject,
    this.isSocialUser,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'uid': uid,
      'fullName': fullName,
      'joinedDate': joinedDate,
      'createdQuizzes': createdQuizzes ?? [],
      'subject': subject,
      'isSocialUser': isSocialUser ?? false,
    };
  }

  factory TeacherModel.fromMap(Map<String, dynamic> map) {
    return TeacherModel(
      firstName: map['firstName'] != null ? map['firstName'] as String : "",
      lastName: map['lastName'] != null ? map['lastName'] as String : "",
      email: map['email'] != null ? map['email'] as String : "",
      phone: map['phone'] != null ? map['phone'] as String : "",
      uid: map['uid'] != null ? map['uid'] as String : "",
      fullName: map['fullName'] != null ? map['fullName'] as String : "",
      joinedDate: map['joinedDate'] != null ? map['joinedDate'] as String : "",
      createdQuizzes:
          map['createdQuizzes'] != null ? map['createdQuizzes'] as List<dynamic> : [],
      subject: map['subject'] != null ? map['subject'] as String : "",
      isSocialUser: map['isSocialUser'] != null ? map['isSocialUser'] as bool : false,
    );
  }
}
