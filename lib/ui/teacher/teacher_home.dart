import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:insurancehero/constants/gaps.dart';
import 'package:insurancehero/ui/teacher/create_quiz.dart';
import 'package:insurancehero/ui/teacher/quiz_details.dart';
import 'package:insurancehero/widgets/teacher_widgets.dart';
import '../../models/paper_model.dart';
import '../../utils/firebase_instances.dart';

class TeacherHomeView extends StatefulWidget {
  const TeacherHomeView({super.key});

  @override
  State<TeacherHomeView> createState() => _TeacherHomeViewState();
}

class _TeacherHomeViewState extends State<TeacherHomeView> {
  late String teacherId = '';
  late Box teacherBox;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeTeacher();
  }

  Future<void> _initializeTeacher() async {
    try {
      teacherBox = await Hive.openBox('teachers');
      var teacher = teacherBox.get("teacher");

      print('🔵 TeacherHome: Teacher data from Hive: $teacher');

      if (teacher == null) {
        print('🔴 TeacherHome: No teacher data found in Hive');
        if (mounted) {
          setState(() {
            errorMessage =
                'Teacher data not found. Please logout and login again.';
          });
        }
        return;
      }

      if (teacher is Map) {
        var uid = teacher['uid'];
        print('🔵 TeacherHome: Extracted UID: $uid, Type: ${uid.runtimeType}');

        if (uid == null || uid.toString().trim().isEmpty) {
          print('🔴 TeacherHome: uid is null or empty in teacher data');
          if (mounted) {
            setState(() {
              errorMessage =
                  'Invalid teacher ID. Please logout and login again.';
            });
          }
          return;
        }

        String uidString = uid.toString().trim();
        print('✅ TeacherHome: Setting teacherId to: $uidString');

        if (mounted) {
          setState(() {
            teacherId = uidString;
            errorMessage = null;
          });
        }
      } else {
        print(
            '🔴 TeacherHome: teacher data is not a Map, type: ${teacher.runtimeType}, value: $teacher');
        if (mounted) {
          setState(() {
            errorMessage = 'Invalid teacher data format';
          });
        }
      }
    } catch (e) {
      print('🔴 TeacherHome Exception during initialization: $e');
      print('Stack trace: ${StackTrace.current}');
      if (mounted) {
        setState(() {
          errorMessage = 'Error loading teacher data: ${e.toString()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'Teacher Dashboard',
          style: GoogleFonts.roboto(
            fontSize: 18,
            color: const Color(0xff000000),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () {
              _logout();
            },
          ),
        ],
      ),
      body: errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Error',
                      style: GoogleFonts.roboto(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        _logout();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: Text(
                        'Logout and Try Again',
                        style: GoogleFonts.roboto(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : teacherId.isEmpty
              ? Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: Gaps.horizontalPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        verticalGap(20),
                        Text(
                          'Your Quizzes',
                          style: GoogleFonts.roboto(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xff000000),
                          ),
                        ),
                        verticalGap(15),
                        fullWidthButton(
                          context: context,
                          title: '+ CREATE NEW QUIZ',
                          buttonColor: const Color(0xff89e100),
                          shadowColor: const Color(0xff7ccc00),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CreateQuizView(),
                              ),
                            );
                          },
                        ),
                        verticalGap(25),
                        _buildQuizzesList(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildQuizzesList() {
    return StreamBuilder<QuerySnapshot>(
      stream: firebaseFirestore
          .collectionGroup('papers')
          .where('creatorId', isEqualTo: teacherId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xfff6f6f6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xffe9e9e9)),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.assignment_outlined,
                      size: 50, color: const Color(0xffb4b4b4)),
                  verticalGap(10),
                  Text(
                    'No quizzes created yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: const Color(0xffb4b4b4),
                    ),
                  ),
                  verticalGap(10),
                  Text(
                    'Create your first quiz to get started!',
                    style: TextStyle(
                      fontSize: 13,
                      color: const Color(0xffb4b4b4),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var doc = snapshot.data!.docs[index];
            var quiz = PaperModel.fromMap(doc.data() as Map<String, dynamic>);

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuizDetailsView(
                      quiz: quiz,
                      quizId: doc.id,
                    ),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xfff6f6f6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xffe9e9e9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            quiz.title ?? 'Untitled Quiz',
                            style: GoogleFonts.roboto(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xff000000),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xff77c801),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${quiz.attemptedUsers?.length ?? 0} attempts',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    verticalGap(8),
                    Row(
                      children: [
                        Icon(Icons.help_outline,
                            size: 16, color: const Color(0xffb4b4b4)),
                        const SizedBox(width: 8),
                        Text(
                          '${quiz.questions?.length ?? 0} questions',
                          style: TextStyle(
                            fontSize: 13,
                            color: const Color(0xffb4b4b4),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Icon(Icons.schedule,
                            size: 16, color: const Color(0xffb4b4b4)),
                        const SizedBox(width: 8),
                        Text(
                          '${quiz.time ?? 0} min',
                          style: TextStyle(
                            fontSize: 13,
                            color: const Color(0xffb4b4b4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              teacherBox.delete('teacher');
              Navigator.of(context).pushReplacementNamed('/start-view/');
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
