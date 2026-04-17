import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:insurancehero/constants/gaps.dart';
import 'package:insurancehero/widgets/teacher_widgets.dart';
import 'login.dart';
import 'signup.dart';
import 'teacher_login.dart';
import 'teacher_signup.dart';

class UserTypeSelector extends StatefulWidget {
  final bool isLogin;
  const UserTypeSelector({super.key, this.isLogin = false});

  @override
  State<UserTypeSelector> createState() => _UserTypeSelectorState();
}

class _UserTypeSelectorState extends State<UserTypeSelector> {
  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: Gaps.horizontalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                verticalGap(100),
                Center(
                  child: Text(
                    widget.isLogin ? 'Who are you?' : 'Join as',
                    style: GoogleFonts.roboto(
                      fontSize: width * 0.10,
                      color: const Color(0xff000000),
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                verticalGap(30),
                Text(
                  'Select your role to continue',
                  style: TextStyle(
                    fontFamily: 'Calibri',
                    fontSize: width * 0.045,
                    color: const Color(0xffb4b4b4),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            Column(
              children: [
                // Student Option
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => widget.isLogin
                            ? const LoginView()
                            : const SignupView(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xff77c801),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: const Color(0xfff0fce3),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.school,
                          color: Color(0xff77c801),
                          size: 40,
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Student',
                              style: GoogleFonts.roboto(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xff000000),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Take quizzes and learn',
                              style: TextStyle(
                                fontSize: 13,
                                color: const Color(0xffb4b4b4),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.arrow_forward,
                          color: Color(0xff77c801),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Teacher Option
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => widget.isLogin
                            ? const TeacherLoginView()
                            : const TeacherSignupView(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xff89e100),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: const Color(0xfff7ffe3),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person,
                          color: Color(0xff89e100),
                          size: 40,
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Teacher',
                              style: GoogleFonts.roboto(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xff000000),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Create quizzes and manage students',
                              style: TextStyle(
                                fontSize: 13,
                                color: const Color(0xffb4b4b4),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.arrow_forward,
                          color: Color(0xff89e100),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            verticalGap(50)
          ],
        ),
      ),
    );
  }
}
