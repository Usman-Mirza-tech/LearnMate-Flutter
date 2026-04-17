import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:insurancehero/constants/gaps.dart';
import 'package:insurancehero/main.dart';
import 'package:insurancehero/ui/auth/teacher_login.dart';
import 'package:insurancehero/ui/privacy_policy.dart';
import 'package:insurancehero/widgets/teacher_widgets.dart';
import '../../services/firebase/auth_service.dart';
import '../../utils/email_validate.dart';
import '../../utils/toast_message.dart';
import '../terms.dart';

class TeacherSignupView extends StatefulWidget {
  const TeacherSignupView({super.key});

  @override
  State<TeacherSignupView> createState() => _TeacherSignupViewState();
}

class _TeacherSignupViewState extends State<TeacherSignupView> {
  String firstName = "";
  String lastName = "";
  String email = "";
  String phone = "";
  String subject = "";
  final _formKey = GlobalKey<FormState>();
  String password = "";

  late Box boxs;

  int index = 0;
  void changeIndex() {
    if (index == 0) {
      index = 1;
    } else {
      index = 0;
    }
    setState(() {});
  }

  Future<void> init() async {
    boxs = await Hive.openBox('teachers');
  }

  @override
  void initState() {
    super.initState();
    init();
  }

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
            'Teacher Registration',
            style: TextStyle(
              fontFamily: 'Calibri',
              fontSize: 18,
              color: Color(0xff000000),
            ),
            softWrap: false,
          ),
          centerTitle: true,
          elevation: 0,
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Image.asset(
              'assets/images/back-arrow.png',
              scale: 3,
            ),
          ),
        ),
        body: Container(
            width: double.infinity,
            decoration: const BoxDecoration(color: Color(0xffffffff)),
            child: SingleChildScrollView(
                child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Gaps.horizontalPadding),
              child: Obx(
                () => Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 20, bottom: 20),
                              child: Container(
                                height: 97,
                                width: 97,
                                decoration: BoxDecoration(
                                  color: const Color(0xfff6f6f6),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      width: 2.0,
                                      color: const Color(0xffe9e9e9)),
                                ),
                                child: Image.asset(
                                  'assets/images/user.png',
                                  scale: 3.5,
                                ),
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xfff6f6f6),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    width: 2.0, color: const Color(0xffe9e9e9)),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  customTextField(
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return 'Please enter your first name';
                                        }
                                        return null;
                                      },
                                      hintText: "First Name",
                                      onChanged: (val) {
                                        setState(() {
                                          firstName = val;
                                        });
                                      }),
                                  Container(
                                    height: 1,
                                    color: Colors.grey[300],
                                  ),
                                  customTextField(
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return 'Please enter your last name';
                                        }
                                        return null;
                                      },
                                      hintText: "Last Name",
                                      onChanged: (val) {
                                        setState(() {
                                          lastName = val;
                                        });
                                      }),
                                  Container(
                                    height: 1,
                                    color: Colors.grey[300],
                                  ),
                                  customTextField(
                                      validator: (v) {
                                        if (v == null ||
                                            v.isEmpty ||
                                            !Validate(email)) {
                                          return 'Please enter Valid Email address';
                                        }
                                        return null;
                                      },
                                      keyBoardType: TextInputType.emailAddress,
                                      hintText: "Email Address",
                                      onChanged: (val) {
                                        setState(() {
                                          email = val.trim();
                                        });
                                        Validate(email);
                                      }),
                                  Container(
                                    height: 1,
                                    color: Colors.grey[300],
                                  ),
                                  customTextField(
                                      validator: (v) {
                                        if (v == null ||
                                            v.isEmpty ||
                                            v.length < 1) {
                                          return 'Please enter phone number';
                                        }
                                        return null;
                                      },
                                      keyBoardType: TextInputType.phone,
                                      hintText: "Phone Number",
                                      onChanged: (val) {
                                        setState(() {
                                          phone = val;
                                        });
                                      }),
                                  Container(
                                    height: 1,
                                    color: Colors.grey[300],
                                  ),
                                  // Subject Dropdown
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
                                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                    child: PasswordField(
                                      hintText: "Password",
                                      onChanged: (v) {
                                        setState(() {
                                          password = v;
                                        });
                                      },
                                    ),
                                  )
                                ],
                              ),
                            ),
                            verticalGap(25),
                            loadingController.isLoading.value
                                ? loadingWidget()
                                : fullWidthButton(
                                    context: context,
                                    title: "Sign Up as Teacher",
                                    buttonColor: const Color(0xff89e100),
                                    shadowColor: const Color(0xff7ccc00),
                                    onTap: () {
                                      Validate(email);
                                      if (_formKey.currentState!.validate() &&
                                          Validate(email) &&
                                          subject.isNotEmpty) {
                                        loadingController.isLoading.value = true;
                                        setState(() {});
                                        performTeacherSignUp(
                                                box: boxs,
                                                context: context,
                                                email: email,
                                                password: password,
                                                firstName: firstName,
                                                lastName: lastName,
                                                phone: phone,
                                                subject: subject)
                                            .whenComplete(() =>
                                                loadingController.isLoading.value = false);
                                      } else if (subject.isEmpty) {
                                        toastMessage('Please select a subject');
                                      }
                                    }),
                            SizedBox(
                              height: 15,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                 Text("Already have an account? ",
                                    style: TextStyle(
                                        fontFamily: 'Calibri',
                                        fontSize: width * 0.048,
                                        color: Color(0xffb4b4b4))),
                                GestureDetector(
                                    onTap: () {
                                      Get.to(TeacherLoginView());
                                    },
                                    child:  Text(
                                      'Log In',
                                      style: TextStyle(
                                        decoration: TextDecoration.underline,
                                        color: Color(0xff000000),
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Calibri',
                                        fontSize: width * 0.048,
                                      ),
                                    )),
                              ],
                            ),
                            verticalGap(10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                 Text(
                                  'By signing in to LearnMate, You agree to our',
                                  style: TextStyle(
                                    fontFamily: 'Calibri',
                                    fontSize: width * 0.035,
                                    color: Color(0xffb4b4b4),
                                    height: 1.411764705882353,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                    onTap: () {
                                      Get.to(TermsConditionsView());
                                    },
                                    child:  Text(
                                      'Terms & Conditions',
                                      style: TextStyle(
                                        decoration: TextDecoration.underline,
                                        color: const Color(0xff000000),
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Calibri',
                                        fontSize: width * 0.035,
                                      ),
                                    )),
                                 Text(' and ',
                                    style: TextStyle(
                                      fontFamily: 'Calibri',
                                      fontSize: width * 0.035,
                                      color: Color(0xffb4b4b4),
                                      height: 1.411764705882353,
                                    )),
                                GestureDetector(
                                    onTap: () {
                                      Get.to(PrivacyPolicyView());
                                    },
                                    child:  Text(
                                      'Privacy Policy',
                                      style: TextStyle(
                                        decoration: TextDecoration.underline,
                                        color: const Color(0xff000000),
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Calibri',
                                        fontSize: width * 0.035,
                                      ),
                                    )),
                              ],
                            ),
                            verticalGap(30)
                          ],
                        ),
                      ),
                    ]),
              ),
            ))));
  }
}