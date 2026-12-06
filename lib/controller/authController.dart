import 'dart:convert';
import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/views/bottomNavigationBar.dart';
import 'package:eventhub/views/organizersEventScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final signupNameController = TextEditingController();
  final signupEmailController = TextEditingController();
  final signupPasswordController = TextEditingController();
  final signupConfirmPasswordController = TextEditingController();
  final resetEmailController = TextEditingController();

  final isLoginPasswordHidden = true.obs;
  final isSignupPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;
  final isLoading = false.obs;

  void toggleLoginPassword() => isLoginPasswordHidden.toggle();
  void toggleSignupPassword() => isSignupPasswordHidden.toggle();
  void toggleConfirmPassword() => isConfirmPasswordHidden.toggle();

  final headers = {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  Future<void> login() async {
    if (isLoading.value) return;
    final email = loginEmailController.text.trim();
    final password = loginPasswordController.text;
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Please enter email and password.');
      return;
    }
    isLoading.value = true;
    try {
      final response = await http.post(Uri.parse(ApiConstants.loginApi),
        headers: headers, body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 15));
      final result = jsonDecode(response.body);
      if (response.statusCode != 200 || result['success'] != true) {
        Get.snackbar('Login failed', result['error']?['message'] ?? 'Please try again.');
        return;
      }
      final token = result['data']['accessToken'];
      final role = result['data']['user']['role'];
      if (token is! String || token.isEmpty || (role != 'USER' && role != 'ORGANIZER')) {
        Get.snackbar('Login failed', 'Account details are incomplete.');
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      if (role == 'ORGANIZER') {
        Get.offAll(() => const Organizerseventscreen());
      } else {
        Get.offAll(() => Bottomnavigationbar());
      }
    } catch (_) {
      Get.snackbar('Login error', 'Could not sign in. Check the connection and retry.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signup({String role = 'USER'}) async {
    if (isLoading.value) return;
    final name = signupNameController.text.trim();
    final email = signupEmailController.text.trim();
    final password = signupPasswordController.text;
    final confirm = signupConfirmPasswordController.text;
    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields.');
      return;
    }
    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Please enter a valid email.');
      return;
    }
    if (password != confirm) {
      Get.snackbar('Error', 'Passwords do not match.');
      return;
    }
    isLoading.value = true;
    try {
      final response = await http.post(Uri.parse(ApiConstants.registerApi),
        headers: headers,
        body: jsonEncode({'name': name, 'email': email, 'password': password, 'role': role}),
      ).timeout(const Duration(seconds: 15));
      final result = jsonDecode(response.body);
      if (response.statusCode != 201 || result['success'] != true) {
        Get.snackbar('Signup failed', result['error']?['message'] ?? 'Please try again.');
        return;
      }
      Get.snackbar('Success', 'Account created. You can now log in.');
    } catch (_) {
      Get.snackbar('Signup error', 'Could not sign up. Check the connection and retry.');
    } finally {
      isLoading.value = false;
    }
  }

  void resetPassword() {
    final email = resetEmailController.text.trim();
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Please enter a valid email.');
      return;
    }
    Get.snackbar('Success', 'Reset password UI is working!');
  }

  @override
  void onClose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();
    signupNameController.dispose();
    signupEmailController.dispose();
    signupPasswordController.dispose();
    signupConfirmPasswordController.dispose();
    resetEmailController.dispose();
    super.onClose();
  }
}
