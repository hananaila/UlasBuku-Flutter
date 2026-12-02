import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import 'book_controller.dart';

// Controller untuk mengatur form tambah ulasan buku
class AddReviewController extends GetxController {
  final BookController _bookController = Get.find<BookController>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController commentController = TextEditingController();

  final RxnInt selectedBookId = RxnInt();
  final RxInt userRating = 5.obs;
  final bool isAnonymous = false;
  int? initialBookId;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is int) {
      initialBookId = arg;
      selectedBookId.value = arg;
    }
  }

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }

  String? validateComment(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ulasan tidak boleh kosong';
    }
    return null;
  }

  void setRating(int star) {
    userRating.value = star;
  }

  void setSelectedBook(int? bookId) {
    selectedBookId.value = bookId;
  }

  // Untuk mengirim ulasan baru setelah form tervalidasi
  Future<void> submitReview() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final allBooks = _bookController.books;
    final effectiveId = selectedBookId.value ??
        (allBooks.isNotEmpty ? allBooks.first.id : null);
    if (effectiveId == null) {
      Get.snackbar(
        'Perhatian',
        'Pilih buku terlebih dahulu',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.oldBurgundy,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final currentUser = _bookController.currentUser.value;
    final success = await _bookController.addReview(
      bookId: effectiveId,
      reviewerName: currentUser?.name ?? 'Pembaca',
      reviewerEmail: currentUser?.email ?? '',
      rating: userRating.value.toDouble(),
      comment: commentController.text,
      isAnonymous: isAnonymous,
    );

    if (success) {
      tutup();
      Get.snackbar(
        'Berhasil',
        'Ulasan berhasil dikirim!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.oldBurgundy,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
    }
  }
}
