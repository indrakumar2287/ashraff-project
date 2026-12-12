import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shopping_app/route_names.dart';
import 'package:shopping_app/services/firebase_service.dart';
import 'package:shopping_app/services/local_db_sf.dart';
import 'package:shopping_app/utils/custom_toast.dart';

class AuthController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passowrdController = TextEditingController();

  RxBool isLoadingLogin = false.obs;
  RxBool isLoadingSignUp = false.obs;

  void signUpUser() async {
    try {
      isLoadingSignUp.value = true;
      final token = await LocalDb.getValue(LocalDbStrings.FCMTOKEN);
      bool isSuccess = await FirebaseService().signUpUser(
        email: emailController.text,
        password: passowrdController.text,
        name: nameController.text,
        token: token ?? '',
      );

      if (isSuccess) {
        await loadCurrentUserIdentity(fallbackName: nameController.text);
        await LocalDb.setBool(LocalDbStrings.ISLOGIN, true);
        Get.offAllNamed(RouteNames.home);
        showSnackBar(text: "Sign up successfully", isSuccess: true);
      } else {
        // showSnackBar(text: "Firebase Error", isSuccess: false);
      }
    } on Exception catch (e) {
      showSnackBar(text: e.toString(), isSuccess: false);
    } finally {
      isLoadingSignUp.value = false;
    }
  }

  Future<void> login() async {
    try {
      isLoadingLogin.value = true;
      if (emailController.text.isEmpty || passowrdController.text.isEmpty) {
        debugPrint("Please enter details");
        showToast("Please enter details");
        return;
      }
      bool isSuccess = await FirebaseService().loginUser(
        email: emailController.text,
        password: passowrdController.text,
      );
      if (isSuccess) {
        await loadCurrentUserIdentity();
        await LocalDb.setBool(LocalDbStrings.ISLOGIN, true);
        Get.offAllNamed(RouteNames.home);
        showSnackBar(text: "Logged in successfully", isSuccess: true);
      }
    } on Exception catch (e) {
      showSnackBar(text: e.toString(), isSuccess: false);
    } finally {
      isLoadingLogin.value = false;
    }
  }
}

Future<void> setUserNameInLocalDB(String userName) async {
  await LocalDb.setValue(LocalDbStrings.USERNAME, userName);
}

Future<String> getUserName() async {
  return await LocalDb.getValue(LocalDbStrings.USERNAME) ?? '';
}

Future<void> loadCurrentUserIdentity({String? fallbackName}) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) {
    throw Exception('A signed-in user is required to load the user identity.');
  }

  userId = currentUser.uid;
  userName = '';

  final userData = await FirebaseService().getCurrentUserDetails();
  final profileName = userData?['name'];
  final displayName = currentUser.displayName?.trim() ?? '';
  final providedFallback = fallbackName?.trim() ?? '';
  userName = profileName is String && profileName.trim().isNotEmpty
      ? profileName.trim()
      : displayName.isNotEmpty
      ? displayName
      : providedFallback;

  await setUserNameInLocalDB(userName);
}

String userName = '';
String userId = '';
