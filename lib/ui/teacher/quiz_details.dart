import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:insurancehero/constants/gaps.dart';
import 'package:insurancehero/models/paper_model.dart';
import 'package:insurancehero/utils/firebase_instances.dart';
import '../../widgets/teacher_widgets.dart';

class QuizDetailsView extends StatefulWidget {
  final PaperModel quiz;
  final String quizId;

  const QuizDetailsView({
    required this.quiz,
    required this.quizId,
    super.key,
  });

  @override
  State<QuizDetailsView> createState() => _QuizDetailsViewState();
}

class _QuizDetailsViewState extends State<QuizDetailsView> {
  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'Quiz Details',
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              verticalGap(20),
              // Quiz Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xfff6f6f6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xffe9e9e9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.quiz.title ?? 'Untitled Quiz',
                      style: GoogleFonts.roboto(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xff000000),
                      ),
                    ),
                    verticalGap(10),
                    Row(
                      children: [
                        Icon(Icons.timer,
                            size: 18, color: const Color(0xffb4b4b4)),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.quiz.time} minutes',
                          style: TextStyle(
                            fontSize: 14,
                            color: const Color(0xffb4b4b4),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Icon(Icons.help_outline,
                            size: 18, color: const Color(0xffb4b4b4)),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.quiz.questions?.length ?? 0} questions',
                          style: TextStyle(
                            fontSize: 14,
                            color: const Color(0xffb4b4b4),
                          ),
                        ),
                      ],
                    ),
                    verticalGap(10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xff77c801),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${widget.quiz.subject ?? 'General'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              verticalGap(30),

              // Statistics Section
              Text(
                'Quiz Statistics',
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff000000),
                ),
              ),
              verticalGap(15),
              _buildStatCard(
                icon: Icons.people_outline,
                label: 'Total Attempts',
                value: '${widget.quiz.attemptedUsers?.length ?? 0}',
                color: const Color(0xff77c801),
              ),
              verticalGap(15),
              _buildStatCard(
                icon: Icons.assignment_outlined,
                label: 'Total Questions',
                value: '${widget.quiz.questions?.length ?? 0}',
                color: const Color(0xff89e100),
              ),
              verticalGap(30),

              // Students Who Took the Quiz
              Text(
                'Students Report',
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff000000),
                ),
              ),
              verticalGap(15),
              _buildStudentsListSection(),
              verticalGap(30),

              // Action Buttons
              fullWidthButton(
                context: context,
                title: 'EDIT QUIZ',
                buttonColor: const Color(0xff77c801),
                shadowColor: const Color(0xff6bb500),
                onTap: () {
                  // TODO: Implement edit quiz functionality
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Edit functionality coming soon')),
                  );
                },
              ),
              verticalGap(12),
              fullWidthButton(
                context: context,
                title: 'DELETE QUIZ',
                buttonColor: Colors.red,
                shadowColor: Colors.redAccent,
                onTap: () {
                  _showDeleteConfirmation();
                },
              ),
              verticalGap(30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xfff6f6f6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffe9e9e9)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: const Color(0xffb4b4b4),
                  ),
                ),
                verticalGap(5),
                Text(
                  value,
                  style: GoogleFonts.roboto(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff000000),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentsListSection() {
    List<dynamic> attemptedUsers = widget.quiz.attemptedUsers ?? [];

    if (attemptedUsers.isEmpty) {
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
              Icon(Icons.people_outline,
                  size: 50, color: const Color(0xffb4b4b4)),
              verticalGap(10),
              Text(
                'No students have taken this quiz yet',
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xffb4b4b4),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: firebaseFirestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: attemptedUsers)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Text('Failed to load student data');
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var studentDoc = snapshot.data!.docs[index];
            var studentData = studentDoc.data() as Map<String, dynamic>;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xfff6f6f6),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xffe9e9e9)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xff77c801),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        (studentData['firstName']?[0] ?? 'S').toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          studentData['fullName'] ?? 'Unknown Student',
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xff000000),
                          ),
                        ),
                        verticalGap(3),
                        Text(
                          studentData['email'] ?? 'No email',
                          style: TextStyle(
                            fontSize: 12,
                            color: const Color(0xffb4b4b4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.check_circle,
                      color: const Color(0xff77c801), size: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Quiz'),
        content: const Text(
            'Are you sure you want to delete this quiz? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteQuiz();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteQuiz() async {
    try {
      // Delete from Firestore
      await firebaseFirestore
          .collection('subjects')
          .doc(widget.quiz.subject)
          .collection('papers')
          .doc(widget.quizId)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quiz deleted successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting quiz: $e')),
        );
      }
    }
  }
}
