import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:insurancehero/constants/gaps.dart';
import 'package:insurancehero/utils/firebase_instances.dart';
import 'package:insurancehero/utils/toast_message.dart';
import 'package:insurancehero/widgets/teacher_widgets.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../main.dart';

class CreateQuizView extends StatefulWidget {
  const CreateQuizView({super.key});

  @override
  State<CreateQuizView> createState() => _CreateQuizViewState();
}

class _CreateQuizViewState extends State<CreateQuizView> {
  final _formKey = GlobalKey<FormState>();
  String quizTitle = '';
  String subject = '';
  int quizDuration = 30;
  String quizDescription = '';
  bool isLoading = false;

  final List<String> subjects = [
    'Mathematics',
    'English',
    'Science',
    'History',
    'Geography',
    'Physics',
    'Chemistry',
    'Biology',
    'Computer Science',
    'Other'
  ];

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'Create New Quiz',
          style: GoogleFonts.roboto(
            fontSize: 18,
            color: const Color(0xff000000),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Gaps.horizontalPadding),
          child: Column(
            children: [
              verticalGap(20),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quiz Details',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xff000000),
                      ),
                    ),
                    verticalGap(15),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xfff6f6f6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xffe9e9e9)),
                      ),
                      child: Column(
                        children: [
                          customTextField(
                            hintText: 'Quiz Title',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter quiz title';
                              }
                              return null;
                            },
                            onChanged: (value) {
                              setState(() => quizTitle = value);
                            },
                          ),
                          Container(
                            height: 1,
                            color: Colors.grey[300],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 10),
                            child: DropdownButton<String>(
                              isExpanded: true,
                              hint: const Text('Select Subject'),
                              value: subject.isEmpty ? null : subject,
                              items: subjects.map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                setState(() {
                                  subject = newValue ?? "";
                                });
                              },
                            ),
                          ),
                          Container(
                            height: 1,
                            color: Colors.grey[300],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Duration (minutes): $quizDuration',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Slider(
                                  value: quizDuration.toDouble(),
                                  min: 5,
                                  max: 180,
                                  divisions: 35,
                                  label: '$quizDuration min',
                                  onChanged: (value) {
                                    setState(() {
                                      quizDuration = value.toInt();
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 1,
                            color: Colors.grey[300],
                          ),
                          customTextField(
                            hintText: 'Quiz Description (Optional)',
                            maxLines: 4,
                            onChanged: (value) {
                              setState(() => quizDescription = value);
                            },
                          ),
                        ],
                      ),
                    ),
                    verticalGap(30),
                    Text(
                      'Note: After creating this quiz, you\'ll be able to add questions and manage student submissions.',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xffb4b4b4),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    verticalGap(30),
                    isLoading
                        ? loadingWidget()
                        : fullWidthButton(
                            context: context,
                            title: 'Create Quiz',
                            buttonColor: const Color(0xff77c801),
                            shadowColor: const Color(0xff6bb500),
                            onTap: () {
                              if (_formKey.currentState!.validate() &&
                                  subject.isNotEmpty) {
                                _createQuiz();
                              } else if (subject.isEmpty) {
                                toastMessage('Please select a subject');
                              }
                            },
                          ),
                    verticalGap(30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createQuiz() async {
    setState(() => isLoading = true);

    try {
      final teacherBox = await Hive.openBox('teachers');
      var teacher = teacherBox.get('teacher') ?? {};
      String teacherId = teacher['uid'] ?? '';

      if (teacherId.isEmpty) {
        toastMessage('Teacher information not found');
        return;
      }

      // Create subject collection path
      DocumentReference quizDoc = await firebaseFirestore
          .collection('subjects')
          .doc(subject)
          .collection('papers')
          .add({
        'title': quizTitle,
        'subject': subject,
        'timer': quizDuration,
        'description': quizDescription,
        'creatorId': teacherId,
        'createdAt': FieldValue.serverTimestamp(),
        'questions': [],
        'attemptedUsers': [],
        'paperId': '', // Will be set to doc ID
      });

      // Update paperId field
      await quizDoc.update({'paperId': quizDoc.id});

      // Add quiz to teacher's createdQuizzes
      await firebaseFirestore
          .collection('teachers')
          .doc(teacherId)
          .update({
        'createdQuizzes': FieldValue.arrayUnion([quizDoc.id])
      });

      setState(() => isLoading = false);
      toastMessage('Quiz created successfully!');
      Navigator.pop(context);
    } catch (e) {
      setState(() => isLoading = false);
      toastMessage('Error creating quiz: $e');
      print('Error: $e');
    }
  }
}
