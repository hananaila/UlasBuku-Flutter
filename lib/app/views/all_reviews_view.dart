import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../models/book_models.dart';
import '../theme/app_colors.dart';
import '../widgets/book_widgets.dart';

/// Halaman buat nampilin semua ulasan dari sebuah buku (MVC + GetX).
class AllReviewsView extends GetView<BookController> {
  const AllReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    final arg = Get.arguments;
    final argBook = arg is Book ? arg : null;

    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: tutup,
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.textPrimary,
                    ),
                    tooltip: 'Kembali',
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Semua Ulasan',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                final activeBook = (argBook != null
                        ? controller.getBookById(argBook.id)
                        : null) ??
                    controller.selectedBook.value ??
                    argBook;
                final currentUser = controller.currentUser.value;

                if (activeBook == null || activeBook.reviews.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada ulasan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: activeBook.reviews.length,
                  itemBuilder: (context, index) {
                    final review = activeBook.reviews[index];
                    return ReviewThreadCard(
                      key: ValueKey('review_${review.id}'),
                      review: review,
                      onLikeClick: () => controller.toggleAgree(review.id),
                      onSendReply: (replyText) {
                        controller.addReply(
                          reviewId: review.id,
                          replyText: replyText,
                          replierName:
                              currentUser?.name ?? 'Pembaca UlasBuku',
                        );
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
