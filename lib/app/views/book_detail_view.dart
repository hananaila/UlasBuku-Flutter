import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../models/book_models.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../widgets/book_widgets.dart';

// ─────────────────────────────────────────────────────────────────────────────
// BOOK DETAIL VIEW (MVC + GetX)
// ─────────────────────────────────────────────────────────────────────────────
class BookDetailView extends GetView<BookController> {
  const BookDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final arg = Get.arguments;
    final argBook = arg is Book ? arg : null;
    final screenWidth = MediaQuery.of(context).size.width;

    return Obx(() {
      final activeBook = (argBook != null
              ? controller.getBookById(argBook.id)
              : null) ??
          controller.selectedBook.value ??
          argBook;

      if (activeBook == null) {
        return const Scaffold(
          backgroundColor: AppColors.pureWhite,
          body: Center(child: Text('Buku tidak ditemukan.')),
        );
      }

      final isBookmarked =
          controller.bookmarkedBooks.any((b) => b.id == activeBook.id);
      final currentUser = controller.currentUser.value;

      return Scaffold(
        backgroundColor: AppColors.pureWhite,
        appBar: AppBar(
          backgroundColor: AppColors.pureWhite,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () {
              controller.clearSelectedBook();
              tutup();
            },
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            tooltip: 'Kembali',
          ),
          title: const Text(
            'Detail Buku',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => controller.toggleBookmark(activeBook.id),
              icon: Icon(
                isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color:
                    isBookmarked ? AppColors.vividBlue : AppColors.textPrimary,
              ),
              tooltip: 'Simpan',
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // 1. HEADER KARTU
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: screenWidth * 0.35,
                      child: AspectRatio(
                        aspectRatio: 0.67,
                        child: Container(
                          decoration: BoxDecoration(
                            color: getCategoryColor(activeBook.categoryId),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.22),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: activeBook.displayCoverImg.trim().isNotEmpty
                                ? Image.network(
                                    activeBook.displayCoverImg,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Center(
                                      child: Icon(
                                        Icons.auto_stories,
                                        color: AppColors.textPrimary
                                            .withValues(alpha: 0.7),
                                        size: 44,
                                      ),
                                    ),
                                  )
                                : Center(
                                    child: Icon(
                                      Icons.auto_stories,
                                      color: AppColors.textPrimary
                                          .withValues(alpha: 0.7),
                                      size: 44,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      activeBook.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activeBook.author,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ISBN Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softGray,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.tag,
                            color: AppColors.textMuted,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'ISBN: ${activeBook.isbn}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Rating + Jumlah Ulasan
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var idx = 0; idx < 5; idx++)
                          Icon(
                            idx < activeBook.rating.toInt()
                                ? Icons.star
                                : Icons.star_border,
                            color: AppColors.amberStar,
                            size: 18,
                          ),
                        const SizedBox(width: 6),
                        Text(
                          activeBook.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '· ${activeBook.reviews.length} ulasan',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Metadata pills (Penerbit & Tahun)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softGray,
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Text(
                            activeBook.displayPublisher,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softGray,
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Text(
                            activeBook.displayReleaseYear,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Tombol Tulis Ulasan
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () => Get.toNamed(
                          AppRoutes.addReview,
                          arguments: activeBook.id,
                        ),
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text(
                          'Tulis Ulasan',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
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
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. SINOPSIS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sinopsis',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activeBook.synopsis,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 22 / 14,
                    ),
                  ),
                ],
              ),
            ),

            // 3. HEADER DAFTAR ULASAN
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ulasan Pembaca',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${activeBook.reviews.length} ulasan ditulis',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Get.toNamed(
                      AppRoutes.allReviews,
                      arguments: activeBook,
                    ),
                    child: const Text(
                      'Semua',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 4. DAFTAR ULASAN
            if (activeBook.reviews.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Center(
                  child: Text(
                    'Belum ada ulasan. Jadilah yang pertama!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else
              for (final review in activeBook.reviews.take(3))
                ReviewThreadCard(
                  key: ValueKey('review_${review.id}'),
                  review: review,
                  onLikeClick: () => controller.toggleAgree(review.id),
                  onSendReply: (replyText) {
                    controller.addReply(
                      reviewId: review.id,
                      replyText: replyText,
                      replierName: currentUser?.name ?? 'Pembaca UlasBuku',
                    );
                  },
                ),
          ],
        ),
      );
    });
  }
}
