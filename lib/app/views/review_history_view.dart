import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../models/book_models.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../widgets/book_widgets.dart';

// Halaman untuk menampilkan semua riwayat ulasan dan balasan pengguna
class ReviewHistoryView extends GetView<BookController> {
  const ReviewHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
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
                    'Semua Histori Ulasan',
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
                final userHistory = controller.userHistory.reversed.toList();

                if (userHistory.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada ulasan yang kamu tulis.',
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
                  itemCount: userHistory.length,
                  itemBuilder: (context, index) {
                    final item = userHistory[index];
                    return switch (item) {
                      ReviewHistoryItem() => ProfileReviewCard(
                          key: ValueKey('review_${item.review.id}'),
                          book: item.book,
                          review: item.review,
                          onClick: () {
                            controller.selectBook(item.book);
                            Get.toNamed(
                              AppRoutes.bookDetail,
                              arguments: item.book,
                            );
                          },
                        ),
                      ReplyHistoryItem() => ProfileReplyCard(
                          key: ValueKey('reply_${item.reply.id}'),
                          book: item.book,
                          review: item.originalReview,
                          reply: item.reply,
                          onClick: () {
                            controller.selectBook(item.book);
                            Get.toNamed(
                              AppRoutes.bookDetail,
                              arguments: item.book,
                            );
                          },
                        ),
                    };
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
