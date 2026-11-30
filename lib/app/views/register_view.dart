import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// REGISTER VIEW (MVC + GetX)
// Field: Nama, Username, Email, Password, Konfirmasi Password
// ─────────────────────────────────────────────────────────────────────────────
class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: controller.registerFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 36),

                // Header
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () {
                          controller.clearError();
                          if (Navigator.canPop(context)) {
                            tutup();
                          } else {
                            Get.offAllNamed(AppRoutes.splash);
                          }
                        },
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.textPrimary,
                        ),
                        tooltip: 'Kembali',
                      ),
                    ),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Buat Akun Baru',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Lengkapi data diri kamu di bawah ini',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // ── NAMA LENGKAP ──
                const Text(
                  'Nama Lengkap *',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: controller.regNameController,
                  onChanged: (_) => controller.clearError(),
                  validator: (val) =>
                      controller.validateRequired(val, 'Nama lengkap'),
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                  decoration: AppTheme.inputDecoration(
                    hintText: 'Contoh: Feizia Alverina',
                    borderRadius: 16,
                  ),
                ),

                const SizedBox(height: 12),

                // ── USERNAME ──
                const Text(
                  'Username *',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: controller.regUsernameController,
                  onChanged: (_) => controller.clearError(),
                  validator: (val) =>
                      controller.validateRequired(val, 'Username'),
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                  decoration: AppTheme.inputDecoration(
                    hintText: 'Contoh: feizia_reads (tanpa spasi)',
                    borderRadius: 16,
                  ),
                ),

                const SizedBox(height: 12),

                // ── EMAIL ──
                const Text(
                  'Alamat Email *',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: controller.regEmailController,
                  onChanged: (_) => controller.clearError(),
                  validator: controller.validateEmail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                  decoration: AppTheme.inputDecoration(
                    hintText: 'Contoh: feizia@gmail.com',
                    borderRadius: 16,
                  ),
                ),

                const SizedBox(height: 12),

                // ── PASSWORD ──
                const Text(
                  'Kata Sandi *',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Obx(
                  () => TextFormField(
                    controller: controller.regPasswordController,
                    onChanged: (_) => controller.clearError(),
                    validator: controller.validateRegPassword,
                    obscureText: !controller.regPasswordVisible.value,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: AppTheme.inputDecoration(
                      hintText: 'Buat kata sandi (min. 6 karakter)',
                      borderRadius: 16,
                      suffixIcon: IconButton(
                        onPressed: controller.toggleRegPasswordVisibility,
                        icon: Icon(
                          controller.regPasswordVisible.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ── KONFIRMASI PASSWORD ──
                const Text(
                  'Konfirmasi Kata Sandi *',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Obx(
                  () => TextFormField(
                    controller: controller.regConfirmPasswordController,
                    onChanged: (_) => controller.clearError(),
                    validator: controller.validateConfirmPassword,
                    obscureText: !controller.regConfirmPasswordVisible.value,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: AppTheme.inputDecoration(
                      hintText: 'Ulangi kata sandi kamu',
                      borderRadius: 16,
                      suffixIcon: IconButton(
                        onPressed:
                            controller.toggleRegConfirmPasswordVisibility,
                        icon: Icon(
                          controller.regConfirmPasswordVisible.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),

                // ── ERROR BANNER ──
                Obx(() {
                  final error = controller.authError.value;
                  if (error == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.coralRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.coralRed.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error,
                            color: AppColors.coralRed,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              error,
                              style: const TextStyle(
                                color: AppColors.coralRed,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 24),

                // ── TOMBOL DAFTAR ──
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: controller.submitRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkButton,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                        side: const BorderSide(
                          color: AppColors.borderDark,
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: const Text(
                      'Daftar Akun Sekarang',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Sudah punya akun? ',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        controller.clearError();
                        Get.offNamed(AppRoutes.login);
                      },
                      child: const Text(
                        'Masuk di sini',
                        style: TextStyle(
                          color: AppColors.vividBlue,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
