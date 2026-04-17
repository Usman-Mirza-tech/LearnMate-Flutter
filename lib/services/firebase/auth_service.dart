import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:insurancehero/controller/user_controller.dart';
import 'package:insurancehero/main.dart';
import 'package:insurancehero/models/user_model.dart';
// Storage removed: import kept out to avoid compile errors
import 'package:insurancehero/services/firebase/user_services.dart';
import 'package:insurancehero/ui/auth/start.dart';
import 'package:insurancehero/utils/toast_message.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent-tab-view.dart';

import '../../ui/bottom_nav.dart';
import '../../utils/firebase_instances.dart';

UserController userController = Get.put(UserController());

String errorMessage = "";
Future<void> performSignUp({
  required String email,
  required String password,
  required BuildContext context,
  required String firstName,
  required String lastName,
  required String phone,
  required Box box,
  File? img,
}) async {
  print('🔴🔴🔴🔴🔴🔴🔴Sign Up called');
  try {
    print('🔴🔴🔴🔴🔴🔴🔴photo url uploaded');
    await auth.createUserWithEmailAndPassword(email: email, password: password);
    print('🔴🔴🔴🔴🔴🔴🔴User created');
    String photoUrl = '';
    if (img != null) {
      // Firebase Storage removed: skip upload and leave profile URL empty
      photoUrl = '';
    }
    await addUserData(
      email: email,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      profileUrl: photoUrl,
    );
    print('🔴🔴🔴🔴🔴🔴🔴🔴Added user data');
    await toHive(box, context);
    print('🔴🔴🔴🔴🔴🔴🔴🔴to Hive Called');
  } on FirebaseAuthException catch (e) {
    loadingController.isLoading.value = false;
    print('🔴🔴🔴🔴🔴🔴🔴🔴 error message ${e.message}');
    toastMessage(e.message ?? '');
    print('Failed with error code: ${e.code}');
    print(e.message);
  }
}

Future<void> performSigIn(
    {required String email,
    required String password,
    required BuildContext context,
    required Box boxs}) async {
  try {
    await auth.signInWithEmailAndPassword(email: email, password: password);
    await toHive(boxs, context);
  } on FirebaseAuthException catch (e) {
    loadingController.isLoading.value = false;
    print('🔴🔴🔴🔴🔴🔴🔴🔴 error message ${e.message}');
    toastMessage(e.message ?? '');
    print('Failed with error code: ${e.code}');
    print(e.message);
  }
}

Future resetPassword({required String email}) async {
  await auth.sendPasswordResetEmail(email: email).then(
      (value) => Fluttertoast.showToast(msg: "").then((value) => Get.back()));
}

toHive(Box box, BuildContext context) async {
  DocumentSnapshot snap = await firebaseFirestore
      .collection("users")
      .doc(auth.currentUser?.uid ?? "")
      .get();
  UserModel userModel = UserModel.fromMap(snap.data() as Map<String, dynamic>);
  box
      .put("users", userModel)
      .then((value) => userController.userModel.value = box.get("users"))
      .then((value) {
    pushNewScreen(context, screen: HomeView(), withNavBar: false);
  });
}

// Teacher Authentication Functions
Future<void> performTeacherSignUp({
  required String email,
  required String password,
  required BuildContext context,
  required String firstName,
  required String lastName,
  required String phone,
  required String subject,
  required Box box,
}) async {
  try {
    await auth.createUserWithEmailAndPassword(email: email, password: password);

    await addTeacherData(
      email: email,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      subject: subject,
    );

    await toHiveTeacher(box, context);
  } on FirebaseAuthException catch (e) {
    loadingController.isLoading.value = false;
    print('🔴 Teacher signup error: ${e.message}');
    toastMessage(e.message ?? 'Teacher registration failed');
    print('Failed with error code: ${e.code}');
  }
}

Future<void> performTeacherSignIn({
  required String email,
  required String password,
  required BuildContext context,
  required Box boxs,
}) async {
  try {
    await auth.signInWithEmailAndPassword(email: email, password: password);
    await toHiveTeacher(boxs, context);
  } on FirebaseAuthException catch (e) {
    loadingController.isLoading.value = false;
    print('🔴 Teacher signin error: ${e.message}');
    toastMessage(e.message ?? 'Teacher login failed');
    print('Failed with error code: ${e.code}');
  }
}

Future<void> addTeacherData({
  required String email,
  required String firstName,
  required String lastName,
  required String phone,
  required String subject,
}) async {
  String uid = auth.currentUser!.uid;
  String fullName = "$firstName $lastName";
  DateTime now = DateTime.now();
  String joinedDate = "${now.day}/${now.month}/${now.year}";

  await firebaseFirestore.collection("teachers").doc(uid).set({
    'uid': uid,
    'email': email,
    'firstName': firstName,
    'lastName': lastName,
    'fullName': fullName,
    'phone': phone,
    'subject': subject,
    'joinedDate': joinedDate,
    'createdQuizzes': [],
    'isSocialUser': false,
  });
}

Future<void> toHiveTeacher(Box box, BuildContext context) async {
  try {
    String uid = auth.currentUser?.uid ?? "";

    if (uid.isEmpty) {
      print('🔴 toHiveTeacher: No authenticated user found');
      toastMessage('Authentication error: Please login again');
      loadingController.isLoading.value = false;
      return;
    }

    // Retry logic to wait for Firestore to be updated
    DocumentSnapshot? snap;
    int attempts = 0;
    const maxAttempts = 5;

    while (attempts < maxAttempts) {
      snap = await firebaseFirestore.collection("teachers").doc(uid).get();
      if (snap.exists) {
        break;
      }
      attempts++;
      print(
          '🟡 toHiveTeacher: Attempt $attempts - Document not ready, retrying...');
      await Future.delayed(Duration(milliseconds: 500));
    }

    if (!snap!.exists) {
      print(
          '🔴 toHiveTeacher: Teacher document not found after $maxAttempts attempts for uid: $uid');
      toastMessage('Teacher profile not found. Please try again.');
      loadingController.isLoading.value = false;
      return;
    }

    var data = snap.data() as Map<String, dynamic>?;

    if (data == null) {
      print('🔴 toHiveTeacher: Document exists but data is null');
      toastMessage('Invalid teacher profile data');
      loadingController.isLoading.value = false;
      return;
    }

    // Verify that uid is present in the data
    if (!data.containsKey('uid') ||
        data['uid'] == null ||
        data['uid'].toString().isEmpty) {
      print(
          '🔴 toHiveTeacher: uid field is missing or empty from teacher document');
      data['uid'] = uid; // Fallback: use the uid from auth if missing
    }

    await box.put("teacher", data);
    print(
        '✅ toHiveTeacher: Teacher data saved to Hive successfully. UID: ${data['uid']}');
    loadingController.isLoading.value = false;

    // Navigate to teacher home
    try {
      Navigator.of(context).pushReplacementNamed('/teacher-home/');
    } catch (navE) {
      print('⚠️ Navigation error: $navE');
    }
  } catch (e) {
    print('🔴 toHiveTeacher Exception: $e');
    toastMessage('Error loading teacher profile: ${e.toString()}');
    loadingController.isLoading.value = false;
  }
}

// Future<UserCredential> signInWithGoogle() async {
//   // Trigger the authentication flow
//   final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
//   // Obtain the auth details from the request
//   final GoogleSignInAuthentication? googleAuth =
//       await googleUser?.authentication;
//   // Create a new credential
//   final credential = GoogleAuthProvider.credential(
//     accessToken: googleAuth?.accessToken,
//     idToken: googleAuth?.idToken,
//   );

//   return await FirebaseAuth.instance.signInWithCredential(credential);
// }

// Future<UserCredential> signInWithFacebook() async {
//   // Trigger the sign-in flow
//   final LoginResult loginResult = await FacebookAuth.instance.login();
//
//   // Create a credential from the access token
//   final OAuthCredential facebookAuthCredential = FacebookAuthProvider.credential(loginResult.accessToken.token);
//
//   // Once signed in, return the UserCredential
//   return FirebaseAuth.instance.signInWithCredential(facebookAuthCredential);
// }
//
// Future<UserCredential> signInWithFacebook() async {
//
//   final LoginResult loginResult = await FacebookAuth.instance.login();
//
//   // Create a credential from the access token
//   final OAuthCredential facebookAuthCredential = FacebookAuthProvider.credential(loginResult.accessToken!.token);
//
//   // Once signed in, return the UserCredential
//   return FirebaseAuth.instance.signInWithCredential(facebookAuthCredential);
// }
//
//
// Future<UserCredential> signInWithFaceboook() async {
//   // Trigger the sign-in flow
//   final LoginResult loginResult = await FacebookAuth.instance.login();
//
//   // Create a credential from the access token
//   final OAuthCredential facebookAuthCredential =
//       FacebookAuthProvider.credential(loginResult.accessToken!.token);
//
//   addSocialUserData();
//   // Once signed in, return the UserCredential
//   return FirebaseAuth.instance
//       .signInWithCredential(facebookAuthCredential)
//       .then((value) => toastMessage("msg"));
// }

// Future<UserCredential> signInWithGoogle() async {
//   final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
//   final GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;
//   final credential = GoogleAuthProvider.credential(
//     accessToken: googleAuth?.accessToken,
//     idToken: googleAuth?.idToken,
//   );
//   return await FirebaseAuth.instance.signInWithCredential(credential);
// }

performSignOut() {
  userController.userModel.value = UserModel();
  auth.signOut().then((value) => Get.to(StartView()));
}

//  signInWithApple() async {
//   final appleProvider = AppleAuthProvider();
//   if (kIsWeb) {
//     await FirebaseAuth.instance.signInWithPopup(appleProvider);
//   } else {
//     await FirebaseAuth.instance.signInWithProvider(appleProvider);
//   }
// }