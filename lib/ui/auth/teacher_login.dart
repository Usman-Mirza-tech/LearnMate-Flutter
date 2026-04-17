import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:insurancehero/constants/gaps.dart';
import 'package:insurancehero/models/teacher_model.dart';
import 'package:insurancehero/services/firebase/auth_service.dart';
import 'package:insurancehero/ui/auth/teacher_signup.dart';
import 'package:insurancehero/ui/terms.dart';
import 'package:insurancehero/utils/email_validate.dart';
import 'package:insurancehero/utils/toast_message.dart';
import 'package:insurancehero/widgets/teacher_widgets.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent-tab-view.dart';

import '../../controller/user_controller.dart';
import '../../main.dart';
import '../../services/firebase/user_services.dart';
import '../../utils/firebase_instances.dart';
import '../teacher/teacher_home.dart';
import '../privacy_policy.dart';

class TeacherLoginView extends StatefulWidget {
  const TeacherLoginView({super.key});

  @override
  State<TeacherLoginView> createState() => _TeacherLoginViewState();
}

class _TeacherLoginViewState extends State<TeacherLoginView> {
  String userName = "";
  String password = "";

  addToHive() async {
    DocumentSnapshot snap = await firebaseFirestore
        .collection("teachers")
        .doc(auth.currentUser!.uid)
        .get();

    TeacherModel teacher = TeacherModel.fromMap(snap.data() as Map<String, dynamic>);
    Box teacherBox = await Hive.openBox('teachers');
    teacherBox
        .put("teacher", teacher)
        .then((value) {
      pushNewScreen(context, screen: TeacherHomeView());
    });
  }

  late Box box;
  Future<void> init() async {
    box = await Hive.openBox('teachers');
  }

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Teacher Login',
          style: TextStyle(
            fontFamily: 'Calibri',
            fontSize: 18,
            color: Color(0xff000000),
          ),
          softWrap: false,
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Image.asset(
            'assets/images/back-arrow.png',
            scale: 3,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: double.infinity,
        decoration: const BoxDecoration(color: Color(0xffffffff)),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: Gaps.horizontalPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(
                  () => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        verticalGap(Gaps.verticalPadding),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xfff6f6f6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                width: 2.0, color: const Color(0xffe9e9e9)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              customTextField(
                                  validator: (v) {
                                    if (v == null ||
                                        v.isEmpty ||
                                        v.length < 6 ||
                                        !Validate(userName)) {
                                      return 'Please enter Valid Email Address';
                                    }
                                  },
                                  keyBoardType: TextInputType.emailAddress,
                                  hintText: "Email",
                                  onChanged: (val) {
                                    setState(() {
                                      userName = val;
                                    });
                                  }),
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
                                title: "Log In as Teacher",
                                buttonColor: const Color(0xff89e100),
                                shadowColor: const Color(0xff7ccc00),
                                onTap: () {
                                  if (password != "" && userName != "") {
                                    loadingController.isLoading.value = true;
                                    performTeacherSignIn(
                                      boxs: box,
                                      password: password,
                                      email: userName,
                                      context: context,
                                    ).whenComplete(() =>
                                        loadingController.isLoading.value = false);
                                  } else {
                                    toastMessage(
                                        "Incorrect Username or Password");
                                  }
                                }),
                        verticalGap(15),
                      ]),
                ),
                verticalGap(20),
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Don't have an account? ",
                            style: TextStyle(
                                fontFamily: 'Calibri',
                                fontSize: width * 0.048,
                                color: Color(0xffb4b4b4))),
                        GestureDetector(
                            onTap: () {
                              Get.to(TeacherSignupView());
                            },
                            child: Text(
                              'Sign Up',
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
                          'By logging in to LearnMate, You agree to our',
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
                            child: Text(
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
                            child: Text(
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
