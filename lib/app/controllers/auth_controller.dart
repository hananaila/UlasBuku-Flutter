import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import 'book_controller.dart';

// Controller untuk mengatur form login dan registrasi akun
class AuthController extends GetxController {
  final BookController _bookController = Get.find<BookController>();

  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  // Controller input untuk halaman login
  final TextEditingController loginIdentifierController =
      TextEditingController();
  final TextEditingController loginPasswordController = TextEditingController();
  final RxBool loginPasswordVisible = false.obs;

  // Controller input untuk halaman daftar akun
  final TextEditingController regNameController = TextEditingController();
  final TextEditingController regUsernameController = TextEditingController();
  final TextEditingController regEmailController = TextEditingController();
  final TextEditingController regPasswordController = TextEditingController();
  final TextEditingController regConfirmPasswordController =
      TextEditingController();
  final RxBool regPasswordVisible = false.obs;
  final RxBool regConfirmPasswordVisible = false.obs;

  RxnString get authError => _bookController.authError;

  @override
  void onClose() {
    loginIdentifierController.dispose();
    loginPasswordController.dispose();
    regNameController.dispose();
    regUsernameController.dispose();
    regEmailController.dispose();
    regPasswordController.dispose();
    regConfirmPasswordController.dispose();
    super.onClose();
  }

  void clearError() => _bookController.clearAuthError();

  void toggleLoginPasswordVisibility() {
    loginPasswordVisible.value = !loginPasswordVisible.value;
  }

  void toggleRegPasswordVisibility() {
    regPasswordVisible.value = !regPasswordVisible.value;
  }

  void toggleRegConfirmPasswordVisibility() {
    regConfirmPasswordVisible.value = !regConfirmPasswordVisible.value;
  }

  // Bagian validasi setiap input form

  String? validateIdentifier(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username atau email wajib diisi';
    }
    return null;
  }

  String? validateLoginPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    return null;
  }

  String? validateRequired(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldLabel wajib diisi';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat email wajib diisi';
    }
    if (!value.contains('@')) {
      return 'Format alamat email tidak valid';
    }
    return null;
  }

  String? validateRegPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value != regPasswordController.text) {
      return 'Kata sandi tidak cocok';
    }
    return null;
  }

  // Proses tombol masuk dan daftar akun

  void submitLogin() {
    if (!(loginFormKey.currentState?.validate() ?? false)) return;

    final ok = _bookController.login(
      loginIdentifierController.text,
      loginPasswordController.text,
    );
    if (ok) {
      Get.offAllNamed(AppRoutes.main);
      Get.snackbar(
        'Masuk Berhasil',
        'Selamat datang kembali! 👋',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.oldBurgundy,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> submitRegister() async {
    if (!(registerFormKey.currentState?.validate() ?? false)) return;

    final ok = await _bookController.register(
      name: regNameController.text,
      username: regUsernameController.text,
      email: regEmailController.text,
      pass: regPasswordController.text,
    );
    if (ok) {
      Get.offAllNamed(AppRoutes.main);
      Get.snackbar(
        'Akun Dibuat',
        'Akun berhasil dibuat! Selamat membaca',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.oldBurgundy,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
    }
  }
}
